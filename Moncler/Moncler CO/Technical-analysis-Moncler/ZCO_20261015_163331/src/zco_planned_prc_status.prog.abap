*&---------------------------------------------------------------------*
*& Report ZCO_PLANNED_PRC_STATUS
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zco_planned_prc_status.
INCLUDE zco_planned_prc_status_top.


SELECTION-SCREEN BEGIN OF BLOCK bl WITH FRAME TITLE TEXT-s01.

  PARAMETERS: rb_day   RADIOBUTTON GROUP grp1 DEFAULT 'X',
              rb_month RADIOBUTTON GROUP grp1.
  PARAMETERS pa_svr TYPE rzllitab-applserver MATCHCODE OBJECT zsh_server_group.

  SELECT-OPTIONS: so_plant FOR marc-werks OBLIGATORY.

SELECTION-SCREEN END OF BLOCK bl.


SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-s02.

  PARAMETERS: "fl_log AS CHECKBOX DEFAULT 'X',
              fl_par AS CHECKBOX.

SELECTION-SCREEN END OF BLOCK b2.

START-OF-SELECTION.

  DATA: lv_job_status TYPE mmsta,
        lt_marc       TYPE TABLE OF ztco_mat_status,
        lt_log        TYPE tty_log,
        ls_return     TYPE ztco_plnpricelog.

  lv_job_status = COND #( WHEN rb_day = abap_true THEN 'Z1' ELSE 'Z2' ).


  SELECT marc~matnr, marc~werks, marc~mmsta, mara~zzmodel, mara~zzparte, mara~zzcodcolor
    FROM marc
      INNER JOIN mara ON mara~matnr = marc~matnr
      WHERE mmsta = @lv_job_status
        AND werks IN @so_plant
        INTO CORRESPONDING FIELDS OF TABLE @lt_marc.

  IF sy-subrc <> 0 OR lt_marc IS INITIAL.
    MESSAGE TEXT-e01 TYPE 'A'.
  ELSE.
    IF fl_par = abap_true.
      PERFORM exec_bapi_parallel_grp USING lt_marc
                                     CHANGING lt_log.
    ELSE.
      CALL FUNCTION 'ZFMCO_PLNPRICE_RES_STAT'
        EXPORTING
          iv_daily  = rb_day
        TABLES
          t_rows    = lt_marc.

      APPEND ls_return TO lt_log.
    ENDIF.
*
*    IF fl_log = abap_true.
*      MODIFY ztco_plnpricelog FROM TABLE lt_log.
*    ENDIF.

  ENDIF.

END-OF-SELECTION.

FORM exec_bapi_parallel_grp  USING    pt_rows TYPE tty_material
                             CHANGING pt_log TYPE  tty_log.

  DATA: lt_chunk       TYPE tty_material,
        lv_taskname    TYPE string,
        lv_batch_nr    TYPE i,
        lv_counter     TYPE i,
        ls_chunk       TYPE ty_material,
        lv_total_tasks TYPE i,
        lv_dest_server TYPE rzlli_asvr.
*   Extract parameters for parallelization
  SELECT *
    FROM ztco_param_proc
      WHERE sysid = @sy-sysid
  INTO TABLE @DATA(lt_param).
  DATA(lv_group_name) = VALUE rzlli_apcl( lt_param[ parametro = 'GROUP_NAME' ]-valore OPTIONAL ).
  DATA(lv_lowerbound) = VALUE int4( lt_param[ parametro = 'LOWERBOUND' ]-valore OPTIONAL ).
  DATA(lv_upperbound) = VALUE int4( lt_param[ parametro = 'UPPERBOUND' ]-valore OPTIONAL ).
  DATA(lv_tolerance) = VALUE decfloat16( lt_param[ parametro = 'TOLERANCE' ]-valore   OPTIONAL ).

  IF lv_group_name IS INITIAL OR
     lv_lowerbound IS INITIAL OR
     lv_upperbound IS INITIAL OR
     lv_tolerance IS INITIAL.
    IF sy-batch = abap_true.
      WRITE: TEXT-e02.
      MESSAGE TEXT-e02 TYPE 'E'.
    ENDIF.
  ENDIF.

  PERFORM get_app_server USING pa_svr
                             lv_group_name
                       CHANGING lv_dest_server.
  zcl_md_utilities=>get_parallel_conf( EXPORTING iv_group_name = lv_group_name
                                                 iv_lowerbound = lv_lowerbound
                                                 iv_upperbound = lv_upperbound
                                                 iv_tolerance  = lv_tolerance
                                       IMPORTING es_return     = DATA(ls_return)
                                                 ev_parallel   = DATA(lv_parallel)
                                       ).

  DESCRIBE TABLE pt_rows LINES DATA(lv_lines).
  DATA(lv_chunk_dim) =  lv_lines / lv_parallel.

  SORT pt_rows BY zzmodel zzparte zzcodcolor ASCENDING.
  CLEAR: lv_total_tasks, gv_task_completed.
  LOOP AT pt_rows INTO DATA(ls_rows)
    GROUP BY ( zzmodel = ls_rows-zzmodel
               zzparte = ls_rows-zzparte
               zzcodcolor = ls_rows-zzcodcolor ) INTO DATA(ls_group).
    LOOP AT GROUP ls_group INTO DATA(ls_grp_art).
      CLEAR ls_chunk.
      MOVE-CORRESPONDING ls_grp_art TO ls_chunk.
      APPEND ls_chunk TO lt_chunk.
      lv_counter = lv_counter + 1.
    ENDLOOP.
    IF lv_counter >= lv_chunk_dim. "dimensione batch
      APPEND INITIAL LINE TO pt_log ASSIGNING FIELD-SYMBOL(<lfs_log>).
      lv_batch_nr = lv_batch_nr + 1.
      lv_taskname = |TASK_{ lv_batch_nr }|.
      lv_total_tasks += 1.
      CALL FUNCTION 'ZFMCO_PLNPRICE_RES_STAT'
        STARTING NEW TASK lv_taskname
        DESTINATION IN GROUP lv_dest_server
        PERFORMING end_of_task ON END OF TASK
        EXPORTING
          iv_daily     = rb_day
        TABLES
          t_rows       = lt_chunk.
      CLEAR lt_chunk.
      lv_counter = 0.
    ENDIF.
  ENDLOOP.

* ultimo batch se rimasto qualcosa
  IF lt_chunk IS NOT INITIAL.
    lv_taskname = |TASK_LAST|.
    lv_total_tasks += 1.
    CALL FUNCTION 'ZFMCO_PLNPRICE_RES_STAT'
      STARTING NEW TASK lv_taskname
      DESTINATION IN GROUP lv_dest_server
      PERFORMING end_of_task ON END OF TASK
      EXPORTING
        iv_daily = rb_day
      TABLES
        t_rows   = lt_chunk.
    CLEAR lt_chunk.
    lv_counter = 0.
  ENDIF.
  WRITE: / 'Running Task:', lv_total_tasks.
  WRITE: / 'Time   :', |{ sy-datum } - { sy-timlo }|.
  WAIT UNTIL gv_task_completed = lv_total_tasks.
  MESSAGE TEXT-s03 TYPE 'S' DISPLAY LIKE 'W'.
  IF sy-batch = abap_true.
    WRITE: / 'Task completed   :', gv_task_completed.
    WRITE: / 'Time   :', |{ sy-datum } - { sy-timlo }|.
  ENDIF.
ENDFORM.

FORM end_of_task CHANGING pt_task.

  gv_task_completed += 1.

ENDFORM.


FORM get_app_server
  USING    pa_svr        TYPE rzllitab-applserver
           lv_group_name TYPE rzllitab-applserver
  CHANGING lv_dest_server TYPE rzllitab-applserver.

  DATA: lv_svr TYPE rzllitab.

  IF pa_svr IS INITIAL.
    lv_dest_server = lv_group_name.
    IF lv_dest_server IS INITIAL.
      PERFORM error_message.
    ENDIF.
  ELSE.
    SELECT SINGLE *
      FROM rzllitab
      WHERE classname = @pa_svr
      INTO @lv_svr.

    IF sy-subrc <> 0.
      PERFORM error_message.
    ELSE.
      lv_dest_server = pa_svr.
    ENDIF.
  ENDIF.

ENDFORM.


FORM error_message.
  WRITE: / 'app. server not found'.
  MESSAGE 'App. server not found' TYPE 'E'.
ENDFORM.
