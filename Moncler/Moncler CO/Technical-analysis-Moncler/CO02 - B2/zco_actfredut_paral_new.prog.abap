*&---------------------------------------------------------------------*
*& Report Z_ACTFREDUT_PARALLEL - 07.10.2026 A.Scotti
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
REPORT zco_actfredut_paral_new.
INCLUDE z_actfredut_parallel_top.


INITIALIZATION.
  gv_ap_label = 'Parallel processing by plant'.
  PERFORM set_init_data.

**** Per variante DEFAULT *******
  IF gv_default_loaded = abap_false
     AND sy-batch IS INITIAL
     AND pa_wkr IS INITIAL.

    gv_default_loaded = abap_true.

    CALL FUNCTION 'RS_SUPPORT_SELECTIONS'
      EXPORTING
        report = sy-repid
        variant = 'DEFAULT'
      EXCEPTIONS
        variant_not_existent = 1
        variant_obsolete = 2
        OTHERS = 3.

    IF sy-subrc <> 0.
      MESSAGE 'Impossibile caricare la variante DEFAULT'
        TYPE 'S' DISPLAY LIKE 'E'.
    ENDIF.

  ENDIF.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    IF screen-group1 = 'SIM'.
      IF p_s2 = abap_true.
        screen-active = 1.
      ELSE.
        screen-active = 0.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_layo.
  PERFORM salv_layout.

AT SELECTION-SCREEN.
*  IF pa_wkr IS INITIAL AND pa_par = abap_true
*     AND ( p_s1 = abap_true OR p_s2 = abap_true ).
  IF sscrfields-ucomm <> 'UC'
     AND sscrfields-ucomm <> 'UC2'
     AND pa_wkr IS INITIAL
     AND pa_par = abap_true
     AND ( p_s1 = abap_true OR p_s2 = abap_true ).
    IF pa_group IS INITIAL OR pa_lower < 1 OR pa_upper < pa_lower
       OR pa_tol <= 0 OR pa_wait < 1 OR pa_retry < 1.
      MESSAGE 'Check RFC group, task bounds, tolerance, timeout and retries'
        TYPE 'E'.
    ENDIF.
  ENDIF.

START-OF-SELECTION.
  IF pa_wkr = abap_true.
    PERFORM ap_worker.
    RETURN.
  ENDIF.

  PERFORM auth_check.

  IF ( p_s1 = abap_true OR p_s2 = abap_true ) AND pa_par = abap_true.
    PERFORM ap_run_parallel.
    IF gv_ap_failed = abap_true.
      IF sy-batch = abap_true.
        MESSAGE 'Parallel run incomplete: inspect spool and posted documents'
          TYPE 'E'.
      ELSE.
        MESSAGE 'Parallel run incomplete: inspect task log before any restart'
          TYPE 'S' DISPLAY LIKE 'E'.
      ENDIF.
      RETURN.
    ENDIF.
    IF p_s1 = abap_true.
      IF gv_ap_detail = abap_true.
        PERFORM print_data.
      ELSE.
        WRITE: / 'Calculation saved in ZTCO_MATACTVAL; see task summary.'.
      ENDIF.
    ELSE.
      SORT gt_output BY poper werks ASCENDING.
      PERFORM print_table USING gt_output 'X' TEXT-c99.
    ENDIF.
    RETURN.
  ENDIF.

* Serial baseline and display modes remain available.
  CASE 'X'.
    WHEN p_s1.
      PERFORM get_data.
      PERFORM print_data.
    WHEN p_s2.
      PERFORM get_data.
      PERFORM post.
      PERFORM save_db.
      SORT gt_output BY poper werks ASCENDING.
      PERFORM print_table USING gt_output 'X' TEXT-c99.
    WHEN p_s3.
      PERFORM retrieve_data.
    WHEN p_s4.
      PERFORM get_data_matactval.
      IF gt_matactval_cds[] IS NOT INITIAL.
        PERFORM print_table USING gt_matactval_cds 'X' TEXT-c08.
      ENDIF.
  ENDCASE.

*&---------------------------------------------------------------------*
*& Parallel dispatcher / worker / callback
*&---------------------------------------------------------------------*
FORM ap_run_parallel.
  DATA: lv_parallel TYPE i,
        lv_sequence TYPE i,
        lv_before   TYPE i,
        ls_task     TYPE ty_ap_task.

  CLEAR: gt_ap_plants, gt_ap_context, gt_ap_tasks, gt_ap_seltab,
         gv_ap_failed, gv_ap_timeout, gv_ap_bapierr, gv_ap_active.
  gv_ap_detail = xsdbool( sy-batch IS INITIAL OR pa_det = abap_true ).

  SELECT DISTINCT w~werks, k~bukrs, w~bwkey
    FROM t001w AS w
    INNER JOIN t001k AS k ON k~bwkey = w~bwkey
    WHERE k~bukrs IN @so_bukrs
      AND w~werks IN @so_werks
    INTO CORRESPONDING FIELDS OF TABLE @gt_ap_plants.
  SORT gt_ap_plants BY bukrs werks.
  IF gt_ap_plants IS INITIAL.
    MESSAGE 'No plants found for the original selection' TYPE 'E'.
  ENDIF.
  LOOP AT gt_ap_plants INTO DATA(ls_plant).
    IF ls_plant-bwkey <> ls_plant-werks.
      MESSAGE 'Plant-level valuation is required for this parallel report'
        TYPE 'E'.
    ENDIF.
  ENDLOOP.

* Same configuration helper and same interface as the supplied reference.
  zcl_md_utilities=>get_parallel_conf(
    EXPORTING
      iv_group_name = pa_group
      iv_lowerbound = pa_lower
      iv_upperbound = pa_upper
      iv_tolerance  = pa_tol
    IMPORTING
      es_return     = DATA(ls_return)
      ev_parallel   = lv_parallel ).
  IF ls_return-type CA 'AEX'.
    MESSAGE ls_return-message TYPE 'E'.
  ENDIF.
  IF lv_parallel < 1.
    MESSAGE 'No parallel work processes available in the selected RFC group'
      TYPE 'E'.
  ENDIF.
  gv_ap_limit = nmin( val1 = lv_parallel val2 = pa_upper
                     val3 = lines( gt_ap_plants ) ).
  gv_ap_free = gv_ap_limit.

* Preserve SO_WERKS here, including an empty range (all plants/blank WERKS).
* Narrowing company percentages to one plant would change the calculation.
  PERFORM get_actfedut_perfedut.
  PERFORM ap_build_context.
  PERFORM ap_save_company_data.

  CALL FUNCTION 'RS_REFRESH_FROM_SELECTOPTIONS'
    EXPORTING
      curr_report     = sy-repid
    TABLES
      selection_table = gt_ap_seltab
    EXCEPTIONS
      not_found       = 1
      no_report       = 2
      OTHERS          = 3.
  IF sy-subrc <> 0.
    MESSAGE 'Cannot capture the original report selection' TYPE 'E'.
  ENDIF.

  IF sy-batch = abap_true.
    WRITE: / 'Plants selected:', lines( gt_ap_plants ),
           / 'Maximum running tasks:', gv_ap_limit,
           / 'Detailed data returned:', gv_ap_detail,
           / 'Company percentages prepared once over the original selection.'.
  ENDIF.
  GET TIME STAMP FIELD gv_ap_started.

  LOOP AT gt_ap_plants INTO ls_plant.
    lv_sequence += 1.
    CLEAR ls_task.
    ls_task-taskname = |ACTFREDUT_{ lv_sequence }|.
    ls_task-bukrs = ls_plant-bukrs.
    ls_task-werks = ls_plant-werks.
    ls_task-state = 'N'.
    APPEND ls_task TO gt_ap_tasks.

    IF gv_ap_failed = abap_true.
      READ TABLE gt_ap_tasks INDEX lv_sequence
        ASSIGNING FIELD-SYMBOL(<ls_not_started>).
      <ls_not_started>-message = 'Not started after an earlier task failure'.
      CONTINUE.
    ENDIF.

    WHILE gv_ap_free = 0 AND gv_ap_failed IS INITIAL.
      WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_ap_free > 0
        UP TO 10 SECONDS.
      PERFORM ap_check_timeout.
    ENDWHILE.
    IF gv_ap_failed = abap_true.
      READ TABLE gt_ap_tasks INDEX lv_sequence ASSIGNING <ls_not_started>.
      <ls_not_started>-message = 'Not started: task failure or wait timeout'.
      CONTINUE.
    ENDIF.
    PERFORM ap_start_task USING lv_sequence.
  ENDLOOP.

* Drain tasks already launched. Do not replay failed/uncertain postings.
  WHILE gv_ap_active > 0 AND gv_ap_timeout IS INITIAL.
    WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_ap_active = 0
      UP TO 10 SECONDS.
    PERFORM ap_check_timeout.
  ENDWHILE.
  IF gv_ap_timeout = abap_true.
    LOOP AT gt_ap_tasks ASSIGNING FIELD-SYMBOL(<ls_pending>)
      WHERE state = 'R'.
      <ls_pending>-state = 'U'.
      <ls_pending>-message =
        'Wait timeout: execution outcome unknown; no automatic restart'.
    ENDLOOP.
  ENDIF.

* Company-level closing must see all completed plant writes and must retain
* one grouped document per company, as in the original POST routine.
  IF gv_ap_failed IS INITIAL AND p_s2 = abap_true.
    lv_before = lines( gt_output ).
    CLEAR gv_ap_bapierr.
    PERFORM post_closing.
    PERFORM ap_save_closing USING lv_before.
    IF gv_ap_bapierr = abap_true.
      gv_ap_failed = abap_true.
      WRITE: / 'Company closing has BAPI errors; inspect posting results.'.
    ENDIF.
  ELSEIF p_s2 = abap_true.
    WRITE: / 'Company closing skipped because one or more plants failed.'.
  ENDIF.


  IF sy-batch = abap_true OR gv_ap_failed = abap_true.
    PERFORM ap_print_summary.
  ENDIF.
ENDFORM.

FORM ap_build_context.
  DATA: lt_prc     LIKE gt_actcost_prc,
        ls_context TYPE ty_ap_context.
  LOOP AT gt_ap_plants INTO DATA(ls_plant).
    IF line_exists( gt_ap_context[ bukrs = ls_plant-bukrs ] ).
      CONTINUE.
    ENDIF.
    lt_prc[] = gt_actcost_prc[].
    DELETE lt_prc WHERE rbukrs <> ls_plant-bukrs.
    CLEAR ls_context.
    ls_context-bukrs = ls_plant-bukrs.
    CALL TRANSFORMATION id
      SOURCE company = ls_plant-bukrs
             ryear = pa_ryear
             poper = pa_poper
             percentages = lt_prc[]
             date_end = gv_date_end
             date_next = gv_date_next
             valuation_classes = gr_bklas[]
             detail = gv_ap_detail
      RESULT XML ls_context-payload.
    INSERT ls_context INTO TABLE gt_ap_context.
  ENDLOOP.
ENDFORM.

FORM ap_save_company_data.
  DATA: lt_prc TYPE STANDARD TABLE OF ztco_act_perc WITH DEFAULT KEY,
        lt_exp TYPE STANDARD TABLE OF ztco_act_exp WITH DEFAULT KEY,
        ls_prc TYPE ztco_act_perc,
        ls_exp TYPE ztco_act_exp.

* Match the original global GET_PERCOGS guard: persist company data only
* if at least one relevant material exists over the original selection.
  SELECT DISTINCT rbukrs
    FROM zcds_actfredut_plnact_relev( p_poper = @pa_poper,
                                    p_ryear = @pa_ryear )
    WHERE rbukrs IN @so_bukrs
      AND werks IN @so_werks
      AND matnr NOT LIKE 'SAV%'
      AND bklas IN @gr_bklas
    INTO TABLE @DATA(lt_relevant).
  IF lt_relevant IS INITIAL.
    RETURN.
  ENDIF.

  SELECT currkey, currdec FROM tcurx INTO TABLE @DATA(lt_tcurx).
  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<ls_exp>).
    DATA(lv_dec) = 2.
    IF line_exists( lt_tcurx[ currkey = <ls_exp>-rhcur ] ).
      lv_dec = lt_tcurx[ currkey = <ls_exp>-rhcur ]-currdec.
    ENDIF.
    IF lv_dec <> 2.
      DATA(lv_factor) = SWITCH decfloat34( lv_dec
        WHEN 0 THEN 100 WHEN 1 THEN 10
        WHEN 3 THEN '0.1' WHEN 4 THEN '0.01' WHEN 5 THEN '0.001'
        ELSE 1 ).
      <ls_exp>-hsl = <ls_exp>-hsl * lv_factor.
    ENDIF.
    CLEAR ls_exp.
    MOVE-CORRESPONDING <ls_exp> TO ls_exp.
    ls_exp-mandt = sy-mandt.
    APPEND ls_exp TO lt_exp.
  ENDLOOP.
  LOOP AT gt_actcost_prc ASSIGNING FIELD-SYMBOL(<ls_prc>).
    CLEAR ls_prc.
    MOVE-CORRESPONDING <ls_prc> TO ls_prc.
    APPEND ls_prc TO lt_prc.
  ENDLOOP.
  MODIFY ztco_act_perc FROM TABLE lt_prc.
  IF sy-subrc <> 0.
    ROLLBACK WORK.
    MESSAGE 'Cannot save company percentages' TYPE 'E'.
  ENDIF.
  DELETE FROM ztco_act_exp
    WHERE rbukrs IN @so_bukrs
      AND ryear = @pa_ryear AND poper = @pa_poper.
  MODIFY ztco_act_exp FROM TABLE lt_exp.
  IF sy-subrc <> 0.
    ROLLBACK WORK.
    MESSAGE 'Cannot save company actual expenses' TYPE 'E'.
  ENDIF.
  COMMIT WORK AND WAIT.
  IF sy-subrc <> 0.
    MESSAGE 'Company data commit failed; no plant tasks were launched'
      TYPE 'E'.
  ENDIF.
ENDFORM.

FORM ap_start_task USING pv_index TYPE i.
  DATA: lt_selection LIKE gt_ap_seltab,
        lv_selection TYPE xstring,
        lv_message   TYPE bapi_msg,
        lv_attempt   TYPE i,
        lv_subrc     TYPE sy-subrc,
        lv_taskname  TYPE c LENGTH 32,
        ls_task      TYPE ty_ap_task.
  READ TABLE gt_ap_tasks INDEX pv_index INTO ls_task.
  READ TABLE gt_ap_context WITH TABLE KEY bukrs = ls_task-bukrs
    INTO DATA(ls_context).
  IF sy-subrc <> 0.
    MESSAGE 'Missing company calculation context' TYPE 'E'.
  ENDIF.
  lt_selection[] = gt_ap_seltab[].
  DELETE lt_selection WHERE selname = 'SO_BUKRS'
                         OR selname = 'SO_WERKS'
                         OR selname = 'PA_WKR'
                         OR selname = 'PA_WBUK'
                         OR selname = 'PA_WWRK'
                         OR selname = 'PA_PAR'.
  APPEND VALUE #( selname = 'SO_BUKRS' kind = 'S'
                  sign = 'I' option = 'EQ' low = ls_task-bukrs )
    TO lt_selection.
  APPEND VALUE #( selname = 'SO_WERKS' kind = 'S'
                  sign = 'I' option = 'EQ' low = ls_task-werks )
    TO lt_selection.
  APPEND VALUE #( selname = 'PA_WKR' kind = 'P' low = 'X' ) TO lt_selection.
  APPEND VALUE #( selname = 'PA_WBUK' kind = 'P' low = ls_task-bukrs )
    TO lt_selection.
  APPEND VALUE #( selname = 'PA_WWRK' kind = 'P' low = ls_task-werks )
    TO lt_selection.
  APPEND VALUE #( selname = 'PA_PAR' kind = 'P' low = space )
    TO lt_selection.
  CALL TRANSFORMATION id SOURCE selection = lt_selection
    RESULT XML lv_selection.
  lv_taskname = ls_task-taskname.

  DO pa_retry TIMES.
    lv_attempt = sy-index.
    READ TABLE gt_ap_tasks INDEX pv_index ASSIGNING FIELD-SYMBOL(<ls_task>).
* Register counters before the call; a callback can run at a process switch.
    <ls_task>-state = 'R'.
    gv_ap_free -= 1.
    gv_ap_active += 1.
    CLEAR lv_message.
    CALL FUNCTION 'ZFMCO_ACTFREDUT_PARALLEL'
      STARTING NEW TASK lv_taskname
      DESTINATION IN GROUP pa_group
      PERFORMING ap_receive ON END OF TASK
      EXPORTING
        iv_selection          = lv_selection
        iv_context            = ls_context-payload
      EXCEPTIONS
        communication_failure = 1 MESSAGE lv_message
        system_failure        = 2 MESSAGE lv_message
        resource_failure      = 3
        OTHERS                = 4.
    lv_subrc = sy-subrc.
    IF lv_subrc = 0.
      RETURN.
    ENDIF.

    gv_ap_free += 1.
    gv_ap_active -= 1.
    READ TABLE gt_ap_tasks INDEX pv_index ASSIGNING <ls_task>.
    IF lv_subrc = 3 AND lv_attempt < pa_retry.
* RESOURCE_FAILURE means that no worker started. Only this case is retried.
      <ls_task>-state = 'N'.
      IF gv_ap_active > 0.
        WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_ap_free = gv_ap_limit
          UP TO 2 SECONDS.
      ELSE.
        WAIT UP TO 2 SECONDS.
      ENDIF.
      PERFORM ap_check_timeout.
      IF gv_ap_failed = abap_true.
        EXIT.
      ENDIF.
    ELSE.
      IF lv_subrc = 3.
        <ls_task>-state = 'E'.
      ELSE.
        <ls_task>-state = 'U'.
      ENDIF.
      IF lv_message IS INITIAL.
        lv_message = |RFC launch failed, return code { lv_subrc }|.
      ENDIF.
      <ls_task>-message = lv_message.
      gv_ap_failed = abap_true.
      RETURN.
    ENDIF.
  ENDDO.
  READ TABLE gt_ap_tasks INDEX pv_index ASSIGNING <ls_task>.
  <ls_task>-state = 'E'.
  <ls_task>-message = 'Task could not start before retry/timeout limit'.
  gv_ap_failed = abap_true.
ENDFORM.

FORM ap_receive USING pv_task TYPE clike.
  DATA: lv_payload   TYPE xstring,
        lv_status    TYPE bapi_mtype,
        lv_message   TYPE bapi_msg,
        ls_meta      TYPE ty_ap_meta,
        lt_output    LIKE gt_output,
        lt_matactval LIKE gt_matactval,
        lt_plnactval LIKE gt_plnactval,
        lt_stock     LIKE gt_matstockpost,
        lt_cogs      LIKE gt_acdoca,
        lt_cons      LIKE gt_consumi.

  DATA lv_rfc_message TYPE bapi_msg.

  RECEIVE RESULTS FROM FUNCTION 'ZFMCO_ACTFREDUT_PARALLEL'
    IMPORTING
      ev_payload = lv_payload
      ev_status  = lv_status
      ev_message = lv_message
EXCEPTIONS
      communication_failure = 1 MESSAGE lv_rfc_message
      system_failure        = 2 MESSAGE lv_rfc_message
      OTHERS                = 3.

  DATA(lv_subrc) = sy-subrc.
  READ TABLE gt_ap_tasks WITH KEY taskname = pv_task
    ASSIGNING FIELD-SYMBOL(<ls_task>).
  IF sy-subrc <> 0.
    gv_ap_failed = abap_true.
    RETURN.
  ENDIF.
  IF <ls_task>-state <> 'R'.
    RETURN.
  ENDIF.
  gv_ap_active -= 1.
  gv_ap_free += 1.

  IF lv_subrc <> 0 OR lv_payload IS INITIAL.
    <ls_task>-state = 'U'.

    IF lv_rfc_message IS NOT INITIAL.
      lv_message =
        |RFC RC={ lv_subrc }: { lv_rfc_message }|.
    ELSEIF lv_message IS INITIAL.
      lv_message =
        |RFC RC={ lv_subrc }; STATUS={ lv_status }; BYTES={ xstrlen( lv_payload ) }|.
    ENDIF.

    <ls_task>-message = lv_message.
    gv_ap_failed = abap_true.
    RETURN.
  ENDIF.

  TRY.
      CALL TRANSFORMATION id SOURCE XML lv_payload
        RESULT meta = ls_meta
               output = lt_output[]
               matactval = lt_matactval[]
               plnactval = lt_plnactval[]
               stock = lt_stock[]
               cogs = lt_cogs[]
               consumption = lt_cons[].
      IF ls_meta-bukrs <> <ls_task>-bukrs
         OR ls_meta-werks <> <ls_task>-werks
         OR ls_meta-ryear <> pa_ryear OR ls_meta-poper <> pa_poper.
        <ls_task>-state = 'U'.
        <ls_task>-message = 'Result does not match the dispatched plant/period'.
        gv_ap_failed = abap_true.
        RETURN.
      ENDIF.
      <ls_task>-meta = ls_meta.
      INSERT LINES OF lt_output INTO TABLE gt_output.
      INSERT LINES OF lt_matactval INTO TABLE gt_matactval.
      INSERT LINES OF lt_plnactval INTO TABLE gt_plnactval.
      INSERT LINES OF lt_stock INTO TABLE gt_matstockpost.
      INSERT LINES OF lt_cogs INTO TABLE gt_acdoca.
      INSERT LINES OF lt_cons INTO TABLE gt_consumi.
      <ls_task>-message = lv_message.
      IF lv_status = 'S'.
        <ls_task>-state = 'S'.
      ELSE.
        <ls_task>-state = 'E'.
        gv_ap_failed = abap_true.
      ENDIF.
    CATCH cx_root INTO DATA(lx_result).
      <ls_task>-state = 'U'.
      <ls_task>-message = lx_result->get_text( ).
      gv_ap_failed = abap_true.
  ENDTRY.
ENDFORM.

FORM ap_check_timeout.
  DATA lv_now TYPE timestamp.
  GET TIME STAMP FIELD lv_now.
  DATA(lv_seconds) = cl_abap_tstmp=>subtract(
    tstmp1 = lv_now tstmp2 = gv_ap_started ).
  IF lv_seconds >= pa_wait.
    gv_ap_timeout = abap_true.
    gv_ap_failed = abap_true.
  ENDIF.
ENDFORM.

FORM ap_worker.
  DATA: lv_context TYPE xstring,
        lv_result  TYPE xstring,
        lv_status  TYPE bapi_mtype VALUE 'E',
        lv_message TYPE bapi_msg,
        lv_company TYPE bukrs,
        lv_year    TYPE gjahr,
        lv_period  TYPE poper,
        ls_meta    TYPE ty_ap_meta.

  ls_meta-bukrs = pa_wbuk.
  ls_meta-werks = pa_wwrk.
  ls_meta-ryear = pa_ryear.
  ls_meta-poper = pa_poper.
  TRY.
      IMPORT context = lv_context FROM MEMORY ID 'ZACTP_CONTEXT'.
      IF sy-subrc <> 0 OR lv_context IS INITIAL.
        MESSAGE 'Worker can run only through the RFC dispatcher' TYPE 'E'.
      ENDIF.
      CALL TRANSFORMATION id SOURCE XML lv_context
        RESULT company = lv_company
               ryear = lv_year
               poper = lv_period
               percentages = gt_actcost_prc[]
               date_end = gv_date_end
               date_next = gv_date_next
               valuation_classes = gr_bklas[]
               detail = gv_ap_detail.
      IF lv_company <> pa_wbuk OR lv_year <> pa_ryear
         OR lv_period <> pa_poper OR pa_wwrk IS INITIAL
         OR ( p_s1 IS INITIAL AND p_s2 IS INITIAL )
         OR p_s3 = abap_true OR p_s4 = abap_true.
        MESSAGE 'Invalid worker company, period or processing step' TYPE 'E'.
      ENDIF.
      SELECT SINGLE k~bukrs
        FROM t001w AS w
        INNER JOIN t001k AS k ON k~bwkey = w~bwkey
        WHERE w~werks = @pa_wwrk AND w~bwkey = @pa_wwrk
        INTO @DATA(lv_actual_company).
      IF sy-subrc <> 0 OR lv_actual_company <> pa_wbuk.
        MESSAGE 'Invalid plant/company valuation assignment' TYPE 'E'.
      ENDIF.
      so_bukrs[] = VALUE #( ( sign = 'I' option = 'EQ' low = pa_wbuk ) ).
      so_werks[] = VALUE #( ( sign = 'I' option = 'EQ' low = pa_wwrk ) ).
      PERFORM auth_check.
      CLEAR gv_ap_bapierr.

* Do not call GET_DATA here: its company calculation is already snapshotted.
      PERFORM get_percogs.
      IF p_s2 = abap_true.
        PERFORM post.
        PERFORM save_db.
      ENDIF.
      ls_meta-materials = lines( gt_matactval ).
      ls_meta-documents = lines( gt_output ).
      ls_meta-cogs_lines = lines( gt_acdoca ).
      ls_meta-cons_lines = lines( gt_consumi ).
      IF gv_ap_bapierr = abap_true.
        lv_status = 'E'.
        lv_message = 'BAPI errors: inspect saved posting results for this plant'.
      ELSE.
        lv_status = 'S'.
        lv_message = 'Plant processing completed'.
      ENDIF.
    CATCH cx_root INTO DATA(lx_worker).
      lv_status = 'E'.
      lv_message = lx_worker->get_text( ).
* Roll back only uncommitted work. Earlier BAPI commits remain committed.
      ROLLBACK WORK.
  ENDTRY.

* Background returns counters and document results by default. Full material
* and diagnostic tables remain in DB, avoiding large RFC copies and parent RAM.
  IF gv_ap_detail IS INITIAL.
    FREE: gt_matactval[], gt_plnactval[], gt_matstockpost[],
          gt_acdoca[], gt_consumi[].
  ENDIF.
  CALL TRANSFORMATION id
    SOURCE meta = ls_meta
           output = gt_output[]
           matactval = gt_matactval[]
           plnactval = gt_plnactval[]
           stock = gt_matstockpost[]
           cogs = gt_acdoca[]
           consumption = gt_consumi[]
    RESULT XML lv_result.
  EXPORT payload = lv_result status = lv_status message = lv_message
    TO MEMORY ID 'ZACTP_RESULT'.
ENDFORM.

FORM ap_save_closing USING pv_before TYPE i.
  DATA: lt_post TYPE STANDARD TABLE OF ztco_fredut_post WITH DEFAULT KEY,
        ls_post TYPE ztco_fredut_post,
        lv_from TYPE i.
  lv_from = pv_before + 1.
  LOOP AT gt_output ASSIGNING FIELD-SYMBOL(<ls_output>) FROM lv_from.
    CLEAR ls_post.
    MOVE-CORRESPONDING <ls_output> TO ls_post.
    ls_post-mandt = sy-mandt.
    ls_post-type_post = 'RESULT'.
    APPEND ls_post TO lt_post.
  ENDLOOP.
  LOOP AT gt_actclosing ASSIGNING FIELD-SYMBOL(<ls_closing>).
    CLEAR ls_post.
    MOVE-CORRESPONDING <ls_closing> TO ls_post.
    ls_post-mandt = sy-mandt.
    ls_post-type_post = 'ACTCLOSING'.
    APPEND ls_post TO lt_post.
  ENDLOOP.
* Worker SAVE_DB already saved its own plant logs. Never delete/rewrite them
* from the controller. Closing document summaries have no plant in the AS-IS.
  DELETE FROM ztco_fredut_post
    WHERE rbukrs IN @so_bukrs
      AND ryear = @pa_ryear AND poper = @pa_poper
      AND werks = @space AND type_post = 'RESULT'.
  MODIFY ztco_fredut_post FROM TABLE lt_post.
  IF sy-subrc <> 0.
    ROLLBACK WORK.
    MESSAGE 'Closing log save failed: reconcile already posted documents'
      TYPE 'E'.
  ENDIF.
  COMMIT WORK AND WAIT.
  IF sy-subrc <> 0.
    MESSAGE 'Closing log commit failed; reconcile posted documents' TYPE 'E'.
  ENDIF.
ENDFORM.

FORM ap_print_summary.
  DATA: lv_ok        TYPE i,
        lv_bad       TYPE i,
        lv_materials TYPE i,
        lv_documents TYPE i.
  SKIP.
  WRITE: / 'Task states: S=success E=error U=unknown N=not started'.
  LOOP AT gt_ap_tasks INTO DATA(ls_task).
    WRITE: / ls_task-taskname, ls_task-bukrs, ls_task-werks,
             ls_task-state, ls_task-message,
           / '  Materials:', ls_task-meta-materials,
             'Document results:', ls_task-meta-documents.
    IF ls_task-state = 'S'.
      lv_ok += 1.
    ELSE.
      lv_bad += 1.
    ENDIF.
    lv_materials += ls_task-meta-materials.
    lv_documents += ls_task-meta-documents.
  ENDLOOP.
  WRITE: / 'Successful plants:', lv_ok, 'Other plants:', lv_bad,
         / 'Materials calculated:', lv_materials,
         / 'Plant document results (includes simulation/errors):', lv_documents.
  IF gv_ap_failed = abap_true.
    WRITE: / 'Run incomplete. No automatic retry of postings.',
           / 'Already committed documents are not undone by task failure.'.
  ELSE.
    WRITE: / 'All plant tasks completed successfully.'.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Include          Z_ACTFREDUT_F01
*&---------------------------------------------------------------------*

CLASS lcl_handle_events DEFINITION DEFERRED.
*---------------------------------------------------------------------*
*       CLASS lcl_handle_events DEFINITION
*---------------------------------------------------------------------*
* define a local class for handling events of cl_salv_table
*---------------------------------------------------------------------*
CLASS lcl_handle_events DEFINITION.
  PUBLIC SECTION.
    METHODS:
      on_user_command FOR EVENT added_function OF cl_salv_events
        IMPORTING e_salv_function.
ENDCLASS.                    "lcl_handle_events DEFINITION

*---------------------------------------------------------------------*
*       CLASS lcl_handle_events IMPLEMENTATION
*---------------------------------------------------------------------*
* implement the events for handling the events of cl_salv_table
*---------------------------------------------------------------------*
CLASS lcl_handle_events IMPLEMENTATION.
  METHOD on_user_command.
    PERFORM handle_user_command. " USING e_salv_function.
  ENDMETHOD.                    "on_user_command
ENDCLASS.                    "lcl_handle_events IMPLEMENTATION

*&---------------------------------------------------------------------*
*& Form print_table
*&---------------------------------------------------------------------*
FORM print_table USING p_table  TYPE table
                       p_print
                       p_title.

  DATA: ls_key     TYPE salv_s_layout_key,
        lo_columns TYPE REF TO cl_salv_columns_table,
        lo_column  TYPE REF TO cl_salv_column,
        go_layout  TYPE REF TO cl_salv_layout,
        go_display TYPE REF TO cl_salv_display_settings,
        go_table   TYPE REF TO cl_salv_table,
        go_events  TYPE REF TO cl_salv_events_table,
        lv_title   TYPE lvc_title.

  lv_title = p_title.

*    SORT p_table DESCENDING.
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = go_table
                              CHANGING  t_table      = p_table ).
      go_table->get_display_settings( )->set_list_header( value = lv_title ).
      lo_columns = go_table->get_columns( ).

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
      TRY.
          lo_column = lo_columns->get_column( 'TYPEEXP' ).
          lo_column->set_visible( abap_false ).
        CATCH cx_root.
      ENDTRY.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results
      lo_columns->set_optimize( ).

      TYPES: BEGIN OF wa_descr,
               c TYPE fieldname,
               s TYPE scrtext_s,
               m TYPE scrtext_m,
               l TYPE scrtext_l,
             END OF wa_descr.
      DATA: lt_descr TYPE TABLE OF wa_descr.
      FREE: lt_descr.
      lt_descr = VALUE #( ( c = 'ICON'      s = 'ICON'       m = 'ICON'                 l = 'ICON'                             )
                          ( c = 'HSL'       s = 'Imp. in DS' m = 'Amnt in Comp Cd Crcy' l = 'Amount in Company Code Currency'  )
                          ( c = 'POPER'     s = 'Period'     m = 'Posting period'       l = 'Posting period'                   )
                          ( c = 'RACCT'     s = 'Account'    m = 'Account Number'       l = 'Account Number'                   )
                          ( c = 'RHCUR'     s = 'CoCurr'     m = 'Company Code Currency' l = 'Company Code Currency'           ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'TYPEVAL'   s = 'Value type' m = 'Value type'           l = 'Value type'                       )
                          ( c = 'TYPEVAL_D' s = 'Vtype desc' m = 'Value type descr.'    l = 'Value type description'           )
                          ( c = 'TYPEEXP'   s = 'Cost type'  m = 'Cost type'            l = 'Cost type'                        )
                          ( c = 'TYPEEXP_D' s = 'Ctype desc' m = 'Cost type descr.'     l = 'Cost type description'            )
                          ( c = 'VALTYPE'   s = 'Eval. Type' m = 'Evaluation type'      l = 'Evaluation type'                  )
                          ( c = 'VALTYPE_D' s = 'Etype desc' m = 'Evaluat. type descr.' l = 'Evaluation type description'      )
                          ( c = 'RYEAR'     s = 'Year'       m = 'G/L Fiscal Year'      l = 'G/L Fiscal Year'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'RBUKRS'    s = 'CoCode'     m = 'Company Code'         l = 'Company Code'                     )
                          ( c = 'WERKS'     s = 'Plant'      m = 'Plant'                l = 'Plant'                            )
                          ( c = 'MATNR'     s = 'Material'   m = 'Material'             l = 'Material'                         )
                          ( c = 'KALNR'     s = 'CENo'       m = 'Cost EstimateNo'      l = 'Cost Estimate Number'             )
                          ( c = 'LBKUM'     s = 'StockQty'   m = 'Total Stock'          l = 'Stock Qty'                        ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'PMPRC'     s = '% Material' m = '% Material'           l = '% Material'                       )
                          ( c = 'FRPRC'     s = '% Freight'  m = '% Freight'            l = '% Freight'                        )
                          ( c = 'DUPRC'     s = '% Duties'   m = '% Duties'             l = '% Duties'                         )
                          ( c = 'STDFRPRC'  s = '%StdFr'     m = '% Freight Standard'   l = '% Freight Std'                    ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'CMLFRPRC'  s = '%ActFr'     m = '% Freight Cumulative' l = '% Freight Act'                    ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLTFRPRC'  s = '%DifFr'     m = '% Freight Delta'      l = '% Freight Delta'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'STDDUPRC'  s = '%StdDut'    m = '% Duties Standard'    l = '% Duties Std'                     ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'CMLDUPRC'  s = '%ActDut'    m = '% Duties Cumulative'  l = '% Duties Act'                     ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLTDUPRC'  s = '%DifDut'    m = '% Duties Delta'       l = '% Duties Delta'                   ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'KST001'    s = 'UniStdMat'  m = 'Uni Std Material'     l = 'Uni Std Material'                 ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'KST004'    s = 'UniStdFr'   m = 'Uni Std Freight'      l = 'Uni Std Freight'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'KST006'    s = 'UniStdDut'  m = 'Uni Std Duties'       l = 'Uni Std Duties'                   ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'CMLFRVAL'  s = 'UniActFr'   m = 'Uvalue Fcumulative'   l = 'Uni Act Freight'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLTFRVAL'  s = 'UniDifFr'   m = 'Uvalue Fdelta'        l = 'Uni Delta Freight'                ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'CMLDUVAL'  s = 'UniActDut'  m = 'Uvalue Dcumulative'   l = 'Uni Act Duties'                   ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLTDUVAL'  s = 'UniDifDut'  m = 'Uvalue Ddelta'        l = 'Uni Delta Duties'                 ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'CMLMPVAL'  s = 'UniActMat'  m = 'Uvalue Mcumulative'   l = 'Uni Act Material'                 ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLMPVAL'   s = 'UniDifMat'  m = 'Uvalue Mdelta'        l = 'Uni Delta Material'               ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'TOTMPVAL'  s = 'StokDifMat' m = 'Total value Material' l = 'Stock Delta Material'             ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLUTTVAL'  s = 'UniDifTot'  m = 'Totalvalue unitdelta' l = 'Uni Delta Total'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLFRTOT'   s = 'StockDifFr' m = 'Total Freight delta'  l = 'Stock Delta Freight'              ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLDUTOT'   s = 'StokDifDut' m = 'Total Duties delta'   l = 'Stock Delta Duties'               ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DLTTTVAL'  s = 'StokDifTot' m = 'Total value delta'    l = 'Stock Delta Total'                ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'DOCREF'    s = 'DocRef'     m = 'Document Reference'   l = 'Document Reference'               )
                          ( c = 'CURTP'     s = 'CurrT/ValV' m = 'Crcy Type/Valn View'  l = 'Currency Type and Valuation View' )
                          ( c = 'POSART'    s = 'Item type'  m = 'Item type'            l = 'Item type'                        )
                          ( c = 'JAHRPER'   s = 'YearPeriod' m = 'Year Period'          l = 'Year Period'                      )
                          ( c = 'CMUTTVAL'  s = 'UniActTot'  m = 'Totalvalue unitcumul' l = 'Uni Act Total'                    ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'CMTTTVAL'  s = 'StokActTot' m = 'Totalvalue cumulativ' l = 'Stock Act Total'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'TYPE'      s = 'Reval type' m = 'Revaluation type'     l = 'Revaluation type'                 )
                          ( c = 'STKVALMP'  s = 'StokActMat' m = 'Stock Act Material'   l = 'Stock Act Material'               ) "Modifica Gabriele Giovannangeli 22/05/2026
                          ( c = 'STKVALFR'  s = 'StockActFr' m = 'Stock Act Freight'    l = 'Stock Act Freight'                )
                          ( c = 'STKVALDU'  s = 'StockActDu' m = 'Stock Act Duties'     l = 'Stock Act Duties'                 )
                          ( c = 'ZCOUNT'    s = 'Line nr.'   m = 'Line number'          l = 'Line number'                      )
                          ( c = 'TOTSTMAT'  s = 'TotalStdM.' m = 'Total Standard Mat.'  l = 'Total Standard Material'          ) "Modifica Gabriele Giovannangeli 20/05/2026
                          ( c = 'TOTSTFRE'  s = 'TotalStdF.' m = 'Total Standard Fre.'  l = 'Total Standard Freight'           ) "Modifica Gabriele Giovannangeli 20/05/2026
                          ( c = 'TOTSTDUT'  s = 'TotalStdD.' m = 'Total Standard Dut.'  l = 'Total Standard Duties'            ) "Modifica Gabriele Giovannangeli 20/05/2026
                          ( c = 'TOTST'     s = 'Total Std.' m = 'Total Standard'       l = 'Total Standard'                   ) "Modifica Gabriele Giovannangeli 20/05/2026
                          ( c = 'TOTACT'    s = 'TotalAct'   m = 'Total Actual'         l = 'Total Actual'                     ) "Modifica Gabriele Giovannangeli 20/05/2026
                          ( c = 'MATVARPERC' s = '% Var Mat.' m = '% Variance Material' l = '% Variance Material'              ) "Modifica Gabriele Giovannangeli 21/05/2026
                          ( c = 'FREVARPERC' s = '% Var Fre.' m = '% Variance Freight'  l = '% Variance Freight'               ) "Modifica Gabriele Giovannangeli 21/05/2026
                          ( c = 'DUTVARPERC' s = '% Var Dut.' m = '% Variance Duties'   l = '% Variance Duties'                ) "Modifica Gabriele Giovannangeli 21/05/2026
                          ( c = 'TOTVARPERC' s = '& Tot Var.' m = '% Total Act Variance'  l = '% Total Actual Variance'        ) "Modifica Gabriele Giovannangeli 25/05/2026
                          ( c = 'TYPEEXP'    s = 'Type'      m = 'Cost Type'            l = 'Cost Type'                        ) "Modifica Luca Animati 17/07/2026
*Begin of A.Scotti 31.09.2026 ****

( c = 'PREV_VALUE'
s = 'Prev FY'
m = 'Previous FY Cum Stk'
l = 'Previous FY cumulative stock values' )

( c = 'PREV_PERC'
s = '% Std'
m = '% Standard'
l = '% Standard' )

( c = 'CURR_VALUE'
s = 'YTD Purch.'
m = 'YTD Purchase Values'
l = 'YTD Purchase Values' )

( c = 'CURR_PERC'
s = '%YTD Purch'
m = '% YTD Purch. Values'
l = '% YTD Purchase Values' )

( c = 'CUM_VALUE'
s = 'Sum Cum.'
m = 'Sum Cumulative'
l = 'Sum Cumulative Values' )

( c = 'CUM_PERC'
s = '% Sum Cum'
m = '% Sum Cumulative'
l = '% Sum Cumulative Values' )

( c = 'TYPEEXP_D'
s = 'Type'
m = 'Cost Type'
l = 'Cost Type' )

( c = 'PURCH_PERC'
s = '% Prev FY'
m = '% Prev FY Cum Stock'
l = '% Previous FY cumulative stock value' )

*                            ( c = 'PREV_VALUE' s = 'Prev. per. Cum'  m = 'Prev. period Cum Stk' l = 'Previous period cumulative stock values') "Modifica Luca Animati 17/07/2026
**                           ( c = 'PREV_PERC'  s = '% Prev'    m = '% Previous'           l = '% Previous Stock'                 ) "Modifica Luca Animati 20/07/2026
*                            ( c = 'PREV_PERC'  s = '% Std'     m = '% Standard'           l = '% Standard'                       ) "Modifica Luca Animati 17/07/2026
*"                           ( c = 'CURR_VALUE' s = 'Curr Val'  m = 'Current Stock'        l = 'Current Stock Value'              ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CURR_VALUE' s = 'Curr. per. purch.'  m = 'Curr. per. purch. val.' l = 'Current Period Purchase Values')
*"                           ( c = 'CURR_PERC'  s = '% Curr'    m = '% Current'            l = '% Current Stock'                  ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CURR_PERC'  s = '% Curr. per. purch.' m = '% Curr. per. purch. val.' l = '% Current Period Purchase Values')
*"                           ( c = 'CUM_VALUE'  s = 'Cum Val'   m = 'Cumulative Stock'     l = 'Cumulative Stock Value'           ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CUM_VALUE'  s = 'Sum cum. val.'   m = 'Sum Cumulative Values'  l = 'Sum Cumulative Values'   )
*"                           ( c = 'CUM_PERC'   s = '% Cum'     m = '% Cumulative'         l = '% Cumulative Stock'               ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CUM_PERC'   s = '% Sum cum. val.'   m = '% Sum Cumulative Values'  l = '% Sum Cumulative Values'               )
*                            ( c = 'TYPEEXP_D'  s = 'Type'      m = 'Cost Type'            l = 'Cost Type'                        ) "Modifica Luca Animati 20/07/2026
*       "                    ( c = 'PURCH_PERC' s = 'Purc % Prev.'  m = 'Purch % Prev Stock'  l = 'Purchase % Previous Stock'     )
*                            ( c = 'PURCH_PERC' s = '% prev. per. cum. stock'  m = '% prev. per. cum. stock val.'  l = '% Previous period cumulative stock values') "Modifica Luca Animati 20/07/2026
                        ).

** End of A.Scotti 31.09.2026

      LOOP AT lt_descr INTO DATA(ls_descr).
        TRY.
            lo_column = lo_columns->get_column( ls_descr-c ).
            lo_column->set_short_text( ls_descr-s ).
            lo_column->set_medium_text( ls_descr-m ).
            lo_column->set_long_text( ls_descr-l ).
          CATCH cx_root.
        ENDTRY.
      ENDLOOP.

      " Configurazione layout
      ls_key-report = sy-repid.
      go_layout = go_table->get_layout( ).
      go_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
      go_layout->set_key( ls_key ).

      "L.A. - Fix: Add ALV Layout selection in "Revaluation table results"
      IF p_layo IS NOT INITIAL AND p_s4 IS NOT INITIAL.
        go_layout->set_initial_layout( p_layo ).
      ENDIF.

      " Impostazioni di visualizzazione
      go_display = go_table->get_display_settings( ).
      go_display->set_striped_pattern( abap_true ).

      " Abilita le funzioni ALV
      go_table->get_functions( )->set_all( abap_true ).
      go_table->get_functions( )->set_view_excel( abap_false ).

      IF p_s1 IS NOT INITIAL.
        go_table->set_screen_status(
          pfstatus      = 'STANDARD'
          report        = sy-repid ).

      ELSEIF p_s4 IS NOT INITIAL.    "Modifica Gabriele Giovannangeli 20/05/2026
        go_table->set_screen_status(
        pfstatus        = 'STANDARD_REPORT'
        report          = sy-repid ).

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
      ELSEIF p_s3 IS NOT INITIAL.
        go_table->set_screen_status(
        pfstatus        = 'STANDARD_POST_VIEW'
        report          = sy-repid ).
*End L.A. - Fix: Add "% Freight & Duties" Button in View results

      ELSE.
        go_table->set_screen_status(
          pfstatus      = 'STANDARD_POST'
          report        = sy-repid ).
      ENDIF.

      DATA lr_events TYPE REF TO cl_salv_events_table.

      lr_events = go_table->get_event( ).

      DATA gr_events    TYPE REF TO lcl_handle_events.

      CREATE OBJECT gr_events.

      SET HANDLER gr_events->on_user_command FOR lr_events.

      DATA lr_selections TYPE REF TO cl_salv_selections.

      ls_key-report = sy-repid.
      go_table->get_functions( )->set_all( abap_true ).
      go_table->display( ).

    CATCH cx_salv_msg.
  ENDTRY.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form set_init_data
*&---------------------------------------------------------------------*
FORM set_init_data.

  DATA: lv_kokrs  TYPE kokrs,
        lv_gjahr  TYPE gjahr,
        lv_period TYPE poper.

  lv_gjahr = sy-datum(4).
  lv_period = sy-datum+4(2).

* get previous period
  CALL METHOD cl_fagl_r_obj_co_services=>get_previous_period
    EXPORTING
      iv_kokrs           = lv_kokrs
      iv_gjahr           = lv_gjahr
      iv_period          = lv_period
      iv_periv           = 'K0'
    IMPORTING
      ev_previous_period = pa_poper
      ev_gjahr           = pa_ryear
    EXCEPTIONS
      error_occured      = 1
      OTHERS             = 2.

  SELECT valsign valoption valfrom valto
    INTO TABLE gr_hkont_fre
      FROM setleaf
  WHERE setname = co_fre.
  SELECT valsign valoption valfrom valto
    INTO TABLE gr_hkont_dut
      FROM setleaf
  WHERE setname = co_dut.
  SELECT valsign valoption valfrom valto
    INTO TABLE gr_hkont_pur
      FROM setleaf
  WHERE setname = co_pur.

*Begin of A.Scotti 30.09.2026 ****
  SELECT valsign valoption valfrom valto
    INTO TABLE gr_hkont_inv
      FROM setleaf
  WHERE setname = co_inv.
*End of A.Scotti 30.09.2026 ****


*Begin of A.Scotti 05.10.2026 ****
  SELECT valsign valoption valfrom valto
    INTO TABLE gr_hkont_inv_ovh
    FROM setleaf
    WHERE setname = co_inv_ovh.
*End of A.Scotti 05.10.2026 ****

*Begin L.A. - Fix: Filter BKLAS with set
  SELECT *
    FROM setleaf
    INTO TABLE @DATA(lt_setleaf)
   WHERE setname = 'ZCO_ACTFREDUT_BKLASINCL'.
  LOOP AT lt_setleaf INTO DATA(ls_setleaf).
    APPEND VALUE #(
      sign   = 'I'
      option = 'EQ'
      low    = ls_setleaf-valfrom
    ) TO gr_bklas.
  ENDLOOP.
*End L.A. - Fix: Filter BKLAS with set

  IF gr_hkont_fre[] IS INITIAL OR gr_hkont_dut[] IS INITIAL OR gr_hkont_pur[] IS INITIAL
    OR gr_hkont_inv[] IS INITIAL  OR gr_hkont_inv_ovh[] IS INITIAL. "Mod A.Scotti 30.09.2026
    MESSAGE TEXT-e01 TYPE 'E' DISPLAY LIKE 'I'.
    RETURN.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form prepare_output
*&---------------------------------------------------------------------*
FORM prepare_output  USING pv_type
                           ps_objkey
                           ps_return TYPE bapiret2
                           lv_count
                           lv_plant
                           ls_documentheader TYPE bapiache09
                           lv_reval.

  DATA: ls_output TYPE ty_output.
  FREE: ls_output.

  IF ps_return-type CA 'AEX'.
    MESSAGE ID ps_return-id TYPE ps_return-type NUMBER ps_return-number
         WITH ps_return-message_v1 ps_return-message_v2 ps_return-message_v3 ps_return-message_v4 INTO ls_output-message.
  ENDIF.

*@08@  ICON_GREEN_LIGHT
*@09@  ICON_YELLOW_LIGHT
*@0A@  ICON_RED_LIGHT
*@EB@  ICON_LIGHT_OUT
  CASE pv_type.
    WHEN 'E'.
      ls_output-icon  = '@0A@'.
    WHEN 'S'.
      ls_output-icon  = '@08@'.
      IF p_sim = abap_true.
        ls_output-message = 'Simulation: accounting document check completed'.
      ELSE.
        ls_output-message = 'Accounting registration successfully completed'.
      ENDIF.
      ls_output-belnr  = ps_objkey(10).
    WHEN 'W'.
      ls_output-icon  = '@09@'.
    WHEN OTHERS.
      ls_output-icon  = '@EB@'.
  ENDCASE.
  ls_output-poper  = ls_documentheader-fis_period.
  ls_output-ryear  = ls_documentheader-fisc_year.
  ls_output-rbukrs = ls_documentheader-comp_code.
  ls_output-werks  = lv_plant.
  ls_output-posnr  = lv_count.
  ls_output-type   = lv_reval.
  IF ls_output-belnr IS INITIAL.
    gv_doc += 1.
    IF pa_wkr = abap_true.
* Plant-specific synthetic IDs avoid collisions between simulation workers.
      ls_output-belnr =
        |T{ pa_wwrk WIDTH = 4 ALIGN = LEFT PAD = '_' }{ gv_doc WIDTH = 5 ALIGN = RIGHT PAD = '0' }|.
    ELSE.
      ls_output-belnr = |Doc.test{ gv_doc }|.
    ENDIF.
  ENDIF.
  APPEND ls_output TO gt_output.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form print_data
*&---------------------------------------------------------------------*
FORM print_data.

  PERFORM print_table USING gt_actfredut p_s1 TEXT-c01.

  IF sy-batch = abap_true.
    PERFORM print_table USING gt_actcost_prc p_s1 TEXT-c02.
    PERFORM print_table USING gt_plnactval p_s1   TEXT-c03.
    PERFORM print_table USING gt_matactval p_s1   TEXT-c04.
  ENDIF.


ENDFORM.

*Begin L.A. - Fix: Add new Button in View results
*Form to fill gt_act_recap to be visualized by the % Freight & Duties button
FORM build_act_recap.

* Begin of A.Scotti 05.10.2026
*    DATA: lt_act_exp  TYPE TABLE OF ztco_act_exp,
*          lt_act_prc  TYPE TABLE OF ztco_act_perc,
*          ls_purchase LIKE gs_act_recap.

  DATA: lt_act_exp             TYPE TABLE OF ztco_act_exp,
        lt_act_prc             TYPE TABLE OF ztco_act_perc,
        ls_purchase            LIKE gs_act_recap,
        lv_prev_purchase_value TYPE acdoca-hsl.
* End of A.Scotti 05.10.2026

  CLEAR: lt_act_prc, lt_act_exp, ls_purchase.
  REFRESH gt_act_recap.

*Filter records selected by parameters and select options
  SELECT *
    FROM ztco_act_exp
    INTO TABLE lt_act_exp
    WHERE poper  = pa_poper
      AND ryear  = pa_ryear
      AND rbukrs IN so_bukrs.

  SELECT *
    FROM ztco_act_perc
    INTO TABLE lt_act_prc
    WHERE poper  = pa_poper
      AND ryear  = pa_ryear
      AND rbukrs IN so_bukrs.

* SELECT *
*   FROM ztco_act_exp as exp JOIN ztco_act_perc as perc
*   ON  exp~poper eq perc~poper
*   AND exp~ryear eq perc~ryear
*   AND exp~rbukrs eq perc~rbukrs.

  LOOP AT lt_act_exp ASSIGNING FIELD-SYMBOL(<fs_exp>).

    READ TABLE gt_act_recap ASSIGNING FIELD-SYMBOL(<fs_recap>)
      WITH KEY poper   = <fs_exp>-poper
               ryear   = <fs_exp>-ryear
               rbukrs  = <fs_exp>-rbukrs
               typeexp = <fs_exp>-typeexp.
    IF sy-subrc <> 0.
      CLEAR gs_act_recap.
      gs_act_recap-poper   = <fs_exp>-poper.
      gs_act_recap-ryear   = <fs_exp>-ryear.
      gs_act_recap-rbukrs  = <fs_exp>-rbukrs.
      gs_act_recap-typeexp = <fs_exp>-typeexp.
      CASE <fs_exp>-typeexp.
        WHEN co_pm.
*                gs_act_recap-typeexp_d = 'PURCHASE'.
          gs_act_recap-typeexp_d = 'INV/PURCHASE'. "Mod A.Scotti 31.09.2026
        WHEN co_fe.
          gs_act_recap-typeexp_d = 'FREIGHT'.
        WHEN co_du.
          gs_act_recap-typeexp_d = 'DUTIES'.
      ENDCASE.
      gs_act_recap-rhcur   = <fs_exp>-rhcur.
      APPEND gs_act_recap TO gt_act_recap.

      READ TABLE gt_act_recap ASSIGNING <fs_recap>
        INDEX lines( gt_act_recap ).
    ENDIF.
    CASE <fs_exp>-typeval.
      WHEN co_prevmonth.
        <fs_recap>-prev_value = <fs_exp>-hsl.
      WHEN co_currmonth.
        "somma cumulata YTD
        <fs_recap>-curr_value = <fs_recap>-curr_value + <fs_exp>-hsl.

      WHEN co_cumulative.
        <fs_recap>-cum_value = <fs_exp>-hsl.
    ENDCASE.
  ENDLOOP.

  LOOP AT gt_act_recap ASSIGNING FIELD-SYMBOL(<fs_recap2>).

    READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_std>)
      WITH KEY poper  = <fs_recap2>-poper
               ryear  = <fs_recap2>-ryear
               rbukrs = <fs_recap2>-rbukrs
               valtype = co_s.
    IF sy-subrc = 0.
      CASE <fs_recap2>-typeexp.
        WHEN co_pm.
          <fs_recap2>-prev_perc = <fs_std>-pmprc.
        WHEN co_fe.
          <fs_recap2>-prev_perc = <fs_std>-frprc.
        WHEN co_du.
          <fs_recap2>-prev_perc = <fs_std>-duprc.
      ENDCASE.
    ENDIF.


** Begin of A.Scotti 01.10.2026

**------------------New "Purchase % Prevoius Stock" Field Assignment----------------
**      READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_std_perc>)
**       WITH KEY poper   = <fs_recap2>-poper
**                ryear   = <fs_recap2>-ryear
**                rbukrs  = <fs_recap2>-rbukrs
**                valtype = co_s.
**      IF sy-subrc = 0.
**        CASE <fs_recap2>-typeexp.
**          WHEN co_pm.
*          IF lv_prev_value IS INITIAL OR lv_prev_value EQ 0.
*            <fs_recap2>-purch_perc = 0.
*          ELSE.
**        START Jacopo Casonatto PwC 03.08.2026 11:10:04
**        <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / lv_prev_value ) * 100.
*            IF <fs_recap2>-typeexp EQ 'FE'.
*              <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / lv_prev_value_cm ) * 100.
*            ELSEIF <fs_recap2>-typeexp EQ 'DU'.
*              <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / lv_prev_value_cm ) * 100.
*            ELSE.
*              <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / <fs_recap2>-prev_value ) * 100.
*            ENDIF.
*
**        END Jacopo Casonatto PwC 03.08.2026 11:10:14
*          ENDIF.
*
**          WHEN co_fe.
**            <fs_recap2>-purch_perc = <fs_std_perc>-frprc
**                                   / <fs_std_perc>-pmprc * 100.
**          WHEN co_du.
**            <fs_recap2>-purch_perc = <fs_std_perc>-duprc
**                                   / <fs_std_perc>-pmprc * 100.
**        ENDCASE.
**      ENDIF.
**------------------End New field----------------

**------------------ Previous FY cumulative stock percentage ----------------
*
*      READ TABLE gt_act_recap
*        ASSIGNING FIELD-SYMBOL(<fs_recap_pm_prev>)
*        WITH KEY poper = <fs_recap2>-poper
*                 ryear = <fs_recap2>-ryear
*                 rbukrs = <fs_recap2>-rbukrs
*                 typeexp = co_pm.
*
*      IF sy-subrc = 0
*         AND <fs_recap_pm_prev>-prev_value IS NOT INITIAL.
*
*        CASE <fs_recap2>-typeexp.
*
*          WHEN co_pm.
*            <fs_recap2>-purch_perc = 100.
*
*          WHEN co_fe.
*            <fs_recap2>-purch_perc =
*              ( <fs_recap2>-prev_value /
*                <fs_recap_pm_prev>-prev_value ) * 100.
*
*          WHEN co_du.
*            <fs_recap2>-purch_perc =
*              ( <fs_recap2>-prev_value /
*                <fs_recap_pm_prev>-prev_value ) * 100.
*
*        ENDCASE.
*
*      ELSE.
*
*        <fs_recap2>-purch_perc = 0.
*
*      ENDIF.
*
**------------------ End Previous FY cumulative stock percentage ----------------

*------------------ Previous FY cumulative stock percentage ----------------
* Begin of A.Scotti 05.10.2026
* Calculate Previous FY percentage separately for each company code

    CLEAR lv_prev_purchase_value.

    LOOP AT lt_act_exp ASSIGNING FIELD-SYMBOL(<fs_exp_prev_pm>)
      WHERE poper = <fs_recap2>-poper
        AND ryear = <fs_recap2>-ryear
        AND rbukrs = <fs_recap2>-rbukrs
        AND typeexp = co_pm
        AND typeval = co_prevmonth.

      lv_prev_purchase_value =
        lv_prev_purchase_value + <fs_exp_prev_pm>-hsl.

    ENDLOOP.

    IF lv_prev_purchase_value IS NOT INITIAL.

      CASE <fs_recap2>-typeexp.

        WHEN co_pm.
          <fs_recap2>-purch_perc = 100.

        WHEN co_fe.
          <fs_recap2>-purch_perc =
            ( <fs_recap2>-prev_value /
              lv_prev_purchase_value ) * 100.

        WHEN co_du.
          <fs_recap2>-purch_perc =
            ( <fs_recap2>-prev_value /
              lv_prev_purchase_value ) * 100.

      ENDCASE.

    ELSE.

      <fs_recap2>-purch_perc = 0.

    ENDIF.

* End of A.Scotti 05.10.2026
*------------------ End Previous FY cumulative stock percentage ----------------




*** END of Mod. A.Scotti 01.10.2026

    READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_month>)
      WITH KEY poper  = <fs_recap2>-poper
               ryear  = <fs_recap2>-ryear
               rbukrs = <fs_recap2>-rbukrs
               valtype = co_m.
    IF sy-subrc = 0.
      CASE <fs_recap2>-typeexp.
        WHEN co_pm.
          <fs_recap2>-curr_perc = <fs_month>-pmprc.
        WHEN co_fe.
          <fs_recap2>-curr_perc = <fs_month>-frprc.
        WHEN co_du.
          <fs_recap2>-curr_perc = <fs_month>-duprc.
      ENDCASE.
    ENDIF.

    READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_cum>)
      WITH KEY poper  = <fs_recap2>-poper
               ryear  = <fs_recap2>-ryear
               rbukrs = <fs_recap2>-rbukrs
               valtype = co_c.
    IF sy-subrc = 0.
      CASE <fs_recap2>-typeexp.
        WHEN co_pm.
          <fs_recap2>-cum_perc = <fs_cum>-pmprc.
        WHEN co_fe.
          <fs_recap2>-cum_perc = <fs_cum>-frprc.
        WHEN co_du.
          <fs_recap2>-cum_perc = <fs_cum>-duprc.
      ENDCASE.
    ENDIF.
  ENDLOOP.

ENDFORM.
*End L.A. - Fix: Add new Button in View results

"Begin L.A. - Fix: Add ALV Layout selection in "Revaluation table results"
FORM salv_layout.

  DATA ls_variant TYPE disvariant.

  ls_variant-report = sy-repid.
  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant    = ls_variant
      i_save        = 'A'
    IMPORTING
      es_variant    = ls_variant
    EXCEPTIONS
      not_found     = 1
      program_error = 2
      OTHERS        = 3.
  IF sy-subrc = 0.
    p_layo = ls_variant-variant.
  ENDIF.
ENDFORM.
"End L.A. - Fix: Add ALV Layout selection in "Revaluation table results"


*&---------------------------------------------------------------------*
*& Form handle_user_command
*&---------------------------------------------------------------------*
FORM handle_user_command .

  CASE sy-ucomm.
    WHEN '&TB1'.
      PERFORM print_table USING gt_actfredut    'X' TEXT-c01.
    WHEN '&TB2'.
      PERFORM print_table USING gt_actcost_prc  'X' TEXT-c02.
    WHEN '&TB3'.
      PERFORM print_table USING gt_plnactval    'X' TEXT-c03.
    WHEN '&TB4'.
      PERFORM print_table USING gt_matactval    'X' TEXT-c04.
    WHEN '&TB5'.
      PERFORM print_table USING gt_matstockpost 'X' TEXT-c05.
    WHEN '&TB6'.
      PERFORM print_table USING gt_acdoca       'X' TEXT-c06.
    WHEN '&TB7'.
      PERFORM print_table USING gt_consumi      'X' TEXT-c07.
    WHEN '&TB8'.
      PERFORM print_table USING gt_actclosing   'X' TEXT-c09.
*     Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
    WHEN '&TB9'.
      PERFORM build_act_recap.
      PERFORM print_table USING gt_act_recap    'X' TEXT-c10.
*     End L.A. - Fix: Add "% Freight & Duties" Button in View results
    WHEN '&TB0'.
      PERFORM print_table USING gt_output       'X' TEXT-c08.
    WHEN '&BACK'.
      LEAVE TO SCREEN 0.
    WHEN '&EXIT'.
      LEAVE PROGRAM.
    WHEN OTHERS.
  ENDCASE.

ENDFORM.
**----------------------------------------------------------------------*
***INCLUDE Z_ACTFREDUT_F02.
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Form auth_check
*&---------------------------------------------------------------------*
FORM auth_check.

*Begin of A.Scotti 01.10.2026

*  SORT so_bukrs[] BY low.
*  LOOP AT so_bukrs[] ASSIGNING FIELD-SYMBOL(<fs_bukrs>).
*    DATA lv_bukrs TYPE bukrs.
*    IF <fs_bukrs>-low NE lv_bukrs.
*      lv_bukrs = <fs_bukrs>-low.
*      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
*      ID 'ACTVT' FIELD '03'
*      ID 'BUKRS' FIELD lv_bukrs.
*      IF sy-subrc <> 0.
*        MESSAGE 'Non sei autorizzato a visualizzare questa Società' TYPE 'S'DISPLAY LIKE 'E'.
*        LEAVE LIST-PROCESSING.
*      ENDIF.
*    ENDIF.
*    CLEAR lv_bukrs.
*  ENDLOOP.
*
*ENDFORM.

  SELECT bukrs
     FROM t001
     WHERE bukrs IN @so_bukrs[]
     INTO TABLE @DATA(lt_bukrs_auth).

  LOOP AT lt_bukrs_auth INTO DATA(lv_bukrs_auth).

    AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
      ID 'ACTVT' FIELD '03'
      ID 'BUKRS' FIELD lv_bukrs_auth.

    IF sy-subrc <> 0.
      MESSAGE 'You are not authorized to display this Company Code'
        TYPE 'E'.
    ENDIF.

  ENDLOOP.

*End of A.Scotti 01.10.2026

ENDFORM.



*&---------------------------------------------------------------------*
*& Form get_data
*&---------------------------------------------------------------------*
FORM get_data.

*  PERFORM get_default_data. Mod A.Scotti 01.10.2026
  PERFORM get_actfedut_perfedut.
  PERFORM get_percogs.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_default_data
*&---------------------------------------------------------------------*
*FORM get_default_data.
*
*  DATA: lv_kokrs     TYPE kokrs.
*
*  FREE: gv_poper_pm, gv_ryear_pm.
*
** get previous period
*  CALL METHOD cl_fagl_r_obj_co_services=>get_previous_period
*    EXPORTING
*      iv_kokrs           = lv_kokrs
*      iv_gjahr           = pa_ryear
*      iv_period          = pa_poper
*      iv_periv           = 'K0'
*    IMPORTING
*      ev_previous_period = gv_poper_pm
*      ev_gjahr           = gv_ryear_pm
*    EXCEPTIONS
*      error_occured      = 1
*      OTHERS             = 2.
*  IF sy-subrc <> 0.
**     Implement suitable error handling here
*  ENDIF.
*
*ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_actfedut_perfedut
*&---------------------------------------------------------------------*
*FORM get_actfedut_perfedut.
*
*  DATA: ls_actfredut    TYPE ty_actfredut,
*        lv_hsl_month_fe TYPE acdoca-hsl,
*        lv_hsl_month_du TYPE acdoca-hsl,
*        lv_hsl_month_pm TYPE acdoca-hsl.
*
*
*****************************************************
** Fill tables:
**     gt_actfredut
**     gt_actcost_prc
*****************************************************
*
*  SELECT DISTINCT bukrs, waers
*    FROM t001
*      INTO TABLE @DATA(lt_curr)
*        WHERE bukrs IN @so_bukrs[].
**Inizio modifiche Gabriele Giovannangeli 18/05/2026
**  SELECT  rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
**    FROM acdoca
**      WHERE ( ( poper = @pa_poper AND ryear = @pa_ryear ) OR ( poper = @gv_poper_pm AND ryear = @gv_ryear_pm ) )
**        AND rbukrs IN @so_bukrs
**        AND ( racct IN @gr_hkont_fre[] OR racct IN @gr_hkont_dut[] OR racct IN @gr_hkont_pur[] )
**        AND rldnr = '0L'
**          INTO TABLE @DATA(lt_acdoca).
*
*  SELECT  rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
*    FROM acdoca
*      WHERE ( ( poper = @pa_poper AND ryear = @pa_ryear ) OR ( poper = @gv_poper_pm AND ryear = @gv_ryear_pm ) )
*        AND rbukrs IN @so_bukrs
*        AND werks IN @so_werks
*        AND ( racct IN @gr_hkont_fre[] OR racct IN @gr_hkont_dut[] OR racct IN @gr_hkont_pur[] )
*        AND rldnr = '0L'
*          INTO TABLE @DATA(lt_acdoca).
**Fine modifiche Gabriele Giovannangeli 18/05/2026
*  LOOP AT lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).
*
*    FREE ls_actfredut.
*    MOVE-CORRESPONDING <fs_acdoca> TO ls_actfredut.
*
**   Fill GT_ACTFREDUT-TYPEVAL
*    IF <fs_acdoca>-poper = pa_poper.
*      ls_actfredut-typeval   = co_currmonth.
*      ls_actfredut-typeval_d = co_currmonth_long.
*    ELSE.
*      CONTINUE.
*      ls_actfredut-typeval   = co_prevmonth.
*      ls_actfredut-typeval_d = co_prevmonth_long.
*      ls_actfredut-poper     = pa_poper.
*      ls_actfredut-ryear     = pa_ryear.
*    ENDIF.
*
**   Fill GT_ACTFREDUT-TYPEEXP
*    IF gr_hkont_fre[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_fre[].
*      ls_actfredut-typeexp   = co_fe.
*      ls_actfredut-typeexp_d = co_fe_long.
*    ENDIF.
*    IF gr_hkont_dut[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_dut[].
*      ls_actfredut-typeexp   = co_du.
*      ls_actfredut-typeexp_d = co_du_long.
*    ENDIF.
*    IF gr_hkont_pur[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_pur[].
*      ls_actfredut-typeexp   = co_pm.
*      ls_actfredut-typeexp_d = co_pm_long.
*    ENDIF.
*
**   Collect for PM and CM
*    COLLECT ls_actfredut INTO gt_actfredut.
*    CLEAR ls_actfredut.
*  ENDLOOP.
*  LOOP AT so_bukrs[] ASSIGNING FIELD-SYMBOL(<fs_bukrs>).
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_afd>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                      typeexp = co_pm
*                                                                      typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_fredut>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                           typeexp = co_pm
*                                                                           typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_pm.
*        ls_actfredut-typeexp_d = co_pm_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
**        APPEND ls_actfredut TO gt_actfredut.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_fe
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_fe
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_fe.
*        ls_actfredut-typeexp_d = co_fe_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
**        APPEND ls_actfredut TO gt_actfredut.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_du
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_du
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_du.
*        ls_actfredut-typeexp_d = co_du_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
**        APPEND ls_actfredut TO gt_actfredut.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*  ENDLOOP.
*
*  CONCATENATE pa_ryear pa_poper+1(2) '01' INTO DATA(lv_date_start).
*  DATA: lv_date TYPE sy-datum.
*  lv_date = lv_date_start.
*  CALL FUNCTION 'LAST_DAY_OF_MONTHS'
*    EXPORTING
*      day_in            = lv_date
*    IMPORTING
*      last_day_of_month = gv_date_end
*    EXCEPTIONS
*      day_in_no_date    = 1
*      OTHERS            = 2.
*
*  DATA: lv_date_init TYPE sy-datum.
*  lv_date_init = gv_date_end.
*  lv_date_init+6(2) = '01'.
*  CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
*    EXPORTING
*      date      = lv_date_init
*      days      = '00'
*      months    = '01'
*      signum    = '+'
*      years     = '00'
*    IMPORTING
*      calc_date = gv_date_next.
*
*  LOOP AT so_bukrs[] INTO DATA(ls_rows).
*    CLEAR gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_pm.
*    gs_actfredut-typeexp_d = co_pm_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act>) WITH KEY rbukrs  = ls_rows-low
*                                                                      typeexp = co_pm.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_fe.
*    gs_actfredut-typeexp_d = co_fe_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_fe.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_du.
*    gs_actfredut-typeexp_d = co_du_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_du.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*  ENDLOOP.
*
*  SELECT DISTINCT *
*    FROM ztco_matactval
*      INTO TABLE @DATA(lt_mat)
*        WHERE rbukrs IN @so_bukrs[]
*          AND poper = @gv_poper_pm
*          AND werks IN @so_werks    "Modifica Gabriele Giovannangeli 18/05/2026
*          AND ryear = @gv_ryear_pm
*          AND bklas in @gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*
*  DATA: lv_stkvalmp TYPE acdoca-hsl,
*        lv_stkvalfr TYPE acdoca-hsl,
*        lv_stkvaldu TYPE acdoca-hsl.
*
*  LOOP AT lt_mat ASSIGNING FIELD-SYMBOL(<fs_mat>).
*    lv_stkvalmp += <fs_mat>-stkvalmp.
*    lv_stkvalfr += <fs_mat>-stkvalfr.
*    lv_stkvaldu += <fs_mat>-stkvaldu.
*  ENDLOOP.
*
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_pm>) WHERE poper  = gv_date_next+4(2)
*                                                            AND ryear   = gv_date_next(4)
*                                                            AND typeval = co_prevmonth.
*    IF <fs_act_pm>-typeexp = co_pm.
*      <fs_act_pm>-hsl = lv_stkvalmp.
*    ELSEIF <fs_act_pm>-typeexp = co_fe.
*      <fs_act_pm>-hsl = lv_stkvalfr.
*    ELSEIF <fs_act_pm>-typeexp = co_du.
*      <fs_act_pm>-hsl = lv_stkvaldu.
*    ENDIF.
*    <fs_act_pm>-poper = pa_poper.
*    <fs_act_pm>-ryear = pa_ryear.
*  ENDLOOP.
*
*  "--- 2) Aggiungo una riga di subtotale per ogni (A,B)
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut_collect>) WHERE typeval = co_prevmonth.
*    MOVE-CORRESPONDING <fs_actfredut_collect> TO ls_actfredut.
*    ls_actfredut-typeval   = co_cumulative.
*    ls_actfredut-typeval_d = co_cumulative_long.
*    CLEAR: ls_actfredut-racct, ls_actfredut-hsl.
*
*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty>) WHERE rbukrs  = ls_actfredut-rbukrs
*                                                                    AND typeexp = ls_actfredut-typeexp
*                                                                    AND typeval <> co_cumulative.
*      IF ls_actfredut-rhcur IS INITIAL.
*        ls_actfredut-rhcur = <fs_freightduty>-rhcur.
*      ENDIF.
*      ls_actfredut-hsl += <fs_freightduty>-hsl.
*    ENDLOOP.
*
**    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty>) WITH KEY rbukrs = ls_actfredut-rbukrs
**                                                                              typeexp = ls_actfredut-typeexp
**                                                                              typeval = co_prevmonth.
**    IF sy-subrc EQ 0.
**      ls_actfredut-racct = <fs_freightduty>-racct.
**      ls_actfredut-rhcur = <fs_freightduty>-rhcur.
**      READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty2>) WITH KEY rbukrs = ls_actfredut-rbukrs
**                                                                                 typeexp = ls_actfredut-typeexp
**                                                                                 typeval = co_currmonth.
**      IF sy-subrc EQ 0.
**        ls_actfredut-hsl = <fs_freightduty>-hsl + <fs_freightduty2>-hsl.
**      ELSE.
**        ls_actfredut-hsl = <fs_freightduty>-hsl.
**      ENDIF.
**    ENDIF.
*
*    APPEND ls_actfredut TO gt_actfredut.
*    CLEAR ls_actfredut.
*
*  ENDLOOP.
*
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_frdu>) WHERE rhcur IS INITIAL.
*    READ TABLE lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr>) WITH KEY bukrs = <fs_frdu>-rbukrs.
*    IF sy-subrc EQ 0.
*      <fs_frdu>-rhcur = <fs_curr>-waers.
*    ENDIF.
*  ENDLOOP.
*
*  SORT gt_actfredut.
*
*****************************************************
** Fill table:
**     kzs2
*****************************************************
**For calculating Estimated freight and duties element,
**for each O/H Rate (Z001 = Freight, Z002 = Duties)
**Freight Standard percentage valid for the month (POPER) and year (RYEAR) selected
*****************************************************
*
*  SELECT a038~kschl, a038~bukrs,a038~datab, a038~datbi, konp~kbetr
*    FROM a038
*    INNER JOIN konp ON konp~knumh = a038~knumh
*                   AND konp~kappl = a038~kappl
*                   AND konp~kschl = a038~kschl
*    WHERE a038~kappl = 'KA'
*    AND ( a038~kschl = 'Z001' OR a038~kschl = 'Z002' )
*    AND a038~datab <= @lv_date_start
*    AND a038~datbi >= @gv_date_end
*    INTO TABLE @DATA(lt_kzs2).
*
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>) WHERE typeval = co_cumulative.
*    CLEAR gs_actcost_prc.
*    gs_actcost_prc-poper  = <fs_actfredut>-poper.
*    gs_actcost_prc-ryear  = <fs_actfredut>-ryear.
*    gs_actcost_prc-rbukrs = <fs_actfredut>-rbukrs.
*    gs_actcost_prc-rhcur  = <fs_actfredut>-rhcur.
*    gs_actcost_prc-pmprc  = 100.
*    "STANDARD
*    gs_actcost_prc-valtype = co_s.
*    gs_actcost_prc-valtype_d = co_s_long.
*    READ TABLE lt_kzs2 ASSIGNING FIELD-SYMBOL(<fs_kzs2>) WITH KEY kschl = 'Z001'
*                                                                  bukrs = gs_actcost_prc-rbukrs.
*    IF sy-subrc EQ 0.
*      gs_actcost_prc-frprc = <fs_kzs2>-kbetr / 10.
*      DATA(lv_frprc_standard) = gs_actcost_prc-frprc.
*    ENDIF.
*    READ TABLE lt_kzs2 ASSIGNING <fs_kzs2> WITH KEY kschl = 'Z002'
*                                                    bukrs = gs_actcost_prc-rbukrs.
*    IF sy-subrc EQ 0.
*      gs_actcost_prc-duprc = <fs_kzs2>-kbetr / 10.
*      DATA(lv_duprc_standard) = gs_actcost_prc-duprc.
*    ENDIF.
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc-valtype,
*           gs_actcost_prc-frprc,
*           gs_actcost_prc-duprc.
*    "MONTHLY
*    gs_actcost_prc-valtype = co_m.
*    gs_actcost_prc-valtype_d = co_m_long.
*    CLEAR: lv_hsl_month_fe,
*           lv_hsl_month_du,
*           lv_hsl_month_pm.
**    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_fe>) WITH KEY poper   = <fs_actfredut>-poper
**                                                                         ryear   = <fs_actfredut>-ryear
**                                                                         rbukrs  = <fs_actfredut>-rbukrs
**                                                                         typeexp = co_fe
**                                                                         typeval = co_currmonth.
**    IF sy-subrc EQ 0.
**      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
**                                                                           ryear   = <fs_actfredut>-ryear
**                                                                           rbukrs  = <fs_actfredut>-rbukrs
**                                                                           typeexp = co_pm
**                                                                           typeval = co_currmonth.
**      IF sy-subrc EQ 0.
**        gs_actcost_prc-frprc = ( <fs_act_fe>-hsl / <fs_act_pm>-hsl ) * 100.
**      ENDIF.
**    ENDIF.
**
**    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_du>) WITH KEY poper   = <fs_actfredut>-poper
**                                                                         ryear   = <fs_actfredut>-ryear
**                                                                         rbukrs  = <fs_actfredut>-rbukrs
**                                                                         typeexp = co_du
**                                                                         typeval = co_currmonth.
**    IF sy-subrc EQ 0.
**      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
**                                                             ryear   = <fs_actfredut>-ryear
**                                                             rbukrs  = <fs_actfredut>-rbukrs
**                                                             typeexp = co_pm
**                                                             typeval = co_currmonth.
**      IF sy-subrc EQ 0.
**        gs_actcost_prc-duprc = ( <fs_act_du>-hsl / <fs_act_pm>-hsl ) * 100.
**      ENDIF.
**    ENDIF.
*
*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_fe>) WHERE poper   = <fs_actfredut>-poper
*                                                               AND ryear   = <fs_actfredut>-ryear
*                                                               AND rbukrs  = <fs_actfredut>-rbukrs
*                                                               AND typeexp = co_fe
*                                                               AND typeval = co_currmonth.
*      lv_hsl_month_fe += <fs_act_fe>-hsl.
*    ENDLOOP.
*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_du>) WHERE poper   = <fs_actfredut>-poper
*                                                               AND ryear   = <fs_actfredut>-ryear
*                                                               AND rbukrs  = <fs_actfredut>-rbukrs
*                                                               AND typeexp = co_du
*                                                               AND typeval = co_currmonth.
*      lv_hsl_month_du += <fs_act_du>-hsl.
*    ENDLOOP.
*    LOOP AT gt_actfredut ASSIGNING <fs_act_pm> WHERE poper   = <fs_actfredut>-poper
*                                                 AND ryear   = <fs_actfredut>-ryear
*                                                 AND rbukrs  = <fs_actfredut>-rbukrs
*                                                 AND typeexp = co_pm
*                                                 AND typeval = co_currmonth.
*      lv_hsl_month_pm += <fs_act_pm>-hsl.
*    ENDLOOP.
*    IF lv_hsl_month_pm IS NOT INITIAL.
*      gs_actcost_prc-frprc = ( lv_hsl_month_fe / lv_hsl_month_pm ) * 100.
*      gs_actcost_prc-duprc = ( lv_hsl_month_du / lv_hsl_month_pm ) * 100.
*    ELSE.
*      gs_actcost_prc-frprc = lv_hsl_month_fe.
*      gs_actcost_prc-duprc = lv_hsl_month_du.
*    ENDIF.
*
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc-valtype,
*           gs_actcost_prc-frprc,
*           gs_actcost_prc-duprc.
*
*
*
*    "CUMULATIVE
*    gs_actcost_prc-valtype = co_c.
*    gs_actcost_prc-valtype_d = co_c_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act_fe> WITH KEY poper   = <fs_actfredut>-poper
*                                                           ryear   = <fs_actfredut>-ryear
*                                                           rbukrs  = <fs_actfredut>-rbukrs
*                                                           typeexp = co_fe
*                                                           typeval = co_cumulative.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
*                                                             ryear   = <fs_actfredut>-ryear
*                                                             rbukrs  = <fs_actfredut>-rbukrs
*                                                             typeexp = co_pm
*                                                             typeval = co_cumulative.
*      IF sy-subrc EQ 0.
*        IF <fs_act_pm>-hsl IS NOT INITIAL.
*          gs_actcost_prc-frprc = ( <fs_act_fe>-hsl / <fs_act_pm>-hsl ) * 100.
*        ELSE.
*          gs_actcost_prc-frprc = <fs_act_fe>-hsl.
*        ENDIF.
*        DATA(lv_frprc_cumulative) = gs_actcost_prc-frprc.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_act_du> WITH KEY poper   = <fs_actfredut>-poper
*                                                           ryear   = <fs_actfredut>-ryear
*                                                           rbukrs  = <fs_actfredut>-rbukrs
*                                                           typeexp = co_du
*                                                           typeval = co_cumulative.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
*                                                             ryear   = <fs_actfredut>-ryear
*                                                             rbukrs  = <fs_actfredut>-rbukrs
*                                                             typeexp = co_pm
*                                                             typeval = co_cumulative.
*      IF sy-subrc EQ 0.
*        IF <fs_act_pm>-hsl IS NOT INITIAL.
*          gs_actcost_prc-duprc = ( <fs_act_du>-hsl / <fs_act_pm>-hsl ) * 100.
*        ELSE.
*          gs_actcost_prc-duprc = <fs_act_du>-hsl.
*        ENDIF.
*        DATA(lv_duprc_cumulative) = gs_actcost_prc-duprc.
*      ENDIF.
*    ENDIF.
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc-valtype,
*           gs_actcost_prc-frprc,
*           gs_actcost_prc-duprc.
*    "DELTA
*    gs_actcost_prc-valtype = co_d.
*    gs_actcost_prc-valtype_d = co_d_long.
*    gs_actcost_prc-frprc = lv_frprc_cumulative - lv_frprc_standard.
*    gs_actcost_prc-duprc = lv_duprc_cumulative - lv_duprc_standard.
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc,
*           lv_frprc_cumulative,
*           lv_frprc_standard,
*           lv_duprc_cumulative,
*           lv_duprc_standard.
*  ENDLOOP.
*  SORT gt_actcost_prc.
*  DELETE ADJACENT DUPLICATES FROM gt_actcost_prc.
*
*ENDFORM.
FORM get_actfedut_perfedut.

*Begin of A.Scotti 30.09.2026 ****
  DATA: lv_date_ytd_start TYPE sy-datum.
  CONCATENATE pa_ryear '0101' INTO lv_date_ytd_start.
*End of A.Scotti 30.09.2026 ****

  DATA: ls_actfredut    TYPE ty_actfredut,
        lv_hsl_month_fe TYPE acdoca-hsl,
        lv_hsl_month_du TYPE acdoca-hsl,
        lv_hsl_month_pm TYPE acdoca-hsl.


****************************************************
* Fill tables:
*     gt_actfredut
*     gt_actcost_prc
****************************************************

  SELECT DISTINCT bukrs, waers
    FROM t001
      INTO TABLE @DATA(lt_curr)
        WHERE bukrs IN @so_bukrs[].

  CONCATENATE pa_ryear pa_poper+1(2) '01' INTO DATA(lv_date_start).
  DATA: lv_date TYPE sy-datum.
  lv_date = lv_date_start.
  CALL FUNCTION 'LAST_DAY_OF_MONTHS'
    EXPORTING
      day_in            = lv_date
    IMPORTING
      last_day_of_month = gv_date_end
    EXCEPTIONS
      day_in_no_date    = 1
      OTHERS            = 2.

*Begin of A.Scotti 30.09.2026 ****
*  SELECT  rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
*    FROM acdoca
*      WHERE ( ( poper = @pa_poper AND ryear = @pa_ryear ) OR ( poper = @gv_poper_pm AND ryear = @gv_ryear_pm ) )
*        AND rbukrs IN @so_bukrs
*        AND werks IN @so_werks
*        AND ( racct IN @gr_hkont_fre[] OR racct IN @gr_hkont_dut[] OR racct IN @gr_hkont_pur[] )
*        AND rldnr = '0L'
*          INTO TABLE @DATA(lt_acdoca).

  SELECT rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
    FROM acdoca
    WHERE budat BETWEEN @lv_date_ytd_start AND @gv_date_end
      AND ryear = @pa_ryear "Anno invece che mese
      AND rbukrs IN @so_bukrs
      AND werks IN @so_werks
      AND ( racct IN @gr_hkont_fre[]
         OR racct IN @gr_hkont_dut[]
         OR racct IN @gr_hkont_pur[] )
      AND rldnr = '0L'
    INTO TABLE @DATA(lt_acdoca).
*End of A.Scotti 30.09.2026 ****

  LOOP AT lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).

    FREE ls_actfredut.
    MOVE-CORRESPONDING <fs_acdoca> TO ls_actfredut.

*Begin of A.Scotti 30.09.2026 ****
**   Fill GT_ACTFREDUT-TYPEVAL
*    IF <fs_acdoca>-poper = pa_poper.
*      ls_actfredut-typeval   = co_currmonth.
*      ls_actfredut-typeval_d = co_currmonth_long.
*    ELSE.
*      CONTINUE.
*      ls_actfredut-typeval   = co_prevmonth.
*      ls_actfredut-typeval_d = co_prevmonth_long.
*      ls_actfredut-poper     = pa_poper.
*      ls_actfredut-ryear     = pa_ryear.
*    ENDIF.

* Fill GT_ACTFREDUT-TYPEVAL - YTD
    ls_actfredut-typeval = co_currmonth.
    ls_actfredut-typeval_d = co_currmonth_long.
    ls_actfredut-poper = pa_poper.
    ls_actfredut-ryear = pa_ryear.
*End of A.Scotti 30.09.2026 ****

*   Fill GT_ACTFREDUT-TYPEEXP
    IF gr_hkont_fre[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_fre[].
      ls_actfredut-typeexp   = co_fe.
      ls_actfredut-typeexp_d = co_fe_long.
    ENDIF.
    IF gr_hkont_dut[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_dut[].
      ls_actfredut-typeexp   = co_du.
      ls_actfredut-typeexp_d = co_du_long.
    ENDIF.
    IF gr_hkont_pur[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_pur[].
      ls_actfredut-typeexp   = co_pm.
      ls_actfredut-typeexp_d = co_pm_long.
    ENDIF.

*   Collect for PM and CM
    COLLECT ls_actfredut INTO gt_actfredut.
    CLEAR ls_actfredut.
  ENDLOOP.

* Begin of Mod. A.Scotti 01.10.2026
*  LOOP AT so_bukrs[] ASSIGNING FIELD-SYMBOL(<fs_bukrs>).
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_afd>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                      typeexp = co_pm
*                                                                      typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_fredut>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                           typeexp = co_pm
*                                                                           typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_pm.
*        ls_actfredut-typeexp_d = co_pm_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_fe
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_fe
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_fe.
*        ls_actfredut-typeexp_d = co_fe_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_du
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_du
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_du.
*        ls_actfredut-typeexp_d = co_du_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*  ENDLOOP.
* End of Mod. A.Scotti



  DATA: lv_date_init TYPE sy-datum.
  lv_date_init = gv_date_end.
  lv_date_init+6(2) = '01'.
  CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
    EXPORTING
      date      = lv_date_init
      days      = '00'
      months    = '01'
      signum    = '+'
      years     = '00'
    IMPORTING
      calc_date = gv_date_next.


*Begin of A.Scotti 30.09.2026 ****

*  LOOP AT so_bukrs[] INTO DATA(ls_rows).
*    CLEAR gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_pm.
*    gs_actfredut-typeexp_d = co_pm_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act>) WITH KEY rbukrs  = ls_rows-low
*                                                                      typeexp = co_pm.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_fe.
*    gs_actfredut-typeexp_d = co_fe_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_fe.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_du.
*    gs_actfredut-typeexp_d = co_du_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_du.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*  ENDLOOP.


* Create Opening Inventory rows for all selected company codes
  LOOP AT lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr_open>).

    CLEAR gs_actfredut.
*  gs_actfredut-poper = gv_date_next+4(2). "Mod A.Scotti
*  gs_actfredut-ryear = gv_date_next(4).   "Mod A.Scotti
    gs_actfredut-poper = pa_poper.
    gs_actfredut-ryear = pa_ryear.
    gs_actfredut-rbukrs = <fs_curr_open>-bukrs.
    gs_actfredut-rhcur = <fs_curr_open>-waers.
    gs_actfredut-typeexp = co_pm.
    gs_actfredut-typeexp_d = co_pm_long.
    gs_actfredut-typeval = co_prevmonth.
    gs_actfredut-typeval_d = co_prevmonth_long.

* Begin of A.Scotti 05.10.2026

*  READ TABLE gt_actfredut
*    ASSIGNING FIELD-SYMBOL(<fs_act>)
*    WITH KEY rbukrs = <fs_curr_open>-bukrs
*             typeexp = co_pm.
*
*  IF sy-subrc = 0.
*    gs_actfredut-racct = <fs_act>-racct.
*  ENDIF.
*

* Previous FY Purchase account from Z_INVENTORIES

    READ TABLE gr_hkont_inv
      ASSIGNING FIELD-SYMBOL(<fs_inv_purchase_acc>)
      WITH KEY sign = 'I'
               option = 'EQ'.

    IF sy-subrc = 0.
      gs_actfredut-racct = <fs_inv_purchase_acc>-low.
    ENDIF.

* End of A.Scotti 05.10.2026

    gs_actfredut-hsl = 0.
    APPEND gs_actfredut TO gt_actfredut.


    CLEAR gs_actfredut.
*  gs_actfredut-poper = gv_date_next+4(2). "Mod A.Scotti
*  gs_actfredut-ryear = gv_date_next(4).   "Mod A.Scotti
    gs_actfredut-poper = pa_poper.
    gs_actfredut-ryear = pa_ryear.
    gs_actfredut-rbukrs = <fs_curr_open>-bukrs.
    gs_actfredut-rhcur = <fs_curr_open>-waers.
    gs_actfredut-typeexp = co_fe.
    gs_actfredut-typeexp_d = co_fe_long.
    gs_actfredut-typeval = co_prevmonth.
    gs_actfredut-typeval_d = co_prevmonth_long.

* Begin of A.Scotti 05.10.2026
*  READ TABLE gt_actfredut
*    ASSIGNING <fs_act>
*    WITH KEY rbukrs = <fs_curr_open>-bukrs
*             typeexp = co_fe.
*
*  IF sy-subrc = 0.
*    gs_actfredut-racct = <fs_act>-racct.
*  ENDIF.

* Previous FY Freight account from Z_INVENTORIES_OVH

    READ TABLE gr_hkont_inv_ovh
      ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_acc_fe>)
      WITH KEY sign = 'I'
               option = 'EQ'.

    IF sy-subrc = 0.
      gs_actfredut-racct = <fs_inv_ovh_acc_fe>-low.
    ENDIF.

* End of A.Scotti 05.10.2026

    gs_actfredut-hsl = 0.
    APPEND gs_actfredut TO gt_actfredut.


    CLEAR gs_actfredut.
*  gs_actfredut-poper = gv_date_next+4(2). "Mod A.Scotti 01.10.2026
*  gs_actfredut-ryear = gv_date_next(4).   "Mod A.Scotti 01.10.2026
    gs_actfredut-poper = pa_poper.
    gs_actfredut-ryear = pa_ryear.
    gs_actfredut-rbukrs = <fs_curr_open>-bukrs.
    gs_actfredut-rhcur = <fs_curr_open>-waers.
    gs_actfredut-typeexp = co_du.
    gs_actfredut-typeexp_d = co_du_long.
    gs_actfredut-typeval = co_prevmonth.
    gs_actfredut-typeval_d = co_prevmonth_long.


* Begin of A.Scotti 05.10.2026
*  READ TABLE gt_actfredut
*    ASSIGNING <fs_act>
*    WITH KEY rbukrs = <fs_curr_open>-bukrs
*             typeexp = co_du.
*
*  IF sy-subrc = 0.
*    gs_actfredut-racct = <fs_act>-racct.
*  ENDIF.

* Previous FY Duties account from Z_INVENTORIES_OVH

    READ TABLE gr_hkont_inv_ovh
      ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_acc_du>)
      WITH KEY sign = 'I'
               option = 'EQ'.

    IF sy-subrc = 0.
      gs_actfredut-racct = <fs_inv_ovh_acc_du>-low.
    ENDIF.

* End of A.Scotti 05.10.2026

    gs_actfredut-hsl = 0.
    APPEND gs_actfredut TO gt_actfredut.

  ENDLOOP.

  DATA: lv_prev_fyear    TYPE acdoca-ryear,
        lv_prev_dec      TYPE acdoca-poper VALUE '012',
        lv_prev_year_end TYPE sy-datum.

  lv_prev_fyear = pa_ryear - 1.

* Begin of A.Scotti 05.10.2026
  CONCATENATE lv_prev_fyear '1231'
    INTO lv_prev_year_end.
* End of A.Scotti 05.10.2026

*  SELECT DISTINCT *
*    FROM ztco_matactval
*      INTO TABLE @DATA(lt_mat)
*        WHERE rbukrs IN @so_bukrs[]
*          AND poper = @gv_poper_pm
*          AND werks IN @so_werks
*          AND ryear = @gv_ryear_pm
*          AND bklas IN @gr_bklas.


  SELECT DISTINCT *
    FROM ztco_matactval
      INTO TABLE @DATA(lt_mat)
        WHERE rbukrs IN @so_bukrs[]
          AND poper = @lv_prev_dec
          AND werks IN @so_werks
          AND ryear = @lv_prev_fyear
          AND bklas IN @gr_bklas.


*Societa senza storico al 31/12 dell'anno precedente -> gestione cutover
  DATA lt_bukrs_cutover TYPE SORTED TABLE OF bukrs
                        WITH UNIQUE KEY table_line.

  LOOP AT lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr_cutover>).

    READ TABLE lt_mat
      WITH KEY rbukrs = <fs_curr_cutover>-bukrs
      TRANSPORTING NO FIELDS.

    IF sy-subrc <> 0.
      INSERT <fs_curr_cutover>-bukrs
        INTO TABLE lt_bukrs_cutover.
    ENDIF.

  ENDLOOP.

* Recupero Opening Inventory per societa in cutover
  TYPES: BEGIN OF ty_inv_balance,
           rbukrs TYPE bukrs,
           racct  TYPE saknr,
           rhcur  TYPE waers,
           hsl    TYPE acdoca-hsl,
         END OF ty_inv_balance.
*
*  DATA: lt_inv_balance TYPE TABLE OF ty_inv_balance,
*        ls_balance     TYPE fagl_emu_s_bseg_amounts2,
*        lv_inv_account TYPE racct.

  DATA: lt_inv_balance_pur TYPE TABLE OF ty_inv_balance,
        lt_inv_balance_ovh TYPE TABLE OF ty_inv_balance,
        ls_balance         TYPE fagl_emu_s_bseg_amounts2,
        lv_inv_account     TYPE racct.

  LOOP AT lt_bukrs_cutover INTO DATA(lv_bukrs_cutover).

    READ TABLE lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr_inv>)
      WITH KEY bukrs = lv_bukrs_cutover.

    IF sy-subrc <> 0.
      CONTINUE.
    ENDIF.

    LOOP AT gr_hkont_inv ASSIGNING FIELD-SYMBOL(<fs_inv_range>)
      WHERE sign = 'I'
        AND option = 'EQ'.

      CLEAR: ls_balance,
             lv_inv_account.

      lv_inv_account = <fs_inv_range>-low.

      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          input  = lv_inv_account
        IMPORTING
          output = lv_inv_account.



**** Begin of A,Scotti 06.10.2026 *****
*      CALL FUNCTION 'FAGL_GET_ACCOUNT_BALANCE'
*        EXPORTING
*          id_ryear         = lv_prev_fyear
*          id_rbukrs        = lv_bukrs_cutover
*          id_racct         = lv_inv_account
*          id_rldnr         = '0L'
*          id_poper         = lv_prev_dec
*          id_include_cf    = 'X'
*        IMPORTING
*          es_balance       = ls_balance
*        EXCEPTIONS
*          no_balance_found = 1
*          OTHERS           = 2.
*
*      CASE sy-subrc.
*
*        WHEN 0.
*          APPEND VALUE #(
*            rbukrs = lv_bukrs_cutover
*            racct = lv_inv_account
*            rhcur = <fs_curr_inv>-waers
*            hsl = ls_balance-hsl
*          ) TO lt_inv_balance_pur.
*
*        WHEN 1.
*          APPEND VALUE #(
*            rbukrs = lv_bukrs_cutover
*            racct = lv_inv_account
*            rhcur = <fs_curr_inv>-waers
*            hsl = 0
*          ) TO lt_inv_balance_pur.
*
*        WHEN OTHERS.
*          MESSAGE |Error retrieving balance for account { lv_inv_account } and company code { lv_bukrs_cutover }|
*            TYPE 'E'.
*
*      ENDCASE.


* Cutover Purchase: all postings up to 31.12.N-1.
* Period 000 is excluded to avoid counting balance carryforward records.

* Begin of A.Scotti 06.10.2026
* Opening balance at 31.12.N-1 from balance carryforward of year N

*SELECT SUM( hsl )
*  FROM acdoca
*  WHERE rldnr = '0L'
*    AND rbukrs = @lv_bukrs_cutover
*    AND racct = @lv_inv_account
*    AND budat <= @lv_prev_year_end
*    AND poper <> '000'
*  INTO @DATA(lv_inv_hsl_pur).

* Begin of A.Scotti 06.10.2026
* Purchase opening balance:
* sum yearly movements up to N-1, excluding carry forward

      DATA: lv_year_loop      TYPE gjahr,
            lv_first_year     TYPE gjahr,
            lv_inv_hsl_pur    TYPE acdoca-hsl,
            lv_yearly_balance TYPE fagl_emu_s_bseg_amounts2.

      CLEAR: lv_inv_hsl_pur,
             lv_first_year.

      SELECT MIN( ryear )
        FROM acdoca
        WHERE rldnr = '0L'
          AND rbukrs = @lv_bukrs_cutover
          AND racct = @lv_inv_account
          AND poper <> '000'
          AND ryear <= @lv_prev_fyear
        INTO @lv_first_year.

      IF lv_first_year IS NOT INITIAL.

        lv_year_loop = lv_first_year.

        WHILE lv_year_loop <= lv_prev_fyear.

          CLEAR lv_yearly_balance.

          CALL FUNCTION 'FAGL_GET_ACCOUNT_BALANCE'
            EXPORTING
              id_ryear         = lv_year_loop
              id_rbukrs        = lv_bukrs_cutover
              id_racct         = lv_inv_account
              id_rldnr         = '0L'
              id_poper         = '016'
              id_include_cf    = space
            IMPORTING
              es_balance       = lv_yearly_balance
            EXCEPTIONS
              no_balance_found = 1
              OTHERS           = 2.

          IF sy-subrc = 0.
            lv_inv_hsl_pur =
              lv_inv_hsl_pur + lv_yearly_balance-hsl.
          ENDIF.

          lv_year_loop = lv_year_loop + 1.

        ENDWHILE.

      ENDIF.

      APPEND VALUE #(
        rbukrs = lv_bukrs_cutover
        racct = lv_inv_account
        rhcur = <fs_curr_inv>-waers
        hsl = lv_inv_hsl_pur
      ) TO lt_inv_balance_pur.

* End of A.Scotti 06.10.2026

*APPEND VALUE #(
*  rbukrs = lv_bukrs_cutover
*  racct = lv_inv_account
*  rhcur = <fs_curr_inv>-waers
*  hsl = lv_inv_hsl_pur
*) TO lt_inv_balance_pur.

* End of A.Scotti 06.10.2026



    ENDLOOP.


* Begin of A.Scotti 05.10.2026
* Retrieve Inventory Overhead balances from dedicated set
    DATA: lv_year_loop_ovh      TYPE gjahr,
          lv_first_year_ovh     TYPE gjahr,
          lv_inv_hsl_ovh        TYPE acdoca-hsl,
          ls_yearly_balance_ovh TYPE fagl_emu_s_bseg_amounts2.

    LOOP AT gr_hkont_inv_ovh ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_range>)
      WHERE sign = 'I'
        AND option = 'EQ'.

      CLEAR: lv_inv_account,
             lv_inv_hsl_ovh,
             lv_first_year_ovh,
             lv_year_loop_ovh,
             ls_yearly_balance_ovh.

      lv_inv_account = <fs_inv_ovh_range>-low.

      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          input  = lv_inv_account
        IMPORTING
          output = lv_inv_account.

      SELECT MIN( ryear )
        FROM acdoca
        WHERE rldnr = '0L'
          AND rbukrs = @lv_bukrs_cutover
          AND racct = @lv_inv_account
          AND poper <> '000'
          AND ryear <= @lv_prev_fyear
        INTO @lv_first_year_ovh.

      IF lv_first_year_ovh IS NOT INITIAL.

        lv_year_loop_ovh = lv_first_year_ovh.

        WHILE lv_year_loop_ovh <= lv_prev_fyear.

          CLEAR ls_yearly_balance_ovh.

          CALL FUNCTION 'FAGL_GET_ACCOUNT_BALANCE'
            EXPORTING
              id_ryear         = lv_year_loop_ovh
              id_rbukrs        = lv_bukrs_cutover
              id_racct         = lv_inv_account
              id_rldnr         = '0L'
              id_poper         = '016'
              id_include_cf    = space
            IMPORTING
              es_balance       = ls_yearly_balance_ovh
            EXCEPTIONS
              no_balance_found = 1
              OTHERS           = 2.

          IF sy-subrc = 0.
            lv_inv_hsl_ovh =
              lv_inv_hsl_ovh + ls_yearly_balance_ovh-hsl.
          ENDIF.

          lv_year_loop_ovh = lv_year_loop_ovh + 1.

        ENDWHILE.

      ENDIF.

      APPEND VALUE #(
        rbukrs = lv_bukrs_cutover
        racct = lv_inv_account
        rhcur = <fs_curr_inv>-waers
        hsl = lv_inv_hsl_ovh
      ) TO lt_inv_balance_ovh.

    ENDLOOP.

* End of A.Scotti 05.10.2026

  ENDLOOP.
*End of A.Scotti 30.09.2026 ****
* --- FIX: somma per società anziché totale unico ---
  TYPES: BEGIN OF ty_mat_sum,
           rbukrs   TYPE bukrs,
           stkvalmp TYPE acdoca-hsl,
           stkvalfr TYPE acdoca-hsl,
           stkvaldu TYPE acdoca-hsl,
         END OF ty_mat_sum.

  DATA lt_mat_sum TYPE SORTED TABLE OF ty_mat_sum WITH UNIQUE KEY rbukrs.

  LOOP AT lt_mat ASSIGNING FIELD-SYMBOL(<fs_mat>).
    ASSIGN lt_mat_sum[ rbukrs = <fs_mat>-rbukrs ] TO FIELD-SYMBOL(<fs_sum>).
    IF sy-subrc <> 0.
      INSERT VALUE #( rbukrs = <fs_mat>-rbukrs ) INTO TABLE lt_mat_sum ASSIGNING <fs_sum>.
    ENDIF.
    <fs_sum>-stkvalmp += <fs_mat>-stkvalmp.
    <fs_sum>-stkvalfr += <fs_mat>-stkvalfr.
    <fs_sum>-stkvaldu += <fs_mat>-stkvaldu.
  ENDLOOP.


* --- FINE FIX ---


*** Begin of A.Scotti 30.09.2026
* --- CASE 2: Cutover - Opening Inventory from accounting ---

  DATA:
    lv_std_fr_cut  TYPE acdoca-hsl,
    lv_std_du_cut  TYPE acdoca-hsl,
    lv_std_tot_cut TYPE acdoca-hsl,
    lv_inv_mat_cut TYPE acdoca-hsl,
    lv_inv_ovh_cut TYPE acdoca-hsl.

* Standard Freight / Duties percentages used for Overhead split
  SELECT a038~kschl,
         a038~bukrs,
         a038~datab,
         a038~datbi,
         konp~kbetr
    FROM a038
    INNER JOIN konp
      ON konp~knumh = a038~knumh
     AND konp~kappl = a038~kappl
     AND konp~kschl = a038~kschl
    WHERE a038~kappl = 'KA'
      AND ( a038~kschl = 'Z001'
         OR a038~kschl = 'Z002' )
      AND a038~datab <= @lv_date_start
      AND a038~datbi >= @gv_date_end
    INTO TABLE @DATA(lt_kzs2_cutover).

  LOOP AT lt_bukrs_cutover INTO lv_bukrs_cutover.

    CLEAR:
      lv_std_fr_cut,
      lv_std_du_cut,
      lv_std_tot_cut,
      lv_inv_mat_cut,
      lv_inv_ovh_cut.

* Begin of A.Scotti 05.10.2026
* Inventory Purchase from dedicated Z_INVENTORIES set

    LOOP AT lt_inv_balance_pur
      ASSIGNING FIELD-SYMBOL(<fs_inv_mat_cut>)
      WHERE rbukrs = lv_bukrs_cutover.

      lv_inv_mat_cut = lv_inv_mat_cut + <fs_inv_mat_cut>-hsl.

    ENDLOOP.

    IF lv_inv_mat_cut IS INITIAL.
      MESSAGE |Inventory Purchase balance not found for company code { lv_bukrs_cutover }|
        TYPE 'E'.
    ENDIF.


* Inventory Overhead from dedicated Z_INVENTORIES_OVH set

    LOOP AT lt_inv_balance_ovh
      ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_cut>)
      WHERE rbukrs = lv_bukrs_cutover.

      lv_inv_ovh_cut = lv_inv_ovh_cut + <fs_inv_ovh_cut>-hsl.

    ENDLOOP.

    IF lv_inv_ovh_cut IS INITIAL.
      MESSAGE |Inventory Overhead balance not found for company code { lv_bukrs_cutover }|
        TYPE 'E'.
    ENDIF.

* End of A.Scotti 05.10.2026

* Standard Freight percentage - Z001
    READ TABLE lt_kzs2_cutover
      ASSIGNING FIELD-SYMBOL(<fs_std_fr_cut>)
      WITH KEY kschl = 'Z001'
               bukrs = lv_bukrs_cutover.

    IF sy-subrc = 0.
      lv_std_fr_cut = <fs_std_fr_cut>-kbetr / 10.
    ENDIF.

* Standard Duties percentage - Z002
    READ TABLE lt_kzs2_cutover
      ASSIGNING FIELD-SYMBOL(<fs_std_du_cut>)
      WITH KEY kschl = 'Z002'
               bukrs = lv_bukrs_cutover.

    IF sy-subrc = 0.
      lv_std_du_cut = <fs_std_du_cut>-kbetr / 10.
    ENDIF.

    lv_std_tot_cut = lv_std_fr_cut + lv_std_du_cut.

    IF lv_std_tot_cut IS INITIAL.
      MESSAGE |Standard Freight/Duties percentages not found for company code { lv_bukrs_cutover }|
        TYPE 'E'.
    ENDIF.

* Create / retrieve company entry in opening inventory totals
    ASSIGN lt_mat_sum[ rbukrs = lv_bukrs_cutover ] TO <fs_sum>.

    IF sy-subrc <> 0.
      INSERT VALUE #( rbukrs = lv_bukrs_cutover )
        INTO TABLE lt_mat_sum
        ASSIGNING <fs_sum>.
    ENDIF.

* Inventory Purchase
    <fs_sum>-stkvalmp = lv_inv_mat_cut.

* Split Inventory Overhead proportionally
    <fs_sum>-stkvalfr = lv_inv_ovh_cut * lv_std_fr_cut / lv_std_tot_cut.

    <fs_sum>-stkvaldu = lv_inv_ovh_cut * lv_std_du_cut / lv_std_tot_cut.

  ENDLOOP.
* --- END CASE 2: Cutover ---

*Begin of A.Scotti 31.09.2026 ****
*LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_pm>) WHERE poper  = gv_date_next+4(2)
*                                                            AND ryear   = gv_date_next(4)
*                                                            AND typeval = co_prevmonth.
  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_pm>) WHERE poper   = pa_poper
                                                             AND ryear   = pa_ryear
                                                             AND typeval = co_prevmonth.
    ASSIGN lt_mat_sum[ rbukrs = <fs_act_pm>-rbukrs ] TO <fs_sum>.
    IF sy-subrc = 0.
      IF <fs_act_pm>-typeexp = co_pm.
        <fs_act_pm>-hsl = <fs_sum>-stkvalmp.
      ELSEIF <fs_act_pm>-typeexp = co_fe.
        <fs_act_pm>-hsl = <fs_sum>-stkvalfr.
      ELSEIF <fs_act_pm>-typeexp = co_du.
        <fs_act_pm>-hsl = <fs_sum>-stkvaldu.
      ENDIF.
    ENDIF.
    <fs_act_pm>-poper = pa_poper.
    <fs_act_pm>-ryear = pa_ryear.
  ENDLOOP.

*** End of A.Scotti 30.09.2026


  "--- 2) Aggiungo una riga di subtotale per ogni (A,B)
  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut_collect>) WHERE typeval = co_prevmonth.
    MOVE-CORRESPONDING <fs_actfredut_collect> TO ls_actfredut.
    ls_actfredut-typeval   = co_cumulative.
    ls_actfredut-typeval_d = co_cumulative_long.
    CLEAR: ls_actfredut-racct, ls_actfredut-hsl.

    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty>) WHERE rbukrs  = ls_actfredut-rbukrs
                                                                    AND typeexp = ls_actfredut-typeexp
                                                                    AND typeval <> co_cumulative.
      IF ls_actfredut-rhcur IS INITIAL.
        ls_actfredut-rhcur = <fs_freightduty>-rhcur.
      ENDIF.
      ls_actfredut-hsl += <fs_freightduty>-hsl.
    ENDLOOP.

    APPEND ls_actfredut TO gt_actfredut.
    CLEAR ls_actfredut.

  ENDLOOP.

  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_frdu>) WHERE rhcur IS INITIAL.
    READ TABLE lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr>) WITH KEY bukrs = <fs_frdu>-rbukrs.
    IF sy-subrc EQ 0.
      <fs_frdu>-rhcur = <fs_curr>-waers.
    ENDIF.
  ENDLOOP.

  SORT gt_actfredut.

****************************************************
* Fill table:
*     kzs2
****************************************************

  SELECT a038~kschl, a038~bukrs, a038~datab, a038~datbi, konp~kbetr
    FROM a038
    INNER JOIN konp ON konp~knumh = a038~knumh
                   AND konp~kappl = a038~kappl
                   AND konp~kschl = a038~kschl
    WHERE a038~kappl = 'KA'
    AND ( a038~kschl = 'Z001' OR a038~kschl = 'Z002' )
    AND a038~datab <= @lv_date_start
    AND a038~datbi >= @gv_date_end
    INTO TABLE @DATA(lt_kzs2).

  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>) WHERE typeval = co_cumulative.
    CLEAR gs_actcost_prc.
    gs_actcost_prc-poper  = <fs_actfredut>-poper.
    gs_actcost_prc-ryear  = <fs_actfredut>-ryear.
    gs_actcost_prc-rbukrs = <fs_actfredut>-rbukrs.
    gs_actcost_prc-rhcur  = <fs_actfredut>-rhcur.
    gs_actcost_prc-pmprc  = 100.
    "STANDARD
    gs_actcost_prc-valtype = co_s.
    gs_actcost_prc-valtype_d = co_s_long.
    READ TABLE lt_kzs2 ASSIGNING FIELD-SYMBOL(<fs_kzs2>) WITH KEY kschl = 'Z001'
                                                                  bukrs = gs_actcost_prc-rbukrs.
    IF sy-subrc EQ 0.
      gs_actcost_prc-frprc = <fs_kzs2>-kbetr / 10.
      DATA(lv_frprc_standard) = gs_actcost_prc-frprc.
    ENDIF.
    READ TABLE lt_kzs2 ASSIGNING <fs_kzs2> WITH KEY kschl = 'Z002'
                                                    bukrs = gs_actcost_prc-rbukrs.
    IF sy-subrc EQ 0.
      gs_actcost_prc-duprc = <fs_kzs2>-kbetr / 10.
      DATA(lv_duprc_standard) = gs_actcost_prc-duprc.
    ENDIF.
    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc-valtype,
           gs_actcost_prc-frprc,
           gs_actcost_prc-duprc.
    "MONTHLY
    gs_actcost_prc-valtype = co_m.
    gs_actcost_prc-valtype_d = co_m_long.
    CLEAR: lv_hsl_month_fe,
           lv_hsl_month_du,
           lv_hsl_month_pm.

    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_fe>) WHERE poper   = <fs_actfredut>-poper
                                                               AND ryear   = <fs_actfredut>-ryear
                                                               AND rbukrs  = <fs_actfredut>-rbukrs
                                                               AND typeexp = co_fe
                                                               AND typeval = co_currmonth.
      lv_hsl_month_fe += <fs_act_fe>-hsl.
    ENDLOOP.
    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_du>) WHERE poper   = <fs_actfredut>-poper
                                                               AND ryear   = <fs_actfredut>-ryear
                                                               AND rbukrs  = <fs_actfredut>-rbukrs
                                                               AND typeexp = co_du
                                                               AND typeval = co_currmonth.
      lv_hsl_month_du += <fs_act_du>-hsl.
    ENDLOOP.
    LOOP AT gt_actfredut ASSIGNING <fs_act_pm> WHERE poper   = <fs_actfredut>-poper
                                                 AND ryear   = <fs_actfredut>-ryear
                                                 AND rbukrs  = <fs_actfredut>-rbukrs
                                                 AND typeexp = co_pm
                                                 AND typeval = co_currmonth.
      lv_hsl_month_pm += <fs_act_pm>-hsl.
    ENDLOOP.
    IF lv_hsl_month_pm IS NOT INITIAL.
      gs_actcost_prc-frprc = ( lv_hsl_month_fe / lv_hsl_month_pm ) * 100.
      gs_actcost_prc-duprc = ( lv_hsl_month_du / lv_hsl_month_pm ) * 100.
    ELSE.
      gs_actcost_prc-frprc = lv_hsl_month_fe.
      gs_actcost_prc-duprc = lv_hsl_month_du.
    ENDIF.

    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc-valtype,
           gs_actcost_prc-frprc,
           gs_actcost_prc-duprc.

    "CUMULATIVE
    gs_actcost_prc-valtype = co_c.
    gs_actcost_prc-valtype_d = co_c_long.
    READ TABLE gt_actfredut ASSIGNING <fs_act_fe> WITH KEY poper   = <fs_actfredut>-poper
                                                           ryear   = <fs_actfredut>-ryear
                                                           rbukrs  = <fs_actfredut>-rbukrs
                                                           typeexp = co_fe
                                                           typeval = co_cumulative.
    IF sy-subrc EQ 0.
      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
                                                             ryear   = <fs_actfredut>-ryear
                                                             rbukrs  = <fs_actfredut>-rbukrs
                                                             typeexp = co_pm
                                                             typeval = co_cumulative.
      IF sy-subrc EQ 0.
        IF <fs_act_pm>-hsl IS NOT INITIAL.
          gs_actcost_prc-frprc = ( <fs_act_fe>-hsl / <fs_act_pm>-hsl ) * 100.
        ELSE.
          gs_actcost_prc-frprc = <fs_act_fe>-hsl.
        ENDIF.
        DATA(lv_frprc_cumulative) = gs_actcost_prc-frprc.
      ENDIF.
    ENDIF.
    READ TABLE gt_actfredut ASSIGNING <fs_act_du> WITH KEY poper   = <fs_actfredut>-poper
                                                           ryear   = <fs_actfredut>-ryear
                                                           rbukrs  = <fs_actfredut>-rbukrs
                                                           typeexp = co_du
                                                           typeval = co_cumulative.
    IF sy-subrc EQ 0.
      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
                                                             ryear   = <fs_actfredut>-ryear
                                                             rbukrs  = <fs_actfredut>-rbukrs
                                                             typeexp = co_pm
                                                             typeval = co_cumulative.
      IF sy-subrc EQ 0.
        IF <fs_act_pm>-hsl IS NOT INITIAL.
          gs_actcost_prc-duprc = ( <fs_act_du>-hsl / <fs_act_pm>-hsl ) * 100.
        ELSE.
          gs_actcost_prc-duprc = <fs_act_du>-hsl.
        ENDIF.
        DATA(lv_duprc_cumulative) = gs_actcost_prc-duprc.
      ENDIF.
    ENDIF.
    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc-valtype,
           gs_actcost_prc-frprc,
           gs_actcost_prc-duprc.
    "DELTA
    gs_actcost_prc-valtype = co_d.
    gs_actcost_prc-valtype_d = co_d_long.
    gs_actcost_prc-frprc = lv_frprc_cumulative - lv_frprc_standard.
    gs_actcost_prc-duprc = lv_duprc_cumulative - lv_duprc_standard.
    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc,
           lv_frprc_cumulative,
           lv_frprc_standard,
           lv_duprc_cumulative,
           lv_duprc_standard.
  ENDLOOP.
  SORT gt_actcost_prc.
  DELETE ADJACENT DUPLICATES FROM gt_actcost_prc.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_percogs
*&---------------------------------------------------------------------*
FORM get_percogs.

  DATA: lv_totmpval TYPE acdoca-hsl,
        lv_dlfrtot  TYPE acdoca-hsl,
        lv_dldutot  TYPE acdoca-hsl.
  DATA: lt_prc TYPE TABLE OF ztco_act_perc,
        ls_prc TYPE ztco_act_perc.
  DATA: lt_act_exp TYPE TABLE OF ztco_act_exp,
        ls_act_exp TYPE ztco_act_exp.

****************************************************
* Fill tables:
*     z_plnactval
****************************************************

  SELECT DISTINCT *
    FROM zcds_actfredut_plnact_relev( p_poper = @pa_poper,
                                      p_ryear = @pa_ryear )
      WHERE rbukrs IN @so_bukrs
        AND matnr NOT LIKE 'SAV%'
        AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
        AND bklas IN @gr_bklas    "L.A. - Fix: Filter BKLAS with set
        INTO CORRESPONDING FIELDS OF TABLE @gt_plnactval.
  IF gt_plnactval[] IS NOT INITIAL.
    SELECT DISTINCT *
      FROM zcds_actfredut_plnact_keph_max( p_poper = @pa_poper,
                                           p_ryear = @pa_ryear,
                                           p_date  = @gv_date_end )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
          INTO TABLE @DATA(lt_keph).

    SELECT DISTINCT *
      FROM zcds_actfredut_plnact_mldoc( p_poper = @pa_poper,
                                        p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
          AND bklas IN @gr_bklas                               "L.A. - Fix: Filter BKLAS with set
          INTO TABLE @DATA(lt_mldoc).

    SELECT DISTINCT *
      FROM zcds_actfredut_plnact_mldoc_n( p_poper = @pa_poper,
                                          p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
          AND bklas IN @gr_bklas                               "L.A. - Fix: Filter BKLAS with set
          INTO TABLE @DATA(lt_mldoc_zero).
    IF lt_mldoc_zero IS NOT INITIAL.
      SELECT DISTINCT *
        FROM zcds_actfredut_mldoc_zero( p_poper = @pa_poper,
                                        p_ryear = @pa_ryear )
            INTO TABLE @DATA(lt_mldoc_zero_quant).
    ENDIF.

    SELECT DISTINCT bukrs, butxt, waers
      FROM t001
        INTO TABLE @DATA(lt_bukrs)
          WHERE bukrs IN @so_bukrs[].


    DATA(lt_mldoc_tot) = lt_mldoc.
    APPEND LINES OF lt_mldoc_zero TO lt_mldoc_tot.
    IF lt_mldoc_tot[] IS NOT INITIAL.
      SELECT DISTINCT werks, name1
        FROM t001w
          FOR ALL ENTRIES IN @lt_mldoc_tot
            WHERE werks EQ @lt_mldoc_tot-werks
              INTO TABLE @DATA(lt_werks).
      SELECT DISTINCT bklas, bkbez
        FROM t025t
          FOR ALL ENTRIES IN @lt_mldoc_tot
            WHERE bklas EQ @lt_mldoc_tot-bklas
              INTO TABLE @DATA(lt_bklas).
    ENDIF.
    SORT lt_mldoc_tot BY poper ryear rbukrs werks matnr kalnr ASCENDING posart DESCENDING.
    DELETE ADJACENT DUPLICATES FROM lt_mldoc_tot COMPARING poper ryear rbukrs werks matnr kalnr.

*    SORT gt_plnactval BY rbukrs ASCENDING.
*    LOOP AT gt_plnactval ASSIGNING FIELD-SYMBOL(<fs_plnactval>).
    LOOP AT lt_mldoc_tot ASSIGNING FIELD-SYMBOL(<fs_plnactval>).
      CLEAR gs_matactval.
      MOVE-CORRESPONDING <fs_plnactval> TO gs_matactval.
      IF gs_matactval-bklas IS INITIAL.
        gs_matactval-bklas = 'ZFNG'.
      ENDIF.
****************************************************
* Fill tables:
*     z_matactval
****************************************************
      READ TABLE lt_bklas ASSIGNING FIELD-SYMBOL(<fs_bklas>) WITH KEY bklas = <fs_plnactval>-bklas.
      IF sy-subrc EQ 0.
        gs_matactval-bkbez = <fs_bklas>-bkbez.
      ENDIF.
      READ TABLE lt_bukrs ASSIGNING FIELD-SYMBOL(<fs_bukrs>) WITH KEY bukrs = <fs_plnactval>-rbukrs.
      IF sy-subrc EQ 0.
        gs_matactval-butxt = <fs_bukrs>-butxt.
        gs_matactval-rhcur = <fs_bukrs>-waers.
      ENDIF.
      READ TABLE lt_werks ASSIGNING FIELD-SYMBOL(<fs_werks>) WITH KEY werks = <fs_plnactval>-werks.
      IF sy-subrc EQ 0.
        gs_matactval-name1 = <fs_werks>-name1.
      ENDIF.
      READ TABLE gt_actcost_prc ASSIGNING FIELD-SYMBOL(<fs_actcost_prc>) WITH KEY poper   = <fs_plnactval>-poper
                                                                                  ryear   = <fs_plnactval>-ryear
                                                                                  rbukrs  = <fs_plnactval>-rbukrs
                                                                                  valtype = co_s.
      IF sy-subrc EQ 0.
        gs_matactval-stdfrprc = <fs_actcost_prc>-frprc.
        gs_matactval-stdduprc = <fs_actcost_prc>-duprc.
        gs_matactval-rhcur    = <fs_actcost_prc>-rhcur.
      ENDIF.
      READ TABLE gt_actcost_prc ASSIGNING <fs_actcost_prc> WITH KEY poper   = <fs_plnactval>-poper
                                                                    ryear   = <fs_plnactval>-ryear
                                                                    rbukrs  = <fs_plnactval>-rbukrs
                                                                    valtype = co_c.
      IF sy-subrc EQ 0.
        gs_matactval-cmlfrprc = <fs_actcost_prc>-frprc.
        gs_matactval-cmlduprc = <fs_actcost_prc>-duprc.
      ENDIF.
      READ TABLE gt_actcost_prc ASSIGNING <fs_actcost_prc> WITH KEY poper   = <fs_plnactval>-poper
                                                                    ryear   = <fs_plnactval>-ryear
                                                                    rbukrs  = <fs_plnactval>-rbukrs
                                                                    valtype = co_d.
      IF sy-subrc EQ 0.
        gs_matactval-dltfrprc = <fs_actcost_prc>-frprc.
        gs_matactval-dltduprc = <fs_actcost_prc>-duprc.
      ENDIF.
      READ TABLE lt_keph ASSIGNING FIELD-SYMBOL(<fs_keph>) WITH KEY poper  = <fs_plnactval>-poper
                                                                    ryear  = <fs_plnactval>-ryear
                                                                    rbukrs = <fs_plnactval>-rbukrs
                                                                    werks  = <fs_plnactval>-werks
                                                                    matnr  = <fs_plnactval>-matnr
                                                                    kalnr  = <fs_plnactval>-kalnr.
      IF sy-subrc EQ 0.
        gs_matactval-kst001 = <fs_keph>-kst001.
        gs_matactval-kst004 = <fs_keph>-kst004.
        gs_matactval-kst006 = <fs_keph>-kst006.
      ENDIF.

      READ TABLE lt_mldoc ASSIGNING FIELD-SYMBOL(<fs_mldoc>) WITH KEY poper  = <fs_plnactval>-poper
                                                                      ryear  = <fs_plnactval>-ryear
                                                                      rbukrs = <fs_plnactval>-rbukrs
                                                                      werks  = <fs_plnactval>-werks
                                                                      matnr  = <fs_plnactval>-matnr
                                                                      kalnr  = <fs_plnactval>-kalnr.
      IF sy-subrc EQ 0.
        gs_matactval-docref  = <fs_mldoc>-docref.
        gs_matactval-curtp   = <fs_mldoc>-curtp.
        gs_matactval-posart  = <fs_mldoc>-posart.
        gs_matactval-jahrper = <fs_mldoc>-jahrper.
        gs_matactval-lbkum   = <fs_mldoc>-lbkum.
        gs_matactval-totmpval = <fs_mldoc>-tot.
        IF gs_matactval-lbkum IS NOT INITIAL.
          IF gs_matactval-kst001 - ( gs_matactval-totmpval / gs_matactval-lbkum ) NE 0.
            gs_matactval-cmlmpval = abs( gs_matactval-kst001 - ( gs_matactval-totmpval / gs_matactval-lbkum ) ).
          ELSE.
            gs_matactval-cmlmpval = gs_matactval-kst001.
          ENDIF.
        ELSE.
          gs_matactval-cmlmpval = gs_matactval-kst001.
        ENDIF.
        gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
        gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
        gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
        gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
        gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
        gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
        gs_matactval-dltttval = gs_matactval-dluttval * <fs_mldoc>-lbkum.
        gs_matactval-dlfrtot  = gs_matactval-dltfrval * <fs_mldoc>-lbkum.
        gs_matactval-dldutot  = gs_matactval-dltduval * <fs_mldoc>-lbkum.
        gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
        gs_matactval-cmtttval = gs_matactval-cmuttval * <fs_mldoc>-lbkum.
        DATA(lv_check) = abap_true.
      ELSE.
        gs_matactval-cmlmpval = gs_matactval-kst001.
        gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
        gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
        gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
        gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
        gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
        gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
        gs_matactval-dltttval = gs_matactval-dluttval * gs_matactval-lbkum.
        gs_matactval-dlfrtot  = gs_matactval-dltfrval * gs_matactval-lbkum.
        gs_matactval-dldutot  = gs_matactval-dltduval * gs_matactval-lbkum.
        gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
        gs_matactval-cmtttval = gs_matactval-cmuttval * gs_matactval-lbkum.
      ENDIF.

      IF lv_check IS INITIAL.
        READ TABLE lt_mldoc_zero ASSIGNING FIELD-SYMBOL(<fs_mldoc_zero>) WITH KEY poper  = <fs_plnactval>-poper
                                                                                  ryear  = <fs_plnactval>-ryear
                                                                                  rbukrs = <fs_plnactval>-rbukrs
                                                                                  werks  = <fs_plnactval>-werks
                                                                                  matnr  = <fs_plnactval>-matnr
                                                                                  kalnr  = <fs_plnactval>-kalnr.
        IF sy-subrc EQ 0.
          gs_matactval-docref  = <fs_mldoc_zero>-docref.
          gs_matactval-curtp   = <fs_mldoc_zero>-curtp.
          gs_matactval-posart  = <fs_mldoc_zero>-posart.
          gs_matactval-jahrper = <fs_mldoc_zero>-jahrper.
*          gs_matactval-process = <fs_mldoc_zero>-process.
          READ TABLE lt_mldoc_zero_quant ASSIGNING FIELD-SYMBOL(<fs_quant>) WITH KEY kalnr   = <fs_plnactval>-kalnr.
*                                                                                     process = <fs_mldoc_zero>-process.
          IF sy-subrc EQ 0.
            gs_matactval-totmpval =  <fs_mldoc_zero>-totll.
            IF  abs( <fs_quant>-quant ) IS NOT INITIAL.
              IF ( gs_matactval-totmpval / <fs_quant>-quant ) NE 0.
                gs_matactval-cmlmpval = abs( gs_matactval-totmpval / <fs_quant>-quant ).
              ELSE.
                gs_matactval-cmlmpval = gs_matactval-kst001.
              ENDIF.
            ELSE.
              gs_matactval-cmlmpval = gs_matactval-kst001.
            ENDIF.
            gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
            gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
            gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
            gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
            gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
            gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
            gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
            gs_matactval-cmtttval = gs_matactval-cmuttval * gs_matactval-lbkum.
          ENDIF.
        ELSE.
          gs_matactval-cmlmpval = gs_matactval-kst001.
          gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
          gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
          gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
          gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
          gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
          gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
          gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
          gs_matactval-cmtttval = gs_matactval-cmuttval * gs_matactval-lbkum.
        ENDIF.
      ENDIF.

      gs_matactval-stkvalmp = gs_matactval-cmlmpval * gs_matactval-lbkum.
      gs_matactval-stkvalfr = gs_matactval-cmlfrval * gs_matactval-lbkum.
      gs_matactval-stkvaldu = gs_matactval-cmlduval * gs_matactval-lbkum.

      gs_matactval-mandt = sy-mandt.
      APPEND gs_matactval TO gt_matactval.
      CLEAR: gs_matactval, lv_check.
    ENDLOOP.

    MODIFY ztco_matactval FROM TABLE gt_matactval.
    IF sy-subrc <> 0.
      ROLLBACK WORK.
      MESSAGE 'Material calculation save failed for the current plant'
        TYPE 'E'.
    ENDIF.

* Parallel workers own only material rows. Company percentages and expenses
* are saved once by the controller. Preserve the original commit before POST.
    IF pa_wkr = abap_true.
      COMMIT WORK AND WAIT.
      IF sy-subrc <> 0.
        MESSAGE 'Material calculation commit failed' TYPE 'E'.
      ENDIF.
    ENDIF.
    IF pa_wkr IS INITIAL.

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
      LOOP AT gt_actcost_prc ASSIGNING FIELD-SYMBOL(<fs_prc>).
        MOVE-CORRESPONDING <fs_prc> TO ls_prc.
        APPEND ls_prc TO lt_prc.
        CLEAR ls_prc.
      ENDLOOP.
      MODIFY ztco_act_perc FROM TABLE lt_prc.

* Begin of A.Scotti 05.10.2026
* Currency decimals adjustment for Actual Expenses

      SELECT currkey, currdec
        FROM tcurx
        INTO TABLE @DATA(lt_tcurx_act).

      LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut_curx>).

        DATA(lv_currdec_act) = 2.

        IF line_exists(
             lt_tcurx_act[
               currkey = <fs_actfredut_curx>-rhcur
             ]
           ).

          lv_currdec_act =
            lt_tcurx_act[
              currkey = <fs_actfredut_curx>-rhcur
            ]-currdec.

        ENDIF.

        IF lv_currdec_act <> 2.

          DATA(lv_factor_act) =
            SWITCH decfloat34(
              lv_currdec_act
              WHEN 0 THEN 100
              WHEN 1 THEN 10
              WHEN 3 THEN '0.1'
              WHEN 4 THEN '0.01'
              WHEN 5 THEN '0.001'
              ELSE 1
            ).

          <fs_actfredut_curx>-hsl =
            <fs_actfredut_curx>-hsl * lv_factor_act.

        ENDIF.

      ENDLOOP.

* End of A.Scotti 05.10.2026

      LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>).
        MOVE-CORRESPONDING <fs_actfredut> TO ls_act_exp.
        ls_act_exp-mandt = sy-mandt.
        APPEND ls_act_exp TO lt_act_exp.
        CLEAR ls_act_exp.
      ENDLOOP.
      DELETE FROM ztco_act_exp WHERE rbukrs  IN @so_bukrs
                                 AND poper  = @pa_poper
                                 AND ryear  = @pa_ryear.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results
      COMMIT WORK AND WAIT.
      MODIFY ztco_act_exp FROM TABLE lt_act_exp.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results
      COMMIT WORK AND WAIT.
    ENDIF.  " Company-only writes: serial branch; parallel master owns them
    " Conversione valute non-standard TCURX per ALV e posting
    " Standard = 2 decimali; fattore = 10 ** ( 2 - currdec )
    SELECT currkey, currdec
      FROM tcurx
      INTO TABLE @DATA(lt_tcurx).

    LOOP AT gt_matactval ASSIGNING FIELD-SYMBOL(<fs_curx>).
      DATA(lv_currdec) = 2.
      IF line_exists( lt_tcurx[ currkey = <fs_curx>-rhcur ] ).
        lv_currdec = lt_tcurx[ currkey = <fs_curx>-rhcur ]-currdec.
      ENDIF.
      IF lv_currdec <> 2.
        DATA(lv_factor) = SWITCH decfloat34( lv_currdec
          WHEN 0 THEN 100 WHEN 1 THEN 10
          WHEN 3 THEN '0.1' WHEN 4 THEN '0.01' WHEN 5 THEN '0.001'
          ELSE 1 ).
        <fs_curx>-kst001   = <fs_curx>-kst001   * lv_factor.
        <fs_curx>-kst004   = <fs_curx>-kst004   * lv_factor.
        <fs_curx>-kst006   = <fs_curx>-kst006   * lv_factor.
        <fs_curx>-cmlmpval = <fs_curx>-cmlmpval * lv_factor.
        <fs_curx>-dlmpval  = <fs_curx>-dlmpval  * lv_factor.
        <fs_curx>-cmlfrval = <fs_curx>-cmlfrval * lv_factor.
        <fs_curx>-dltfrval = <fs_curx>-dltfrval * lv_factor.
        <fs_curx>-cmlduval = <fs_curx>-cmlduval * lv_factor.
        <fs_curx>-dltduval = <fs_curx>-dltduval * lv_factor.
        <fs_curx>-dluttval = <fs_curx>-dluttval * lv_factor.
        <fs_curx>-dltttval = <fs_curx>-dltttval * lv_factor.
        <fs_curx>-dlfrtot  = <fs_curx>-dlfrtot  * lv_factor.
        <fs_curx>-dldutot  = <fs_curx>-dldutot  * lv_factor.
        <fs_curx>-cmuttval = <fs_curx>-cmuttval * lv_factor.
        <fs_curx>-cmtttval = <fs_curx>-cmtttval * lv_factor.
        <fs_curx>-totmpval = <fs_curx>-totmpval * lv_factor.
        <fs_curx>-stkvalmp = <fs_curx>-stkvalmp * lv_factor.
        <fs_curx>-stkvalfr = <fs_curx>-stkvalfr * lv_factor.
        <fs_curx>-stkvaldu = <fs_curx>-stkvaldu * lv_factor.
      ENDIF.
    ENDLOOP.

  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form save_db
*&---------------------------------------------------------------------*
FORM save_db.

  DATA: lt_post TYPE TABLE OF ztco_fredut_post,
        ls_post TYPE ztco_fredut_post.
**Begin L.A. - Fix: Add new Button in View results
*  DATA: lt_act_exp TYPE TABLE OF ztco_act_exp,
*        ls_act_exp TYPE ztco_act_exp.
*  DATA: lt_prc TYPE TABLE OF ztco_act_perc,
*        ls_prc TYPE ztco_act_perc.
**End L.A. - Fix: Add new Button in View results
  IF sy-batch IS NOT INITIAL OR pa_wkr = abap_true.
    LOOP AT gt_output ASSIGNING FIELD-SYMBOL(<fs_output>).
      MOVE-CORRESPONDING <fs_output> TO ls_post.
      ls_post-type_post = 'RESULT'.
      ls_post-mandt = sy-mandt.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_matstockpost ASSIGNING FIELD-SYMBOL(<fs_matstockpost>).
      MOVE-CORRESPONDING <fs_matstockpost> TO ls_post.
      ls_post-type_post = 'STOCK'.
      ls_post-mandt = sy-mandt.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).
      IF <fs_acdoca>-hsl IS INITIAL. "A.Scotti 06.10.2026
        CONTINUE.
      ENDIF.
      MOVE-CORRESPONDING <fs_acdoca> TO ls_post.
      ls_post-type_post = 'COGS'.
      ls_post-mandt = sy-mandt.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_consumi ASSIGNING FIELD-SYMBOL(<fs_consumi>).
      IF <fs_consumi>-hsl IS INITIAL. "A.Scotti 06.10.2026
        CONTINUE.
      ENDIF.
      MOVE-CORRESPONDING <fs_consumi> TO ls_post.
      ls_post-type_post = 'CONSUMPTION'.
      ls_post-mandt = sy-mandt.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_actclosing ASSIGNING FIELD-SYMBOL(<fs_actclosing>).
      MOVE-CORRESPONDING <fs_actclosing> TO ls_post.
      ls_post-type_post = 'ACTCLOSING'.
      ls_post-mandt = sy-mandt.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.

**Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
*    LOOP AT gt_actcost_prc ASSIGNING FIELD-SYMBOL(<fs_prc>).
*      MOVE-CORRESPONDING <fs_prc> TO ls_prc.
*      APPEND ls_prc TO lt_prc.
*      CLEAR ls_prc.
*    ENDLOOP.
*    MODIFY ZTCO_ACT_PERC FROM TABLE lt_prc.

*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>).
*      MOVE-CORRESPONDING <fs_actfredut> TO ls_act_exp.
*      ls_act_exp-mandt = sy-mandt.
*      APPEND ls_act_exp TO lt_act_exp.
*      CLEAR ls_act_exp.
*    ENDLOOP.
*    MODIFY ztco_act_exp FROM TABLE lt_act_exp.
**End L.A. - Fix: Add "% Freight & Duties" Button in View results


* Begin of A.Scotti 05.10.2026
*    DELETE FROM ztco_fredut_post
*      WHERE rbukrs IN so_bukrs.                       "L.A. - Fix Table to properly show in "View Results" Records without deleting other companies
*
* Keep historical results of previous periods
    DELETE FROM ztco_fredut_post
      WHERE rbukrs IN @so_bukrs
        AND ryear = @pa_ryear
        AND poper = @pa_poper
        AND werks IN @so_werks.
* Never delete the other plants' results from a plant worker.
* End of A.Scotti 05.10.2026




    MODIFY ztco_fredut_post FROM TABLE lt_post.
    IF sy-subrc <> 0.
      ROLLBACK WORK.
      MESSAGE 'Plant log save failed; reconcile already posted documents'
        TYPE 'E'.
    ENDIF.
    COMMIT WORK AND WAIT.
    IF sy-subrc <> 0.
      MESSAGE 'Plant log commit failed; reconcile posted documents' TYPE 'E'.
    ENDIF.


  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form retrieve_data
*&---------------------------------------------------------------------*
FORM retrieve_data.

  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_output
        WHERE type_post = 'RESULT'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "        AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*         AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026
  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_matstockpost
        WHERE type_post = 'STOCK'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "          AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026
  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_acdoca
        WHERE type_post = 'COGS'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "         AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026
  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_consumi
        WHERE type_post = 'CONSUMPTION'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "         AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026

  SELECT *
   FROM ztco_fredut_post
     INTO CORRESPONDING FIELDS OF TABLE gt_actclosing
       WHERE type_post = 'ACTCLOSING'
         "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "         AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
  REFRESH gt_actcost_prc.
  SELECT *
   FROM ztco_act_perc
     INTO CORRESPONDING FIELDS OF TABLE gt_actcost_prc
       WHERE poper  = pa_poper
         AND ryear  = pa_ryear
         AND rbukrs IN so_bukrs.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results

  IF gt_output[] IS INITIAL AND gt_actcost_prc IS INITIAL.
    MESSAGE 'Data not found' TYPE 'S'DISPLAY LIKE 'E'.
  ENDIF.

  SORT gt_output BY poper werks ASCENDING.
  PERFORM print_table USING gt_output 'X' TEXT-c99.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form get_data_matactval
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM get_data_matactval .     "Modifica Gabriele Giovannangeli 19/05/2026

  REFRESH gt_matactval_cds.

  SELECT DISTINCT *
    FROM zcds_actfredut_rep( p_poper = @pa_poper,
                                      p_ryear = @pa_ryear )
      WHERE rbukrs IN @so_bukrs
        AND werks IN @so_werks
        AND bklas IN @gr_bklas     "L.A. - Fix: Filter BKLAS with set
      INTO CORRESPONDING FIELDS OF TABLE @gt_matactval_cds.

  " Conversione valute non-standard TCURX per ALV
  SELECT currkey, currdec
    FROM tcurx
    INTO TABLE @DATA(lt_tcurx_cds).

  LOOP AT gt_matactval_cds ASSIGNING FIELD-SYMBOL(<fs_curx_cds>).
    DATA(lv_currdec_cds) = 2.
    IF line_exists( lt_tcurx_cds[ currkey = <fs_curx_cds>-rhcur ] ).
      lv_currdec_cds = lt_tcurx_cds[ currkey = <fs_curx_cds>-rhcur ]-currdec.
    ENDIF.
    IF lv_currdec_cds <> 2.
      DATA(lv_factor_cds) = SWITCH decfloat34( lv_currdec_cds
        WHEN 0 THEN 100 WHEN 1 THEN 10
        WHEN 3 THEN '0.1' WHEN 4 THEN '0.01' WHEN 5 THEN '0.001'
        ELSE 1 ).
      <fs_curx_cds>-kst001   = <fs_curx_cds>-kst001   * lv_factor_cds.
      <fs_curx_cds>-kst004   = <fs_curx_cds>-kst004   * lv_factor_cds.
      <fs_curx_cds>-kst006   = <fs_curx_cds>-kst006   * lv_factor_cds.
      <fs_curx_cds>-cmlmpval = <fs_curx_cds>-cmlmpval * lv_factor_cds.
      <fs_curx_cds>-dlmpval  = <fs_curx_cds>-dlmpval  * lv_factor_cds.
      <fs_curx_cds>-cmlfrval = <fs_curx_cds>-cmlfrval * lv_factor_cds.
      <fs_curx_cds>-dltfrval = <fs_curx_cds>-dltfrval * lv_factor_cds.
      <fs_curx_cds>-cmlduval = <fs_curx_cds>-cmlduval * lv_factor_cds.
      <fs_curx_cds>-dltduval = <fs_curx_cds>-dltduval * lv_factor_cds.
      <fs_curx_cds>-dluttval = <fs_curx_cds>-dluttval * lv_factor_cds.
      <fs_curx_cds>-dltttval = <fs_curx_cds>-dltttval * lv_factor_cds.
      <fs_curx_cds>-dlfrtot  = <fs_curx_cds>-dlfrtot  * lv_factor_cds.
      <fs_curx_cds>-dldutot  = <fs_curx_cds>-dldutot  * lv_factor_cds.
      <fs_curx_cds>-cmuttval = <fs_curx_cds>-cmuttval * lv_factor_cds.
      <fs_curx_cds>-cmtttval = <fs_curx_cds>-cmtttval * lv_factor_cds.
      <fs_curx_cds>-totmpval = <fs_curx_cds>-totmpval * lv_factor_cds.
      <fs_curx_cds>-stkvalmp = <fs_curx_cds>-stkvalmp * lv_factor_cds.
      <fs_curx_cds>-stkvalfr = <fs_curx_cds>-stkvalfr * lv_factor_cds.
      <fs_curx_cds>-stkvaldu = <fs_curx_cds>-stkvaldu * lv_factor_cds.
      <fs_curx_cds>-totstmat = <fs_curx_cds>-totstmat * lv_factor_cds.
      <fs_curx_cds>-totstfre = <fs_curx_cds>-totstfre * lv_factor_cds.
      <fs_curx_cds>-totstdut = <fs_curx_cds>-totstdut * lv_factor_cds.
      <fs_curx_cds>-totst    = <fs_curx_cds>-totst    * lv_factor_cds.
      <fs_curx_cds>-totact   = <fs_curx_cds>-totact   * lv_factor_cds.
    ENDIF.
  ENDLOOP.
ENDFORM.
*&---------------------------------------------------------------------*
*& Include          Z_ACTFREDUT_F03
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Form post
*&---------------------------------------------------------------------*
FORM post.

  DATA: lt_matstock     TYPE TABLE OF ty_matstockpost,
        lt_matstock_rev TYPE TABLE OF ty_matstockpost,
        lt_acdoca       TYPE TABLE OF zv_actfredut_ac,
        lt_acdoca_rev   TYPE TABLE OF zv_actfredut_ac,
        lt_consumi      TYPE TABLE OF zv_actfredut_con,
        lt_consumi_rev  TYPE TABLE OF zv_actfredut_con,
        ls_matstock     TYPE ty_matstockpost,
        lv_dluttval     TYPE acdoca-hsl,
        lv_dltttval     TYPE acdoca-hsl,
        lv_hsl          TYPE acdoca-hsl,
        lv_werks        TYPE werks_d,
        lv_tabix        TYPE sy-tabix,
        lv_iter         TYPE sy-tabix.

  IF gt_matactval[] IS NOT INITIAL.
    SELECT DISTINCT werks, prctr
      FROM zco_mtrmst
      FOR ALL ENTRIES IN @gt_matactval
        WHERE werks = @gt_matactval-werks
          AND bklas = 'ZFNG'
            INTO TABLE @DATA(lt_prctr).

    SELECT DISTINCT werks, rcntr
      FROM ztco_rtlcogs
      FOR ALL ENTRIES IN @gt_matactval
        WHERE werks = @gt_matactval-werks
          INTO TABLE @DATA(lt_rcntr).

  ENDIF.

* Actual material rows, rather than a count from a different CDS selection.
  TYPES: BEGIN OF ty_ap_stock_count,
           werks TYPE werks_d,
           count TYPE i,
         END OF ty_ap_stock_count.
  DATA lt_stk_count TYPE STANDARD TABLE OF ty_ap_stock_count
                     WITH DEFAULT KEY.
  LOOP AT gt_matactval INTO DATA(ls_count_material)
    GROUP BY ( werks = ls_count_material-werks size = GROUP SIZE )
    INTO DATA(ls_count_group).
    APPEND VALUE #( werks = ls_count_group-werks
                    count = ls_count_group-size ) TO lt_stk_count.
  ENDLOOP.

  "STOCK
  SORT gt_matactval BY werks.
  LOOP AT gt_matactval INTO DATA(ls_rows)
    GROUP BY ( werks = ls_rows-werks ) INTO DATA(ls_group).
    CLEAR: lv_tabix,
           lv_iter.
    LOOP AT GROUP ls_group INTO DATA(ls_grp_art).

*   L.A. - Fix: Remove materials with 0
*    IF ls_grp_art-dltttval IS INITIAL.
*      CONTINUE.
*    ENDIF.

      IF lv_tabix GE 998.
        lv_iter += lv_tabix.
        READ TABLE lt_stk_count ASSIGNING FIELD-SYMBOL(<fs_stk_count>) WITH KEY ls_grp_art-werks.
        IF sy-subrc EQ 0.
          DATA(lv_count) = <fs_stk_count>-count - lv_iter.
        ENDIF.
        lv_tabix = 1.
      ELSE.
        lv_tabix += 1.
      ENDIF.
      IF lv_werks NE ls_grp_art-werks.
        lv_werks = ls_grp_art-werks.
        lv_tabix = 1.
        READ TABLE lt_stk_count ASSIGNING <fs_stk_count> WITH KEY ls_grp_art-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_stk_count>-count - lv_iter.
        ENDIF.
      ENDIF.
      CLEAR gs_matstockpost.
      MOVE-CORRESPONDING ls_grp_art TO gs_matstockpost.
      CASE gs_matstockpost-bklas.
        WHEN 'ZFNG'.
          gs_matstockpost-racct = co_account_zfng.
        WHEN 'ZUNF'.
          gs_matstockpost-racct = co_account_zunf.
        WHEN 'ZNS1' .
          gs_matstockpost-racct = co_account_zns1.
        WHEN OTHERS.
      ENDCASE.
      gs_matstockpost-blart  = co_blart.
      gs_matstockpost-bldat  = gv_date_end.
      gs_matstockpost-budat  = gv_date_end.
      gs_matstockpost-zcount = lv_tabix.
      READ TABLE lt_rcntr ASSIGNING FIELD-SYMBOL(<fs_rcntr>) WITH KEY ls_grp_art-werks.
      IF sy-subrc EQ 0.
        gs_matstockpost-rcntr    = <fs_rcntr>-rcntr.
      ENDIF.
      APPEND gs_matstockpost TO lt_matstock.
      lv_dluttval += ls_grp_art-dluttval.
      lv_dltttval += ls_grp_art-dltttval.
      CLEAR: gs_matstockpost-dluttval,
             gs_matstockpost-dltttval,
             gs_matstockpost-racct,
             gs_matstockpost-zcount,
             gs_matstockpost-matnr.
      IF lines( lt_matstock ) GE 998 OR lv_tabix = lv_count.
        gs_matstockpost-dluttval = - lv_dluttval.
        gs_matstockpost-dltttval = - lv_dltttval.
        gs_matstockpost-racct    = co_account_counter.
        gs_matstockpost-zcount   = lv_tabix + 1.
        READ TABLE lt_prctr ASSIGNING FIELD-SYMBOL(<fs_prctr>) WITH KEY ls_grp_art-werks.
        IF sy-subrc EQ 0.
          gs_matstockpost-prctr    = <fs_prctr>-prctr.
        ENDIF.
        APPEND gs_matstockpost TO lt_matstock.
        CLEAR gs_matstockpost.
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_stk.
        APPEND LINES OF lt_matstock TO gt_matstockpost.
        lt_matstock_rev = VALUE #( FOR ls IN lt_matstock
                               ( poper    = gv_date_next+4(2)
                                 ryear    = gv_date_next(4)
                                 rbukrs   = ls-rbukrs
                                 rhcur    = ls-rhcur
                                 werks    = ls-werks
                                 matnr    = ls-matnr
                                 racct    = ls-racct
                                 dluttval = - ls-dluttval
                                 dltttval = - ls-dltttval
                                 bldat    = gv_date_next
                                 budat    = gv_date_next
                                 zcount   = ls-zcount
                                 prctr    = ls-prctr
                                 rcntr    = ls-rcntr
                                 blart    = ls-blart ) ).
        PERFORM bapi_acc_document USING lt_matstock_rev lt_acdoca lt_consumi co_stk.
        CLEAR: lt_matstock[],
               lv_dluttval,
               lv_dltttval,
               lv_count.
      ENDIF.
    ENDLOOP.
  ENDLOOP.
*  "CGS
  SELECT DISTINCT *
      FROM zcds_actfredut_acdoca( p_poper = @pa_poper,
                                  p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                                  "Modifica Gabriele Giovannangeli 19/05/2026
          INTO TABLE @DATA(lt_acdoca_init).
  IF lt_acdoca_init[] IS NOT INITIAL.
    DATA lt_cgs_count TYPE STANDARD TABLE OF ty_ap_stock_count
                       WITH DEFAULT KEY.
    LOOP AT lt_acdoca_init INTO DATA(ls_count_cogs)
      GROUP BY ( werks = ls_count_cogs-werks size = GROUP SIZE )
      INTO DATA(ls_cogs_group_count).
      APPEND VALUE #( werks = ls_cogs_group_count-werks
                      count = ls_cogs_group_count-size * 3 ) TO lt_cgs_count.
    ENDLOOP.
    SELECT DISTINCT werks, rcntr
      FROM ztco_rtlcogs
        FOR ALL ENTRIES IN @lt_acdoca_init
          WHERE werks = @lt_acdoca_init-werks
            INTO TABLE @DATA(lt_rcntr_acdoca).
  ENDIF.

  SORT lt_acdoca_init BY werks.
  CLEAR: lv_iter,
         lv_tabix,
         lv_count,
         lv_werks.
  LOOP AT lt_acdoca_init INTO DATA(ls_rows_ac)
    GROUP BY ( werks = ls_rows_ac-werks ) INTO DATA(ls_group_ac).
    CLEAR: lv_tabix,
           lv_iter.
    LOOP AT GROUP ls_group_ac INTO DATA(ls_grp_art_ac).
      IF lv_tabix GE 996.
        lv_iter += lv_tabix.
        READ TABLE lt_cgs_count ASSIGNING FIELD-SYMBOL(<fs_cgs_count>) WITH KEY ls_grp_art_ac-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cgs_count>-count - lv_iter.
        ENDIF.
        lv_tabix = 1.
      ELSE.
        lv_tabix += 1.
      ENDIF.
      IF lv_werks NE ls_grp_art_ac-werks.
        lv_werks = ls_grp_art_ac-werks.
        lv_tabix = 1.
        READ TABLE lt_cgs_count ASSIGNING <fs_cgs_count> WITH KEY ls_grp_art_ac-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cgs_count>-count - lv_iter.
        ENDIF.
      ENDIF.
      CLEAR gs_acdoca.
      MOVE-CORRESPONDING ls_grp_art_ac TO gs_acdoca.
      gs_acdoca-racct  = co_mp_hk.
      gs_acdoca-zcount = lv_tabix.
      gs_acdoca-budat  = gv_date_end.
      READ TABLE lt_rcntr ASSIGNING <fs_rcntr> WITH KEY ls_grp_art_ac-werks.
      IF sy-subrc EQ 0.
        gs_acdoca-rcntr = <fs_rcntr>-rcntr.
      ENDIF.
      READ TABLE gt_matactval ASSIGNING FIELD-SYMBOL(<fs_matactval>) WITH KEY poper  = pa_poper
                                                                              ryear  = pa_ryear
                                                                              rbukrs = ls_grp_art_ac-rbukrs
                                                                              werks  = ls_grp_art_ac-werks
                                                                              matnr  = ls_grp_art_ac-matnr.
      IF sy-subrc EQ 0.
        gs_acdoca-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dlmpval.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      lv_hsl += gs_acdoca-hsl.
      gs_acdoca-zcount += 1.
      lv_tabix += 1.
      gs_acdoca-racct = co_freight_hk.
      READ TABLE gt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = pa_poper
                                                                ryear  = pa_ryear
                                                                rbukrs = ls_grp_art_ac-rbukrs
                                                                werks  = ls_grp_art_ac-werks
                                                                matnr  = ls_grp_art_ac-matnr.
      IF sy-subrc EQ 0.
        gs_acdoca-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dltfrval.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      lv_hsl += gs_acdoca-hsl.
      gs_acdoca-zcount += 1.
      lv_tabix += 1.
      gs_acdoca-racct = co_duty_hk.
      READ TABLE gt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = pa_poper
                                                                ryear  = pa_ryear
                                                                rbukrs = ls_grp_art_ac-rbukrs
                                                                werks  = ls_grp_art_ac-werks
                                                                matnr  = ls_grp_art_ac-matnr.
      IF sy-subrc EQ 0.
        gs_acdoca-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dltduval.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      lv_hsl += gs_acdoca-hsl.
      CLEAR: gs_acdoca-hsl,
             gs_acdoca-racct,
             gs_acdoca-zcount,
             gs_acdoca-matnr.
      IF lines( lt_acdoca ) GE 996 OR lv_tabix = lv_count.
        gs_acdoca-hsl = - lv_hsl.
        gs_acdoca-racct    = co_acc_count.
        gs_acdoca-zcount   = lv_tabix + 1.
        READ TABLE lt_prctr ASSIGNING <fs_prctr> WITH KEY ls_grp_art_ac-werks.
        IF sy-subrc EQ 0.
          gs_acdoca-prctr    = <fs_prctr>-prctr.
        ENDIF.
        APPEND gs_acdoca TO lt_acdoca.
        CLEAR gs_acdoca.
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_cgs.
        APPEND LINES OF lt_acdoca TO gt_acdoca.
        lt_acdoca_rev = VALUE #( FOR lac IN lt_acdoca
                               ( rbukrs                    = lac-rbukrs
                                 werks                     = lac-werks
                                 ryear                     = gv_date_next(4)
                                 poper                     = gv_date_next+4(2)
                                 matnr                     = lac-matnr
                                 paobjnr                   = lac-paobjnr
                                 kunnr                     = lac-kunnr
                                 rcntr                     = lac-rcntr
                                 prctr                     = lac-prctr
                                 rhcur                     = lac-rhcur
                                 vkorg                     = lac-vkorg
                                 vtweg                     = lac-vtweg
                                 spart                     = lac-spart
                                 land1                     = lac-land1
                                 kunre                     = lac-kunre
                                 kunwe                     = lac-kunwe
                                 zz1_elementary_line_mse   = lac-zz1_elementary_line_mse
                                 zz1_prodseasonyear_mse    = lac-zz1_prodseasonyear_mse
                                 zz1_mcarea_mse            = lac-zz1_mcarea_mse
                                 zz1_ship_to_country_mse   = lac-zz1_ship_to_country_mse
                                 zz1_macro_line_mse        = lac-zz1_macro_line_mse
                                 zz1_market_mse            = lac-zz1_market_mse
                                 zz1_rsub_class_mse        = lac-zz1_rsub_class_mse
                                 zz1_group_line_mse        = lac-zz1_group_line_mse
                                 zz1_retail_class_mse      = lac-zz1_retail_class_mse
                                 zz1_region_mse            = lac-zz1_region_mse
                                 zz1_zz1_subchn1_mse_mse   = lac-zz1_zz1_subchn1_mse_mse
                                 zz1_merch_col_mse         = lac-zz1_merch_col_mse
                                 zz1_material_group_mse    = lac-zz1_material_group_mse
                                 zz1_channel_mse           = lac-zz1_channel_mse
                                 zz1_prodseasonality_mse   = lac-zz1_prodseasonality_mse
                                 zz1_gender_mse            = lac-zz1_gender_mse
                                 zz1_brand_mse             = lac-zz1_brand_mse
                                 zz1_zz1_subchn2_mse_mse   = lac-zz1_zz1_subchn2_mse_mse
                                 zzline                    = lac-zzline
                                 zzchannel                 = lac-zzchannel
                                 zzseason                  = lac-zzseason
                                 zzsalestyp                = lac-zzsalestyp
                                 zzmarket                  = lac-zzmarket
                                 zzbrand                   = lac-zzbrand
                                 budat                     = gv_date_next
                                 racct                     = lac-racct
                                 zcount                    = lac-zcount
                                 hsl                       = - lac-hsl
                                 co_megbtr                 = lac-co_megbtr ) ).
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca_rev lt_consumi co_cgs.
        CLEAR: lt_acdoca[],
               lv_hsl.
      ENDIF.
    ENDLOOP.
    IF lt_acdoca[] IS NOT INITIAL.
      CLEAR gs_acdoca.
      gs_acdoca-hsl      = - lv_hsl.
      gs_acdoca-racct    = co_acc_count.
      gs_acdoca-zcount   = lv_tabix + 1.
      gs_acdoca-werks    = lv_werks.
      gs_acdoca-budat    = gv_date_end.
      READ TABLE lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_ac>) INDEX 1.
      IF sy-subrc EQ 0.
        gs_acdoca-rhcur  = <fs_ac>-rhcur.
      ENDIF.
      READ TABLE lt_prctr ASSIGNING <fs_prctr> WITH KEY lv_werks.
      IF sy-subrc EQ 0.
        gs_acdoca-prctr  = <fs_prctr>-prctr.
      ENDIF.
      READ TABLE lt_rcntr ASSIGNING <fs_rcntr> WITH KEY lv_werks.
      IF sy-subrc EQ 0.
        gs_acdoca-rcntr  = <fs_rcntr>-rcntr.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      CLEAR gs_acdoca.
      PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_cgs.
      APPEND LINES OF lt_acdoca TO gt_acdoca.
      lt_acdoca_rev = VALUE #( FOR lac IN lt_acdoca
                             ( rbukrs                    = lac-rbukrs
                               werks                     = lac-werks
                               ryear                     = gv_date_next(4)
                               poper                     = gv_date_next+4(2)
                               matnr                     = lac-matnr
                               paobjnr                   = lac-paobjnr
                               kunnr                     = lac-kunnr
                               rcntr                     = lac-rcntr
                               prctr                     = lac-prctr
                               rhcur                     = lac-rhcur
                               vkorg                     = lac-vkorg
                               vtweg                     = lac-vtweg
                               spart                     = lac-spart
                               land1                     = lac-land1
                               kunre                     = lac-kunre
                               kunwe                     = lac-kunwe
                               zz1_elementary_line_mse   = lac-zz1_elementary_line_mse
                               zz1_prodseasonyear_mse    = lac-zz1_prodseasonyear_mse
                               zz1_mcarea_mse            = lac-zz1_mcarea_mse
                               zz1_ship_to_country_mse   = lac-zz1_ship_to_country_mse
                               zz1_macro_line_mse        = lac-zz1_macro_line_mse
                               zz1_market_mse            = lac-zz1_market_mse
                               zz1_rsub_class_mse        = lac-zz1_rsub_class_mse
                               zz1_group_line_mse        = lac-zz1_group_line_mse
                               zz1_retail_class_mse      = lac-zz1_retail_class_mse
                               zz1_region_mse            = lac-zz1_region_mse
                               zz1_zz1_subchn1_mse_mse   = lac-zz1_zz1_subchn1_mse_mse
                               zz1_merch_col_mse         = lac-zz1_merch_col_mse
                               zz1_material_group_mse    = lac-zz1_material_group_mse
                               zz1_channel_mse           = lac-zz1_channel_mse
                               zz1_prodseasonality_mse   = lac-zz1_prodseasonality_mse
                               zz1_gender_mse            = lac-zz1_gender_mse
                               zz1_brand_mse             = lac-zz1_brand_mse
                               zz1_zz1_subchn2_mse_mse   = lac-zz1_zz1_subchn2_mse_mse
                               zzline                    = lac-zzline
                               zzchannel                 = lac-zzchannel
                               zzseason                  = lac-zzseason
                               zzsalestyp                = lac-zzsalestyp
                               zzmarket                  = lac-zzmarket
                               zzbrand                   = lac-zzbrand
                               budat                     = gv_date_next
                               racct                     = lac-racct
                               zcount                    = lac-zcount
                               hsl                       = - lac-hsl
                               co_megbtr                 = lac-co_megbtr ) ).
      PERFORM bapi_acc_document USING lt_matstock lt_acdoca_rev lt_consumi co_cgs.
      CLEAR: lt_acdoca[],
             lv_hsl.
    ENDIF.
  ENDLOOP.

  "CONSUMI
  SELECT DISTINCT *
    FROM zcds_actfredut_acdoca_cons( p_poper = @pa_poper,
                                     p_ryear = @pa_ryear )
      WHERE rbukrs IN @so_bukrs
        AND werks IN @so_werks                                  "Modifica Gabriele Giovannangeli 19/05/2026
        AND bklas IN @gr_bklas                                  "L.A. - Fix: Filter BKLAS with set
        INTO TABLE @DATA(lt_acdoca_cons_init).
  IF lt_acdoca_cons_init[] IS NOT INITIAL.
    DATA lt_cns_count TYPE STANDARD TABLE OF ty_ap_stock_count
                       WITH DEFAULT KEY.
    LOOP AT lt_acdoca_cons_init INTO DATA(ls_count_cons)
      GROUP BY ( werks = ls_count_cons-werks size = GROUP SIZE )
      INTO DATA(ls_cons_group_count).
      APPEND VALUE #( werks = ls_cons_group_count-werks
                      count = ls_cons_group_count-size ) TO lt_cns_count.
    ENDLOOP.
  ENDIF.

  SORT lt_acdoca_cons_init BY werks.
  CLEAR: lv_iter,
         lv_tabix,
         lv_count,
         lv_werks.
  LOOP AT lt_acdoca_cons_init INTO DATA(ls_rows_cons)
  GROUP BY ( werks = ls_rows_cons-werks ) INTO DATA(ls_group_cons).
    CLEAR: lv_tabix,
           lv_iter.
    LOOP AT GROUP ls_group_cons INTO DATA(ls_grp_art_cons).
      IF lv_tabix GE 998.
        lv_iter += lv_tabix.
        READ TABLE lt_cns_count ASSIGNING FIELD-SYMBOL(<fs_cns_count>) WITH KEY ls_grp_art_cons-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cns_count>-count - lv_iter.
        ENDIF.
        lv_tabix = 1.
      ELSE.
        lv_tabix += 1.
      ENDIF.
      IF lv_werks NE ls_grp_art_cons-werks.
        lv_werks = ls_grp_art_cons-werks.
        lv_tabix = 1.
        READ TABLE lt_cns_count ASSIGNING <fs_cns_count> WITH KEY ls_grp_art_cons-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cns_count>-count - lv_iter.
        ENDIF.
      ENDIF.
      CLEAR gs_consumi.
      MOVE-CORRESPONDING ls_grp_art_cons TO gs_consumi.
      gs_consumi-zcount = lv_tabix.
      gs_consumi-budat = gv_date_end.
      READ TABLE lt_rcntr ASSIGNING <fs_rcntr> WITH KEY ls_grp_art_cons-werks.
      IF sy-subrc EQ 0.
        gs_consumi-rcntr = <fs_rcntr>-rcntr.
      ENDIF.
      READ TABLE gt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = pa_poper
                                                                ryear  = pa_ryear
                                                                rbukrs = ls_grp_art_cons-rbukrs
                                                                werks  = ls_grp_art_cons-werks
                                                                matnr  = ls_grp_art_cons-matnr.
      IF sy-subrc EQ 0.
        gs_consumi-hsl = ls_grp_art_cons-co_megbtr * <fs_matactval>-dluttval.
      ENDIF.

      CASE  gs_consumi-racct.
        WHEN 'Z7550801'.
          gs_consumi-racct = 'Z7551801'.
        WHEN 'Z7600801'.
          gs_consumi-racct = 'Z7601801'.
        WHEN 'Z7450801'.
          gs_consumi-racct = 'Z7451801'.
        WHEN 'Z7400801'.
          gs_consumi-racct = 'Z7401801'.
        WHEN 'Z7550702'.
          gs_consumi-racct = 'Z7551702'.
        WHEN 'Z7600702'.
          gs_consumi-racct = 'Z7601702'.
        WHEN 'Z7450702'.
          gs_consumi-racct = 'Z7451702'.
        WHEN 'Z7400702'.
          gs_consumi-racct = 'Z7401702'.
        WHEN 'Z7550701'.
          gs_consumi-racct = 'Z7551701'.
        WHEN 'Z7600701'.
          gs_consumi-racct = 'Z7601701'.
        WHEN 'Z7450701'.
          gs_consumi-racct = 'Z7451701'.
        WHEN 'Z7400701'.
          gs_consumi-racct = 'Z7401701'.
        WHEN OTHERS.
      ENDCASE.

      APPEND gs_consumi TO lt_consumi.
      lv_hsl += gs_consumi-hsl.
      CLEAR: gs_consumi-hsl,
             gs_consumi-racct,
             gs_consumi-zcount,
             gs_consumi-matnr.
      IF lines( lt_consumi ) GE 998 OR lv_tabix = lv_count.
        gs_consumi-hsl   = - lv_hsl.
        gs_consumi-racct = co_acc_bal.
        gs_consumi-zcount   = lv_tabix + 1.
        READ TABLE lt_prctr ASSIGNING <fs_prctr> WITH KEY ls_grp_art_cons-werks.
        IF sy-subrc EQ 0.
          gs_consumi-prctr = <fs_prctr>-prctr.
        ENDIF.
        APPEND gs_consumi TO lt_consumi.
        CLEAR gs_consumi.
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_cns.
        APPEND LINES OF lt_consumi TO gt_consumi.
        lt_consumi_rev = VALUE #( FOR lcons IN lt_consumi
                                ( rbukrs    = lcons-rbukrs
                                  werks     = lcons-werks
                                  ryear     = gv_date_next(4)
                                  poper     = gv_date_next+4(2)
                                  matnr     = lcons-matnr
                                  rcntr     = lcons-rcntr
                                  prctr     = lcons-prctr
                                  rhcur      = lcons-rhcur
                                  racct     = lcons-racct
                                  budat     = gv_date_next
                                  hsl       = - lcons-hsl
                                  zcount    = lcons-zcount
                                  co_megbtr = lcons-co_megbtr ) ).
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi_rev co_cns.
        CLEAR: lt_consumi[],
               lv_hsl.
      ENDIF.
    ENDLOOP.
  ENDLOOP.
* Company closing is performed once after the plant tasks in parallel mode.
  IF pa_wkr IS INITIAL.
    PERFORM post_closing.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form bapi_acc_document
*&---------------------------------------------------------------------*
FORM bapi_acc_document USING lt_matstock TYPE tty_matstockpost
                             lt_acdoca   TYPE tty_actfredut_ac
                             lt_consumi  TYPE tty_actfredut_con
                             lv_costante.

  DATA: lt_accountgl      TYPE TABLE OF bapiacgl09,
        lt_currencyamount TYPE TABLE OF bapiaccr09,
        lt_extension2     TYPE TABLE OF bapiparex,
        lt_criteria       TYPE TABLE OF bapiackec9,
        lt_return         TYPE TABLE OF bapiret2,
        ls_documentheader TYPE bapiache09,
        ls_accountgl      TYPE bapiacgl09,
        ls_currencyamount TYPE bapiaccr09,
        ls_extension2     TYPE bapiparex,
        ls_criteria       TYPE bapiackec9,
        ls_return         TYPE bapiret2,
        lv_obj_type       TYPE  bapiache09-obj_type,
        lv_obj_key        TYPE  bapiache09-obj_key,
        lv_obj_sys        TYPE bapiache09-obj_sys,
        lv_tabix          TYPE sy-tabix,
        lv_count          TYPE sy-tabix,
        lv_reval(50)      TYPE c,
        lv_plant          TYPE werks_d.

  CLEAR: lv_tabix,
         lv_plant.
  CASE lv_costante.
    WHEN co_stk.
      lv_count = lines( lt_matstock ).
      lv_reval = co_stk_d.
      SORT lt_matstock BY zcount ASCENDING.
      LOOP AT lt_matstock ASSIGNING FIELD-SYMBOL(<fs_matstock>).
        lv_tabix = sy-tabix.
        IF <fs_matstock>-zcount EQ 1.
          CLEAR ls_documentheader.
          ls_documentheader-bus_act    = 'RFBU'.
          ls_documentheader-username   = sy-uname.
          ls_documentheader-header_txt = 'HEADER_TEXT'.
          ls_documentheader-comp_code  = <fs_matstock>-rbukrs.
          ls_documentheader-doc_date   = <fs_matstock>-bldat.
          ls_documentheader-pstng_date = <fs_matstock>-budat.
          ls_documentheader-fis_period = <fs_matstock>-poper.
          ls_documentheader-fisc_year  = <fs_matstock>-ryear.
          ls_documentheader-doc_type   = 'SA'.
          lv_plant = <fs_matstock>-werks.
        ENDIF.
        ls_accountgl-itemno_acc    = <fs_matstock>-zcount.
        ls_accountgl-gl_account    = <fs_matstock>-racct.
        ls_accountgl-item_text     = 'ITEM_TEXT'.
        ls_accountgl-fis_period    = <fs_matstock>-poper.
        ls_accountgl-fisc_year     = <fs_matstock>-ryear.
        ls_accountgl-comp_code     = <fs_matstock>-rbukrs.
        ls_accountgl-plant         = <fs_matstock>-werks.
        ls_accountgl-pstng_date    = <fs_matstock>-budat.
        ls_accountgl-costcenter    = <fs_matstock>-rcntr.
        ls_accountgl-profit_ctr    = <fs_matstock>-prctr.
        ls_accountgl-material_long = <fs_matstock>-matnr.
        IF lv_tabix = lines( lt_matstock ).
          READ TABLE gt_matactval ASSIGNING FIELD-SYMBOL(<fs_mat>) WITH KEY poper  = <fs_matstock>-poper
                                                                            ryear  = <fs_matstock>-ryear
                                                                            rbukrs = <fs_matstock>-rbukrs
                                                                            werks  = <fs_matstock>-werks
                                                                            matnr  = <fs_matstock>-matnr.
          IF sy-subrc EQ 0.
            ls_accountgl-quantity = <fs_mat>-lbkum.
            ls_accountgl-base_uom = 'EA'.
          ENDIF.
        ENDIF.
        ls_currencyamount-itemno_acc = <fs_matstock>-zcount.
        ls_currencyamount-currency   = <fs_matstock>-rhcur.
        ls_currencyamount-amt_doccur = <fs_matstock>-dltttval.
*        IF <fs_matstock>-rhcur = 'TWD'.
*          ls_currencyamount-amt_doccur = ls_currencyamount-amt_doccur * 100.
*        ENDIF.
        APPEND ls_accountgl TO lt_accountgl.
        APPEND ls_currencyamount TO lt_currencyamount.
        CLEAR: ls_accountgl,
               ls_currencyamount.
      ENDLOOP.

    WHEN co_cgs.
      lv_count = lines( lt_acdoca ).
      lv_reval = co_cgs_d.
      SORT lt_acdoca BY zcount ASCENDING.
      LOOP AT lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).
        lv_tabix = sy-tabix.
        IF <fs_acdoca>-zcount EQ 1.
          CLEAR ls_documentheader.
          ls_documentheader-bus_act    = 'RFBU'.
          ls_documentheader-username   = sy-uname.
          ls_documentheader-header_txt = 'HEADER_TEXT'.
          ls_documentheader-comp_code  = <fs_acdoca>-rbukrs.
          ls_documentheader-doc_date   = <fs_acdoca>-budat.
          ls_documentheader-pstng_date = <fs_acdoca>-budat.
          ls_documentheader-fis_period = <fs_acdoca>-poper.
          ls_documentheader-fisc_year  = <fs_acdoca>-ryear.
          ls_documentheader-doc_type   = 'SA'.
          lv_plant = <fs_acdoca>-werks.
        ENDIF.
        ls_accountgl-itemno_acc    = <fs_acdoca>-zcount.
        ls_accountgl-gl_account    = <fs_acdoca>-racct.
        ls_accountgl-item_text     = 'ITEM_TEXT'.
        ls_accountgl-fis_period    = <fs_acdoca>-poper.
        ls_accountgl-fisc_year     = <fs_acdoca>-ryear.
        ls_accountgl-comp_code     = <fs_acdoca>-rbukrs.
        ls_accountgl-plant         = <fs_acdoca>-werks.
        ls_accountgl-pstng_date    = <fs_acdoca>-budat.
        ls_accountgl-costcenter    = <fs_acdoca>-rcntr.
        ls_accountgl-material_long = <fs_acdoca>-matnr.
        IF lv_tabix = lines( lt_acdoca ).
          READ TABLE gt_matactval ASSIGNING <fs_mat> WITH KEY poper  = <fs_acdoca>-poper
                                                              ryear  = <fs_acdoca>-ryear
                                                              rbukrs = <fs_acdoca>-rbukrs
                                                              werks  = <fs_acdoca>-werks
                                                              matnr  = <fs_acdoca>-matnr.
          IF sy-subrc EQ 0.
            ls_accountgl-quantity = <fs_mat>-lbkum.
            ls_accountgl-base_uom = 'EA'.
          ENDIF.
        ENDIF.
        ls_currencyamount-itemno_acc = <fs_acdoca>-zcount.
        ls_currencyamount-currency   = <fs_acdoca>-rhcur.
        ls_currencyamount-amt_doccur = <fs_acdoca>-hsl.

        CONCATENATE <fs_acdoca>-zcount
                    <fs_acdoca>-zzline
                    <fs_acdoca>-zzchannel
                    <fs_acdoca>-zzseason
                    <fs_acdoca>-zzsalestyp
                    <fs_acdoca>-zzmarket
                    <fs_acdoca>-zzbrand
                    <fs_acdoca>-paobjnr
*                    <fs_acdoca>-zzlifnr
*                    <fs_acdoca>-kunnr
                    INTO ls_extension2-valuepart1 RESPECTING BLANKS.
        ls_extension2-structure = 'CI_COBL'.

        APPEND ls_extension2 TO lt_extension2.
        APPEND ls_accountgl TO lt_accountgl.
        APPEND ls_currencyamount TO lt_currencyamount.
        CLEAR: ls_accountgl,
               ls_currencyamount,
               ls_extension2.
*               ls_criteria.
      ENDLOOP.
    WHEN co_cns.
      lv_count = lines( lt_consumi ).
      lv_reval = co_cns_d.
      SORT lt_consumi BY zcount ASCENDING.
      LOOP AT lt_consumi ASSIGNING FIELD-SYMBOL(<fs_consumi>).
        lv_tabix = sy-tabix.
        IF <fs_consumi>-zcount EQ 1.
          CLEAR ls_documentheader.
          ls_documentheader-bus_act    = 'RFBU'.
          ls_documentheader-username   = sy-uname.
          ls_documentheader-header_txt = 'HEADER_TEXT'.
          ls_documentheader-comp_code  = <fs_consumi>-rbukrs.
          ls_documentheader-pstng_date = <fs_consumi>-budat.
          ls_documentheader-doc_date   = <fs_consumi>-budat.
          ls_documentheader-fis_period = <fs_consumi>-poper.
          ls_documentheader-fisc_year  = <fs_consumi>-ryear.
          ls_documentheader-doc_type   = 'SA'.
          lv_plant = <fs_consumi>-werks.
        ENDIF.
        ls_accountgl-itemno_acc    = <fs_consumi>-zcount.
        ls_accountgl-gl_account    = <fs_consumi>-racct.
        ls_accountgl-item_text     = 'ITEM_TEXT'.
        ls_accountgl-fis_period    = <fs_consumi>-poper.
        ls_accountgl-fisc_year     = <fs_consumi>-ryear.
        ls_accountgl-comp_code     = <fs_consumi>-rbukrs.
        ls_accountgl-plant         = <fs_consumi>-werks.
        ls_accountgl-pstng_date    = <fs_consumi>-budat.
        ls_accountgl-value_date    = <fs_consumi>-budat.
        ls_accountgl-costcenter    = <fs_consumi>-rcntr.
        ls_accountgl-profit_ctr    = <fs_consumi>-prctr.
        ls_accountgl-material_long = <fs_consumi>-matnr.
        IF lv_tabix = lines( lt_consumi ).
          READ TABLE gt_matactval ASSIGNING <fs_mat> WITH KEY poper  = <fs_consumi>-poper
                                                              ryear  = <fs_consumi>-ryear
                                                              rbukrs = <fs_consumi>-rbukrs
                                                              werks  = <fs_consumi>-werks
                                                              matnr  = <fs_consumi>-matnr.
          IF sy-subrc EQ 0.
            ls_accountgl-quantity = <fs_mat>-lbkum.
            ls_accountgl-base_uom = 'EA'.
          ENDIF.
        ENDIF.
        ls_currencyamount-itemno_acc = <fs_consumi>-zcount.
        ls_currencyamount-currency   = <fs_consumi>-rhcur.
        ls_currencyamount-amt_doccur = <fs_consumi>-hsl.
        APPEND ls_accountgl TO lt_accountgl.
        APPEND ls_currencyamount TO lt_currencyamount.
        CLEAR: ls_accountgl,
               ls_currencyamount.
      ENDLOOP.
*Inizio modifiche Gabriele Giovannangeli 22/05/2026
    WHEN co_rep.
      CLEAR: lv_tabix.
      SORT lt_matstock BY zcount ASCENDING.

      lv_count = lines( lt_matstock ).
      lv_reval = co_clo_d.

      SELECT DISTINCT z~*
      FROM zcds_actclosing AS z
      INNER JOIN @lt_matstock AS l ON z~rbukrs = l~rbukrs
                                 AND z~werks = l~werks
      INTO TABLE @DATA(lt_actclosing).

      " Conversione valute non-standard TCURX per posting REP
      SELECT currkey, currdec
        FROM tcurx
        INTO TABLE @DATA(lt_tcurx_rep).

      LOOP AT lt_matstock ASSIGNING <fs_matstock>.
        READ TABLE lt_actclosing ASSIGNING FIELD-SYMBOL(<fs_actclosing>) WITH KEY rbukrs = <fs_matstock>-rbukrs
                                                                                  werks = <fs_matstock>-werks.
        IF sy-subrc EQ 0.
          CLEAR gs_actclosing.
          IF <fs_matstock>-zcount EQ 1.
            CLEAR ls_documentheader.
            ls_documentheader-bus_act    = 'RFBU'.
            ls_documentheader-username   = sy-uname.
            ls_documentheader-header_txt = 'HEADER_TEXT'.
            ls_documentheader-comp_code  = <fs_matstock>-rbukrs.
            ls_documentheader-doc_date   = <fs_matstock>-bldat.
            ls_documentheader-pstng_date = <fs_matstock>-budat.
            ls_documentheader-fis_period = <fs_matstock>-poper.
            ls_documentheader-fisc_year  = <fs_matstock>-ryear.
            ls_documentheader-doc_type   = <fs_actclosing>-blart.
          ENDIF.
          ls_accountgl-itemno_acc    = <fs_matstock>-zcount.
          ls_accountgl-gl_account    = <fs_matstock>-racct.
          ls_accountgl-item_text     = 'ITEM_TEXT'.
          ls_accountgl-fis_period    = <fs_matstock>-poper.
          ls_accountgl-fisc_year     = <fs_matstock>-ryear.
          ls_accountgl-comp_code     = <fs_matstock>-rbukrs.
          ls_accountgl-plant         = <fs_matstock>-werks.
          ls_accountgl-pstng_date    = <fs_matstock>-budat.
          ls_accountgl-costcenter    = <fs_actclosing>-rcntr.
          ls_accountgl-profit_ctr    = <fs_actclosing>-prctr.
          ls_currencyamount-itemno_acc = <fs_matstock>-zcount.
          ls_currencyamount-currency   = <fs_matstock>-rhcur.
          ls_currencyamount-amt_doccur = <fs_matstock>-dltttval.
          DATA(lv_dec_rep) = 2.
          IF line_exists( lt_tcurx_rep[ currkey = <fs_matstock>-rhcur ] ).
            lv_dec_rep = lt_tcurx_rep[ currkey = <fs_matstock>-rhcur ]-currdec.
          ENDIF.
          IF lv_dec_rep <> 2.
            DATA(lv_fac_rep) = SWITCH decfloat34( lv_dec_rep
              WHEN 0 THEN 100 WHEN 1 THEN 10
              WHEN 3 THEN '0.1' WHEN 4 THEN '0.01' WHEN 5 THEN '0.001'
              ELSE 1 ).
            ls_currencyamount-amt_doccur = ls_currencyamount-amt_doccur * lv_fac_rep.
          ENDIF.

          <fs_matstock>-prctr          = <fs_actclosing>-prctr.
          <fs_matstock>-rcntr          = <fs_actclosing>-rcntr.
          <fs_matstock>-blart          = <fs_actclosing>-blart.
          MOVE-CORRESPONDING <fs_matstock> TO gs_actclosing.
          IF lv_dec_rep <> 2.
            gs_actclosing-dltttval = gs_actclosing-dltttval * lv_fac_rep.
          ENDIF.
          APPEND gs_actclosing TO gt_actclosing.

*          CONCATENATE <fs_matstock>-zcount
*                      <fs_actclosing>-zzline
**                    <fs_acdoca>-zzchannel
*                      <fs_actclosing>-zzseason
**                    <fs_acdoca>-zzsalestyp
**                    <fs_acdoca>-zzmarket
*                      <fs_actclosing>-zzbrand
**                    <fs_acdoca>-paobjnr
*              INTO ls_extension2-valuepart1 RESPECTING BLANKS.

          ls_extension2-valuepart1(10)   = <fs_matstock>-zcount.
          ls_extension2-valuepart1+10(8) = <fs_actclosing>-zzline.
          ls_extension2-valuepart1+18(7) = <fs_actclosing>-zzchannel.
          ls_extension2-valuepart1+25(5) = <fs_actclosing>-zzseason.
          ls_extension2-valuepart1+34(2) = <fs_actclosing>-zzbrand.
          ls_extension2-structure = 'CI_COBL'.
          APPEND ls_extension2 TO lt_extension2.
          APPEND ls_accountgl TO lt_accountgl.
          APPEND ls_currencyamount TO lt_currencyamount.
          CLEAR: ls_accountgl,
                 ls_currencyamount,
                 lv_tabix,
                 ls_extension2.
        ENDIF.
      ENDLOOP.

*Fine modifiche Gabriele Giovannangeli 22/05/2026
    WHEN OTHERS.
      "Do nothing
  ENDCASE.

**************************************************************
* Post data
**************************************************************

* Skip BAPI if no GL lines or all amounts are zero
  IF lt_accountgl[] IS INITIAL.
    RETURN.
  ENDIF.

  DATA(lv_total_amt) = REDUCE decfloat34( INIT sum = CONV decfloat34( 0 )
                                           FOR ls_curr IN lt_currencyamount
                                           NEXT sum += abs( ls_curr-amt_doccur ) ).
  IF lv_total_amt IS INITIAL.
    RETURN.
  ENDIF.


  IF lv_costante = co_cgs OR lv_costante = co_rep.
    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
        EXPORTING
          documentheader = ls_documentheader
        IMPORTING
          obj_type       = lv_obj_type
          obj_key        = lv_obj_key
          obj_sys        = lv_obj_sys
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          extension2     = lt_extension2
          return         = lt_return.
    ELSEIF p_sim = abap_true.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_CHECK'
        EXPORTING
          documentheader = ls_documentheader
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          extension2     = lt_extension2
          return         = lt_return.
    ENDIF.
  ELSE.
    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
        EXPORTING
          documentheader = ls_documentheader
        IMPORTING
          obj_type       = lv_obj_type
          obj_key        = lv_obj_key
          obj_sys        = lv_obj_sys
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          return         = lt_return.
    ELSEIF p_sim = abap_true.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_CHECK'
        EXPORTING
          documentheader = ls_documentheader
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          return         = lt_return.
    ENDIF.
  ENDIF.

* Parallel correctness: detect errors in EVERY BAPI return row.
* Prefer a detailed later row where present; retain row 1 as fallback.
  DATA: lv_bapi_error    TYPE abap_bool,
        ls_bapi_error    TYPE bapiret2,
        ls_commit_return TYPE bapiret2.
  LOOP AT lt_return INTO ls_return WHERE type CA 'EAX'.
    lv_bapi_error = abap_true.
    ls_bapi_error = ls_return.
    IF sy-tabix > 1.
      EXIT.
    ENDIF.
  ENDLOOP.

  IF lv_bapi_error = abap_true.
    gv_ap_bapierr = abap_true.
    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    ENDIF.
    PERFORM prepare_output USING 'E' lv_obj_key ls_bapi_error
      lv_count lv_plant ls_documentheader lv_reval.
  ELSE.
    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        EXPORTING
          wait   = 'X'
        IMPORTING
          return = ls_commit_return.
    ENDIF.
    IF ls_commit_return-type CA 'EAX'.
      gv_ap_bapierr = abap_true.
      PERFORM prepare_output USING 'E' lv_obj_key ls_commit_return
        lv_count lv_plant ls_documentheader lv_reval.
    ELSE.
      PERFORM prepare_output USING 'S' lv_obj_key ls_return
        lv_count lv_plant ls_documentheader lv_reval.
    ENDIF.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Company closing: unchanged calculation and company document grouping.
*& Called once by the controller after all successful plant tasks.
*&---------------------------------------------------------------------*
FORM post_closing.
  DATA: lt_matstock     TYPE tty_matstockpost,
        lt_matstock_rev TYPE tty_matstockpost,
        lt_acdoca       TYPE tty_actfredut_ac,
        lt_consumi      TYPE tty_actfredut_con,
        lt_consumi_rev  TYPE tty_actfredut_con,
        ls_matstock     TYPE ty_matstockpost,
        lv_tabix        TYPE sy-tabix.
*Inizio modifiche Gabriele Giovannangeli 21/05/2026
  REFRESH gt_matactval_cdstot.
*  SELECT DISTINCT *
*    FROM zcds_actfredut_matactval( p_poper = @pa_poper,
*                                   p_ryear = @pa_ryear )
*      WHERE rbukrs IN @so_bukrs
*        AND werks IN @so_werks
*      INTO CORRESPONDING FIELDS OF TABLE @gt_matactval_cdstot.

  SELECT DISTINCT m~*,
                  c~racctmat,
                  c~racctfre,
                  c~racctdut,
                  c~racctmatr,
                  c~racctfrer,
                  c~racctdutr
    FROM zcds_actfredut_matactval( p_poper = @pa_poper,
                                   p_ryear = @pa_ryear ) AS m

    INNER JOIN zcds_actclosing AS c ON c~rbukrs = m~rbukrs
                                    AND c~werks = m~werks
      WHERE m~rbukrs IN @so_bukrs
        AND m~werks IN @so_werks
      INTO CORRESPONDING FIELDS OF TABLE @gt_combined.

  CLEAR:lt_matstock,
   lt_acdoca,
   lt_consumi_rev.

  LOOP AT gt_combined INTO gs_combined
  GROUP BY ( rbukrs = gs_combined-rbukrs ) INTO DATA(ls_group_bukrs).
    lv_tabix = 1.
    LOOP AT GROUP ls_group_bukrs INTO DATA(ls_grp).
      IF ls_grp-totstkvalmp IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = ls_grp-totstkvalmp.
        ls_matstock-racct    = ls_grp-racctmat.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvalfr IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = ls_grp-totstkvalfr.
        ls_matstock-racct    = ls_grp-racctfre.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvaldu IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = ls_grp-totstkvaldu.
        ls_matstock-racct    = ls_grp-racctdut.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvalmp IS NOT INITIAL.
        CLEAR ls_matstock.
        "---------------Valori Negativi------------------------
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = - ls_grp-totstkvalmp.
        ls_matstock-racct    = ls_grp-racctmatr.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvalfr IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = - ls_grp-totstkvalfr.
        ls_matstock-racct    = ls_grp-racctfrer.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvaldu IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = - ls_grp-totstkvaldu.
        ls_matstock-racct    = ls_grp-racctdutr.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      CLEAR ls_matstock.
    ENDLOOP.

    PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_rep.
    CLEAR lt_matstock_rev.
    lt_matstock_rev = VALUE #( FOR lmat IN lt_matstock
                        ( rbukrs    = lmat-rbukrs
                          werks     = lmat-werks
                          ryear     = gv_date_next(4)
                          poper     = gv_date_next+4(2)
                          rhcur     = lmat-rhcur
                          racct     = lmat-racct
                          bldat     = gv_date_next
                          budat     = gv_date_next
                          dltttval  = - lmat-dltttval
                          zcount    = lmat-zcount ) ).
    PERFORM bapi_acc_document USING lt_matstock_rev lt_acdoca lt_consumi co_rep.
    CLEAR: lt_matstock,
           lt_matstock_rev.
  ENDLOOP.
*Fine modifiche Gabriele Giovannangeli 21/05/2026
ENDFORM.
