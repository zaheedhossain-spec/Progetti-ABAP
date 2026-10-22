*&---------------------------------------------------------------------*
*& Report Z_NEGSTOCK_REPORT (Optimized — Parallel by Plant)
*&---------------------------------------------------------------------*
*& PWC-DDB 02.09.2026
*& Optimized: parallelizzazione per WERKS (estrazione + BAPI)
*& Cambio: pa_bukrs → SELECT-OPTIONS so_bukrs
*& Fix: eliminata logica MATACTVAL, sostituita con MBEW + MBEWH
*&---------------------------------------------------------------------*
REPORT zco_negstock_parallel.

INCLUDE z_negstock_report_top.

*======================================================================*
* INCLUDE TOP — UPDATED SECTION
*======================================================================*
*& The following declarations must be ADDED to z_negstock_report_top
*& (or replace the existing TOP include with the content below).
*&---------------------------------------------------------------------*
*& ADD to z_negstock_report_top:
*&
*& DATA: gv_free_tasks TYPE i.
*&
*& RANGES: gr_bklas_incl FOR mbew-bklas,
*&         gr_bwkey_excl FOR mbew-bwkey
*&
*& (keep all existing TYPES and DATA as-is)
*&---------------------------------------------------------------------*

*======================================================================*
* SELECTION-SCREEN
*======================================================================*
SELECTION-SCREEN BEGIN OF BLOCK bl1 WITH FRAME TITLE TEXT-s01.
  SELECT-OPTIONS: so_bukrs FOR t001k-bukrs NO INTERVALS.
  SELECT-OPTIONS: so_matnr FOR mara-matnr.
  PARAMETERS: pa_year  TYPE mbewh-lfgja DEFAULT sy-datum(4) OBLIGATORY,
              pa_monat TYPE mbewh-lfmon DEFAULT sy-datum+4(2) OBLIGATORY.
SELECTION-SCREEN END OF BLOCK bl1.
SELECTION-SCREEN BEGIN OF BLOCK bl2 WITH FRAME TITLE TEXT-s02.
  PARAMETERS: rb_rep  RADIOBUTTON GROUP grp1 USER-COMMAND fil,
              rb_adj  RADIOBUTTON GROUP grp1 DEFAULT 'X' ,
              fl_test TYPE xfeld AS CHECKBOX DEFAULT 'X' MODIF ID sim USER-COMMAND uc2,
              rb_log  RADIOBUTTON GROUP grp1.
  PARAMETERS: pa_vari TYPE slis_vari MODIF ID ly.

SELECTION-SCREEN END OF BLOCK bl2.
SELECTION-SCREEN BEGIN OF BLOCK bl3 WITH FRAME TITLE TEXT-s05.
  PARAMETERS: "pa_srvgr TYPE rzllitab-applserver MATCHCODE OBJECT zsh_server_group,
    pa_group TYPE rzlli_apcl,
    pa_lower TYPE i DEFAULT 15,
    pa_upper TYPE i DEFAULT 15,
    pa_tol   TYPE decfloat16 DEFAULT '100'.
SELECTION-SCREEN END OF BLOCK bl3.
SELECTION-SCREEN BEGIN OF BLOCK bl4 WITH FRAME TITLE TEXT-s04.
  SELECTION-SCREEN COMMENT /1(75) gc_set1.
  SELECTION-SCREEN COMMENT /1(75) gc_set2.
SELECTION-SCREEN END OF BLOCK bl4.

INITIALIZATION.
  gc_set1 = TEXT-l01.
  gc_set2 = TEXT-l02.


**** Per variante DEFAULT *******
  IF gv_default_loaded = abap_false
     AND sy-batch IS INITIAL.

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
**************************************************

AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_year.
  PERFORM f4_year.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_monat.
  PERFORM f4_monat.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_vari.
  DATA: ls_layout_key TYPE salv_s_layout_key,
        ls_layout     TYPE salv_s_layout_info.

  ls_layout_key-report = sy-repid.

  ls_layout = cl_salv_layout_service=>f4_layouts(
    EXPORTING
      s_key    = ls_layout_key
      restrict = if_salv_c_layout=>restrict_none
 ).

  pa_vari = ls_layout-layout.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.

**Begin of Mod. A.Scotti 28.09.2026 ***
* Hide Negative Stock List radio button
    IF screen-name = 'RB_REP'.
      screen-active = 0.
      MODIFY SCREEN.
      CONTINUE.
    ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***

    IF screen-group1 = 'LY'.
      IF rb_log IS INITIAL.
        screen-active = 0.
      ELSE.
        screen-active = 1.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.

    IF screen-group1 = 'SIM'.
      IF rb_adj = 'X'.
        screen-active = 1.
      ELSE.
        screen-active = 0.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

START-OF-SELECTION.

  DATA lv_batch TYPE xfeld.

*----------------------------------------------------------------------*
* Authorization Check — loop over all selected BUKRS
*----------------------------------------------------------------------*
  LOOP AT so_bukrs ASSIGNING FIELD-SYMBOL(<fs_auth_bukrs>).
    DATA lv_bukrs_auth TYPE bukrs.
    lv_bukrs_auth = <fs_auth_bukrs>-low.

    AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
      ID 'ACTVT' FIELD '03'
      ID 'BUKRS' FIELD lv_bukrs_auth.

    IF sy-subrc <> 0.
      MESSAGE 'You are not authorized to display this BUKRS' TYPE 'E'.
      IF sy-batch = abap_true.
        WRITE: / 'You are not authorized to display this BUKRS'.
        EXIT.
      ENDIF.
    ENDIF.
  ENDLOOP.

  PERFORM check_selection_screen.

  PERFORM set_extraction USING    'ZCO_NGSTK_BKLASINCL'
                                  'ZCO_NGSTK_PLANTEXCL'.

*----------------------------------------------------------------------*
* MARV check — validate period for each selected BUKRS
*----------------------------------------------------------------------*

*** Il radio button "View Result"
*** non deve avere il messaggio di errore sui periodi.  *Mod A.Scotti 28.09.2026

  IF rb_log IS INITIAL.

    LOOP AT so_bukrs ASSIGNING FIELD-SYMBOL(<fs_marv_bukrs>).
      SELECT SINGLE *
        FROM marv
        INTO @DATA(ls_marv_chk)
        WHERE bukrs = @<fs_marv_bukrs>-low.

      IF sy-subrc = 0.
        IF pa_year = ls_marv_chk-lfgja AND pa_monat = ls_marv_chk-lfmon.
        ELSEIF pa_year = ls_marv_chk-vmgja AND pa_monat = ls_marv_chk-vmmon.
        ELSE.
          MESSAGE TEXT-e10 TYPE 'S' DISPLAY LIKE 'E'.
          LEAVE LIST-PROCESSING.
        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDIF.

*----------------------------------------------------------------------*
* Determine plants for selected BUKRS
*----------------------------------------------------------------------*
  DATA: BEGIN OF ls_plant,
          werks TYPE werks_d,
          bukrs TYPE bukrs,
        END OF ls_plant,
        lt_plants LIKE TABLE OF ls_plant.

  SELECT DISTINCT t~werks, k~bukrs
    FROM t001w AS t
    INNER JOIN t001k AS k ON k~bwkey = t~werks
    INTO TABLE @lt_plants
    WHERE k~bukrs IN @so_bukrs
      AND t~werks NOT IN @gr_bwkey_excl.

  IF lt_plants IS INITIAL.
    MESSAGE 'No plants found for selected company codes' TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

*---------------------------------------------------------------------*
* Execution Mode: Report (Display Only) — Foreground, serial
*---------------------------------------------------------------------*
  IF rb_rep IS NOT INITIAL.

    gv_adj = abap_false.

    PERFORM get_data_mpc USING gv_adj.

    IF gt_neg IS INITIAL.
      MESSAGE TEXT-e04 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ELSE.
      IF sy-batch = abap_false.
        PERFORM output USING gv_adj.
      ENDIF.
    ENDIF.

*---------------------------------------------------------------------*
* Execution Mode: Adjustment Posting — Parallel by plant
*---------------------------------------------------------------------*
  ELSEIF rb_adj IS NOT INITIAL.

    PERFORM clear_log_testmode.

    DATA: lv_answer(1).

    IF lines( gt_neg ) > 500 AND sy-batch <> abap_true.
      CALL FUNCTION 'POPUP_DISPLAY_MESSAGE'
        EXPORTING
          titel = 'ATTENTION!'
          msgid = 'ZMDENSEMBLE_ODATA'
          msgty = 'E'
          msgno = 024.
      LEAVE LIST-PROCESSING.
    ENDIF.

    gv_adj = abap_true.

    PERFORM run_parallel USING lt_plants.

    IF sy-batch = abap_false.
      PERFORM output USING gv_adj.
    ELSE.
      DATA(lv_msg) = |{ TEXT-s03 }|.
      WRITE: / lv_msg.
    ENDIF.

*---------------------------------------------------------------------*
* Execution Mode: Log Display — Foreground, serial
*---------------------------------------------------------------------*
  ELSEIF rb_log IS NOT INITIAL.
    PERFORM display_negstock_log.
  ENDIF.

END-OF-SELECTION.


*&---------------------------------------------------------------------*
*& Form run_parallel
*&---------------------------------------------------------------------*
*& Orchestrates parallel execution per plant
*&---------------------------------------------------------------------*
FORM run_parallel USING pt_plants LIKE lt_plants.

  DATA lv_dest_server TYPE rzllitab-applserver.

  "==============================
  " Parallel config (pattern REPORTESEMPIO, params from screen)
  "==============================
  IF pa_group IS INITIAL OR
     pa_lower IS INITIAL OR
     pa_upper IS INITIAL OR
     pa_tol   IS INITIAL.
    MESSAGE 'Parallel processing parameters missing' TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

  PERFORM get_app_server USING ''
                               pa_group
                         CHANGING lv_dest_server.

  zcl_md_utilities=>get_parallel_conf(
    EXPORTING
      iv_group_name = pa_group
      iv_lowerbound = pa_lower
      iv_upperbound = pa_upper
      iv_tolerance  = pa_tol
    IMPORTING
      es_return     = DATA(ls_return)
      ev_parallel   = DATA(lv_parallel)
  ).

  IF ls_return-type = 'E'.
    MESSAGE ls_return-message TYPE 'E'.
  ENDIF.

  gv_free_tasks = lv_parallel.
  DATA(lv_total_tasks) = lv_parallel.

  DATA(lv_plant_count) = lines( pt_plants ).
  DATA lv_batch_nr TYPE i.

  WRITE: / |Plants to process: { lv_plant_count }|.
  WRITE: / |Max parallel tasks: { lv_parallel }|.

  "==============================
  " Launch one task per plant
  "==============================
  LOOP AT pt_plants INTO DATA(ls_pl).

    PERFORM start_negstock_task USING ls_pl-werks
                                      ls_pl-bukrs
                                      lv_dest_server
                                CHANGING lv_batch_nr.
  ENDLOOP.

  "==============================
  " Wait for all tasks to complete
  "==============================
  WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_free_tasks = lv_total_tasks.

  SORT gt_salv_adj BY plant_neg material_neg pos ASCENDING.

  IF sy-batch = abap_true.
    WRITE: / |Parallel processing complete - Tasks: { gv_free_tasks }/{ lv_total_tasks }|.
    WRITE: / |Plants processed: { lv_plant_count }|.
  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form start_negstock_task
*&---------------------------------------------------------------------*
FORM start_negstock_task USING iv_werks      TYPE werks_d
                               iv_bukrs      TYPE bukrs
                               iv_dest       TYPE rzllitab-applserver
                         CHANGING cv_batch_nr TYPE i.

  cv_batch_nr += 1.
  DATA(lv_taskname) = |NEGSTK_{ cv_batch_nr }|.
  DATA lv_test TYPE xfeld.
  lv_test = fl_test.

  DATA: lt_result_negstock TYPE TABLE OF zco_negstock,
        lt_result_neg      TYPE TABLE OF znegstock_par_result.

*--- Wait for a free slot ---
  WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_free_tasks > 0.
  gv_free_tasks -= 1.

  CALL FUNCTION 'ZFMCO_NEGSTOCK'
    STARTING NEW TASK lv_taskname
    DESTINATION IN GROUP iv_dest
    PERFORMING end_of_task ON END OF TASK
    EXPORTING
      iv_werks           = iv_werks
      iv_bukrs           = iv_bukrs
      iv_year            = pa_year
      iv_monat           = pa_monat
      iv_adj             = abap_true
      iv_test            = lv_test
    TABLES
      it_matnr           = so_matnr
      it_bklas_incl      = gr_bklas_incl
      it_bwkey_excl      = gr_bwkey_excl
      et_result_negstock = lt_result_negstock
      et_result_neg      = lt_result_neg.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form end_of_task
*&---------------------------------------------------------------------*
*& Callback: receives results from parallel FM
*&---------------------------------------------------------------------*
FORM end_of_task USING p_taskname.

  DATA: lt_result_negstock TYPE TABLE OF zco_negstock,
        lt_result_neg      TYPE TABLE OF znegstock_par_result.

  RECEIVE RESULTS FROM FUNCTION 'zfmco_negstock'
    TABLES
      et_result_negstock = lt_result_negstock
      et_result_neg      = lt_result_neg
    EXCEPTIONS
       communication_failure = 1
       system_failure        = 2
       resource_failure      = 3.

  IF sy-subrc = 0.
    APPEND LINES OF lt_result_negstock TO gt_salv_adj.

    LOOP AT lt_result_neg ASSIGNING FIELD-SYMBOL(<fs_neg>).
      APPEND INITIAL LINE TO gt_neg ASSIGNING FIELD-SYMBOL(<fs_target>).
      MOVE-CORRESPONDING <fs_neg> TO <fs_target>.
    ENDLOOP.
  ELSE.
    WRITE: / |Task { p_taskname } failed with sy-subrc = { sy-subrc }|.
  ENDIF.

  gv_free_tasks += 1.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form get_app_server
*&---------------------------------------------------------------------*
FORM get_app_server
  USING    pv_svr         TYPE rzllitab-applserver
           pv_group_name  TYPE rzlli_apcl
  CHANGING pv_dest_server TYPE rzllitab-applserver.

  DATA: lv_svr TYPE rzllitab.

  IF pv_svr IS INITIAL.
    pv_dest_server = pv_group_name.
    IF pv_dest_server IS INITIAL.
      WRITE: / 'App. server not found'.
      MESSAGE 'App. server not found' TYPE 'E'.
    ENDIF.
  ELSE.
    SELECT SINGLE *
      FROM rzllitab
      WHERE classname = @pv_svr
      INTO @lv_svr.

    IF sy-subrc <> 0.
      WRITE: / 'App. server not found'.
      MESSAGE 'App. server not found' TYPE 'E'.
    ELSE.
      pv_dest_server = pv_svr.
    ENDIF.
  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form f4_year
*&---------------------------------------------------------------------*
FORM f4_year.

  DATA: lt_return TYPE TABLE OF ddshretval.

  SELECT DISTINCT lfgja
    FROM mbewh
      INTO TABLE @DATA(lt_values).
  SORT lt_values BY lfgja ASCENDING.
  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield        = 'PLANT'
      dynpprog        = sy-repid
      dynpnr          = sy-dynnr
      dynprofield     = 'SO_BWKEY-LOW'
      value_org       = 'S'
    TABLES
      value_tab       = lt_values
      return_tab      = lt_return
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form f4_monat
*&---------------------------------------------------------------------*
FORM f4_monat.

  DATA: lt_return TYPE TABLE OF ddshretval.

  SELECT DISTINCT lfmon
    FROM mbewh
      INTO TABLE @DATA(lt_values).
  SORT lt_values BY lfmon ASCENDING.
  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield        = 'PLANT'
      dynpprog        = sy-repid
      dynpnr          = sy-dynnr
      dynprofield     = 'SO_BWKEY-LOW'
      value_org       = 'S'
    TABLES
      value_tab       = lt_values
      return_tab      = lt_return
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_data_mpc
*&---------------------------------------------------------------------*
*& Serial extraction for REP mode — loops over selected BUKRS
*& Identical logic to original z_negstock get_data_mpc
*&---------------------------------------------------------------------*
FORM get_data_mpc USING pv_adj TYPE c.

  DATA: lv_qty_par TYPE menge_d,
        lt_mbew    TYPE tty_cds_stock,
        ls_neg_adj TYPE zcds_neg_stock_st_mbew.

  LOOP AT so_bukrs ASSIGNING FIELD-SYMBOL(<fs_bukrs>).
    DATA(lv_bukrs) = <fs_bukrs>-low.


**Begin of Mod. A.Scotti 24.09.2026 ***
* Determinazione del periodo corrente tramite MARV
    SELECT SINGLE lfgja,
                  lfmon
      FROM marv
      WHERE bukrs = @lv_bukrs
      INTO @DATA(ls_marv).

    DATA(lv_current_period) = xsdbool(
        pa_year = ls_marv-lfgja
    AND pa_monat = ls_marv-lfmon ).
**End of Mod. A.Scotti 24.09.2026 ***

**Begin of Mod. A.Scotti 24.09.2026 ***
*IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
    IF lv_current_period = abap_false.
* End of Mod. A.Scotti 24.09.2026 ***
      SELECT *
        FROM zcds_neg_stock( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @lv_bukrs )
          INTO TABLE @DATA(lt_mbewh)
          WHERE quantity <> 0
            AND matnr IN @so_matnr
            AND bwkey NOT IN @gr_bwkey_excl
            AND bklas IN @gr_bklas_incl.
    ELSE.
      SELECT *
        FROM zcds_neg_stock_st( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @lv_bukrs )
         INTO TABLE @lt_mbewh
         WHERE matnr IN @so_matnr
           AND bwkey NOT IN @gr_bwkey_excl
           AND bklas IN @gr_bklas_incl.

      SELECT *
        FROM zcds_neg_stock_curr( p_bukrs = @lv_bukrs )
          INTO TABLE @DATA(lt_mbew_init)
          WHERE quantity <> 0
            AND matnr IN @so_matnr
            AND bwkey NOT IN @gr_bwkey_excl
            AND bklas IN @gr_bklas_incl.

      DATA lt_matnr_init TYPE RANGE OF matnr.
      lt_matnr_init = VALUE #( FOR ls_m IN lt_mbewh
                               ( sign = 'I' option = 'EQ' low = ls_m-matnr ) ).
      IF lt_matnr_init IS NOT INITIAL.
        DELETE lt_mbew_init WHERE matnr IN lt_matnr_init.
      ENDIF.

      lt_mbewh = VALUE #( BASE lt_mbewh FOR ls_row IN lt_mbew_init
                          ( CORRESPONDING #( ls_row ) ) ).
    ENDIF.

    LOOP AT lt_mbewh ASSIGNING FIELD-SYMBOL(<fs_mbewh>).
      IF <fs_mbewh>-quantity < 0.
        IF pv_adj = abap_false.
          MOVE-CORRESPONDING <fs_mbewh> TO gs_neg.
          APPEND gs_neg TO gt_neg.
          CLEAR gs_neg.
        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form check_selection_screen
*&---------------------------------------------------------------------*
FORM check_selection_screen.

  IF rb_log IS INITIAL AND so_bukrs IS INITIAL.
    MESSAGE TEXT-e01 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

  IF pa_year IS INITIAL.
    MESSAGE TEXT-e05 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

  IF pa_monat IS INITIAL.
    MESSAGE TEXT-e06 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form output
*&---------------------------------------------------------------------*
FORM output USING pv_adj TYPE c.
  DATA: lo_alv TYPE REF TO cl_salv_table.

  IF pv_adj = abap_false.

    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = lo_alv
      CHANGING
        t_table      = gt_neg ).

  ELSE.

    SORT gt_salv_adj BY plant_neg material_neg pos ASCENDING.

    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = lo_alv
      CHANGING
        t_table      = gt_salv_adj ).

  ENDIF.

  lo_alv->get_display_settings( )->set_list_header( 'Negative Stock' ).
  lo_alv->get_display_settings( )->set_striped_pattern( abap_true ).

  lo_alv->set_screen_status(
    pfstatus = 'ZSTATUS'
    report   = sy-repid ).

  lo_alv->get_columns( )->set_optimize( ).
  DATA(lo_columns) = lo_alv->get_columns( ).
  PERFORM column_order CHANGING lo_columns.
  PERFORM set_technical_columns CHANGING lo_columns.

  DATA: lo_column    TYPE REF TO cl_salv_column_table,
        ls_color     TYPE lvc_s_colo,
        lv_col_red   TYPE lvc_fname,
        lv_col_green TYPE lvc_fname.

  IF pv_adj = abap_false.
    lv_col_red   = 'MATNR'.
    lv_col_green = 'MATNR_DE'.
  ELSE.
    lv_col_red   = 'MATERIAL_NEG'.
    lv_col_green = 'MATERIAL_POS'.
  ENDIF.

  TRY.
      lo_column ?= lo_columns->get_column( lv_col_red ).
      ls_color = VALUE #( col = 6 int = 1 inv = 0 ).
      lo_column->set_color( ls_color ).
    CATCH cx_salv_not_found.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( lv_col_green ).
      ls_color = VALUE #( col = 5 int = 1 inv = 0 ).
      lo_column->set_color( ls_color ).
    CATCH cx_salv_not_found.
  ENDTRY.

  lo_alv->get_functions( )->set_all( abap_true ).
  DATA(lo_layout) = lo_alv->get_layout( ).
  lo_layout->set_key( VALUE salv_s_layout_key( report = sy-repid ) ).
  lo_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).

  lo_alv->display( ).

ENDFORM.

*&---------------------------------------------------------------------*
*& Form set_extraction
*&---------------------------------------------------------------------*
FORM set_extraction  USING lv_set_bklas_incl
                           lv_set_bwkey_excl.
  FREE: gr_bklas_incl,
           gr_bwkey_excl.

  SELECT valsign, valoption, valfrom, valto
   FROM setleaf
   WHERE setname = @lv_set_bklas_incl
    INTO TABLE @gr_bklas_incl.

  SELECT valsign, valoption, valfrom, valto
   FROM setleaf
   WHERE setname = @lv_set_bwkey_excl
    INTO TABLE @gr_bwkey_excl.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form clear_log_testmode
*&---------------------------------------------------------------------*
FORM clear_log_testmode.

  DELETE FROM zco_negstock
   WHERE ztest_mode = @fl_test
     AND bukrs      IN @so_bukrs
     AND lfmon      = @pa_monat
     AND lfgja      = @pa_year.
  COMMIT WORK AND WAIT.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form display_negstock_log
*&---------------------------------------------------------------------*
FORM display_negstock_log.

  DATA: lt_negstock TYPE TABLE OF zco_negstock,
        lo_alv      TYPE REF TO cl_salv_table.

  IF so_bukrs IS INITIAL.
    SELECT *
      FROM zco_negstock
        INTO TABLE @lt_negstock
          WHERE lfgja = @pa_year
            AND lfmon = @pa_monat
            AND material_neg IN @so_matnr.
  ELSE.
    SELECT *
      FROM zco_negstock
        INTO TABLE @lt_negstock
          WHERE bukrs IN @so_bukrs
            AND lfgja = @pa_year
            AND lfmon = @pa_monat
            AND material_neg IN @so_matnr.
  ENDIF.

  IF lt_negstock IS INITIAL.
    MESSAGE 'No records found in ZCO_NEGSTOCK' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  cl_salv_table=>factory(
    IMPORTING
      r_salv_table = lo_alv
    CHANGING
      t_table      = lt_negstock ).

  lo_alv->get_display_settings( )->set_list_header( 'Negative Stock Log' ).
  lo_alv->get_display_settings( )->set_striped_pattern( abap_true ).
  lo_alv->get_columns( )->set_optimize( ).

  DATA(lo_columns) = lo_alv->get_columns( ).
  TRY.
      DATA(lo_col_mandt) = lo_columns->get_column( 'MANDT' ).
      lo_col_mandt->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  lo_alv->get_functions( )->set_all( abap_true ).

  DATA(lo_layout) = lo_alv->get_layout( ).
  lo_layout->set_key( VALUE salv_s_layout_key( report = sy-repid ) ).
  lo_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
  IF pa_vari IS NOT INITIAL.
    lo_layout->set_initial_layout( pa_vari ).
  ENDIF.

  lo_alv->display( ).

ENDFORM.

*&---------------------------------------------------------------------*
*& Form set_technical_columns
*&---------------------------------------------------------------------*
FORM set_technical_columns USING ir_columns TYPE REF TO cl_salv_columns_table.

  DATA lr_column TYPE REF TO cl_salv_column.

  TRY.
      lr_column = ir_columns->get_column( 'MANDT' ).
      lr_column->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.                            "#EC NO_HANDLER
  ENDTRY.
  IF fl_test = abap_true.
    TRY.
        lr_column = ir_columns->get_column( 'MBLNR' ).
        lr_column->set_technical( if_salv_c_bool_sap=>true ).
      CATCH cx_salv_not_found.                          "#EC NO_HANDLER
    ENDTRY.
  ENDIF.

  TRY.
      lr_column = ir_columns->get_column( 'PSTNG_DATE' ).
      lr_column->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.                            "#EC NO_HANDLER
  ENDTRY.

  TRY.
      lr_column = ir_columns->get_column( 'INIT_STOCK' ).
      lr_column->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.                            "#EC NO_HANDLER
  ENDTRY.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form column_order
*&---------------------------------------------------------------------*
FORM column_order CHANGING lo_columns TYPE REF TO cl_salv_columns_table.

  DATA lo_column TYPE REF TO cl_salv_column.
  IF rb_adj = abap_true.
    TRY.

        lo_columns->set_column_position( columnname = 'ZTEST_MODE'       position = 1 ).
        lo_columns->set_column_position( columnname = 'BUKRS'            position = 2 ).
        lo_columns->set_column_position( columnname = 'PLANT_NEG'        position = 3 ).
        lo_columns->set_column_position( columnname = 'LFGJA'            position = 4 ).
        lo_columns->set_column_position( columnname = 'LFMON'            position = 5 ).
        lo_columns->set_column_position( columnname = 'PSTNG_DATE'       position = 6 ).
        lo_columns->set_column_position( columnname = 'DOC_DATE'         position = 7 ).
        lo_columns->set_column_position( columnname = 'MOVE_TYPE'        position = 8 ).
        lo_columns->set_column_position( columnname = 'MATERIAL_NEG'     position = 9 ).
        lo_columns->set_column_position( columnname = 'MBLNR'            position = 10 ).
        lo_columns->set_column_position( columnname = 'POS'              position = 11 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_NEG_I'   position = 12 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_NEG_PAR' position = 13 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_NEG_RES' position = 14 ).
        lo_columns->set_column_position( columnname = 'STDPRICE_NEG'     position = 15 ).
        lo_columns->set_column_position( columnname = 'TOT_PRICE_NEG'    position = 16 ).
        lo_columns->set_column_position( columnname = 'MATERIAL_POS'     position = 17 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_POS_AV'  position = 19 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_POS_MOV' position = 20 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_POS_RES' position = 21 ).
        lo_columns->set_column_position( columnname = 'STDPRICE_POS'     position = 22 ).
        lo_columns->set_column_position( columnname = 'TOT_PRICE_POS'    position = 23 ).
        lo_columns->set_column_position( columnname = 'COSTCENTER'       position = 24 ).
        lo_columns->set_column_position( columnname = 'DELTA_TOT'        position = 25 ).
        lo_columns->set_column_position( columnname = 'MOVE_STLOC'       position = 26 ).
        lo_columns->set_column_position( columnname = 'MBLNR_INIT'       position = 27 ).
        lo_columns->set_column_position( columnname = 'INIT_STOCK'       position = 28 ).

      CATCH cx_salv_not_found INTO DATA(lx_not_found).
        MESSAGE lx_not_found->get_text( ) TYPE 'W'.
    ENDTRY.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form check_timestamp (preserved — not called from main flow)
*&---------------------------------------------------------------------*
FORM check_timestamp USING iv_bukrs TYPE t001-bukrs.
  DATA: lv_tzone         TYPE tznzone,
        lv_utc_ts        TYPE timestampl,
        lv_loc_ts        TYPE timestampl,
        lv_time          TYPE t,
        lv_time_jobstart TYPE t,
        lv_time_jobend   TYPE t,
        lv_date          TYPE d,
        lv_msg           TYPE string.
  lv_time_jobstart = 000000.
  lv_time_jobend = 040000.
  SELECT SINGLE adrc~time_zone
    INTO @lv_tzone
    FROM adrc
    INNER JOIN t001 AS t ON t~adrnr = adrc~addrnumber
    WHERE t~bukrs = @iv_bukrs.
  IF sy-subrc = 0.
    GET TIME STAMP FIELD lv_utc_ts.

    CONVERT TIME STAMP lv_utc_ts
      TIME ZONE lv_tzone
      INTO DATE lv_date TIME lv_time.

    IF NOT lv_time BETWEEN lv_time_jobstart AND lv_time_jobend.
      lv_msg = TEXT-e09.
      WRITE: / lv_msg.
      MESSAGE 'Non sei autorizzato a visualizzare questo BUKRS' TYPE 'E'.
    ENDIF.

  ENDIF.
ENDFORM.
