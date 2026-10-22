CLASS zcl_afc_query DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    CONSTANTS:
      c_mode_sync  TYPE char5 VALUE 'SYNC',
      c_mode_async TYPE char5 VALUE 'ASYNC'.

    TYPES:
      BEGIN OF ty_param,
        name  TYPE char30,
        value TYPE char255,
      END OF ty_param,
      tt_params TYPE STANDARD TABLE OF ty_param WITH KEY name.

    TYPES:
      BEGIN OF ty_result,
        query_id    TYPE char30,
        run_id      TYPE sysuuid_x16,
        success     TYPE abap_bool,
        esito       TYPE char10,
        row_count   TYPE i,
        message     TYPE string,
        duration_ms TYPE i,
      END OF ty_result.

    CLASS-METHODS execute
      IMPORTING
        VALUE(iv_query_id) TYPE char30
        VALUE(it_params)   TYPE tt_params OPTIONAL
        VALUE(iv_mode)     TYPE char5 DEFAULT 'SYNC'
        VALUE(iv_step_key) TYPE zafc_de_stepid OPTIONAL
      RETURNING
        VALUE(rs_result) TYPE ty_result.

    CLASS-METHODS check_result
      IMPORTING
        VALUE(iv_query_id) TYPE char30
        VALUE(iv_step_key) TYPE zafc_de_stepid
      RETURNING
        VALUE(rs_result) TYPE ty_result.

  PRIVATE SECTION.

    CLASS-METHODS read_sql
      IMPORTING
        VALUE(iv_query_id)      TYPE char30
        VALUE(iv_provider_type) TYPE char4
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS read_sql_from_table
      IMPORTING
        VALUE(iv_query_id) TYPE char30
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS read_sql_from_so10
      IMPORTING
        VALUE(iv_query_id) TYPE char30
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS load_defaults
      IMPORTING
        VALUE(iv_query_id) TYPE char30
      RETURNING
        VALUE(rt_params) TYPE tt_params.

    CLASS-METHODS merge_params
      IMPORTING
        VALUE(it_defaults) TYPE tt_params
        VALUE(it_runtime)  TYPE tt_params
      RETURNING
        VALUE(rt_merged) TYPE tt_params.

    CLASS-METHODS substitute
      IMPORTING
        VALUE(iv_sql)    TYPE string
        VALUE(it_params) TYPE tt_params
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS resolve_computed
      IMPORTING
        VALUE(iv_logic)  TYPE char50
        VALUE(it_params) TYPE tt_params
      RETURNING
        VALUE(rv_value) TYPE char255.

    CLASS-METHODS exec_sql
      IMPORTING
        VALUE(iv_sql) TYPE string
      EXPORTING
        VALUE(ev_row_count) TYPE i
      RETURNING
        VALUE(rs_result) TYPE ty_result.

    CLASS-METHODS determine_esito
      IMPORTING
        VALUE(iv_success)   TYPE abap_bool
        VALUE(iv_row_count) TYPE i
      RETURNING
        VALUE(rv_esito) TYPE char10.

    CLASS-METHODS submit_as_job
      IMPORTING
        VALUE(iv_query_id) TYPE char30
        VALUE(it_params)   TYPE tt_params
        VALUE(iv_run_id)   TYPE sysuuid_x16
      RETURNING
        VALUE(rv_success) TYPE abap_bool.

    CLASS-METHODS persist_result
      IMPORTING
        VALUE(is_result)   TYPE ty_result
        VALUE(iv_sql)      TYPE string
        VALUE(iv_step_key) TYPE zafc_de_stepid OPTIONAL.

    CLASS-METHODS log_to_bal
      IMPORTING
        VALUE(is_result) TYPE ty_result
        VALUE(iv_sql)    TYPE string.

ENDCLASS.



CLASS zcl_afc_query IMPLEMENTATION.

  METHOD execute.

    DATA: lv_provider_type TYPE char4.

    CLEAR rs_result.
    rs_result-query_id = iv_query_id.

    " Genera UUID
    TRY.
        rs_result-run_id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
    ENDTRY.

    " === ASYNC: controlla se esiste già un risultato ===
    IF iv_mode = c_mode_async.
      DATA(ls_existing) = check_result( iv_query_id = iv_query_id
                                         iv_step_key = iv_step_key ).
      IF ls_existing-esito = 'RUNNING'.
        rs_result = ls_existing.
        RETURN.
      ELSEIF ls_existing-esito IS NOT INITIAL AND ls_existing-esito <> 'RUNNING'.
        rs_result = ls_existing.
        RETURN.
      ENDIF.

      " Nessun risultato → lancia job
      persist_result( is_result = VALUE #( query_id = iv_query_id
                                            run_id   = rs_result-run_id
                                            esito    = 'RUNNING' )
                      iv_sql = ''
                      iv_step_key = iv_step_key ).

      rv_success = submit_as_job( iv_query_id = iv_query_id
                                   it_params   = it_params
                                   iv_run_id   = rs_result-run_id ).

      rs_result-esito = 'SUBMITTED'.
      rs_result-success = rv_success.
      RETURN.
    ENDIF.

    " === SYNC: esecuzione immediata ===

    " 1. Leggi definizione query
    SELECT SINGLE zprovider_type
      FROM zafc_query_def
      INTO @lv_provider_type
      WHERE zquery_id = @iv_query_id
        AND zflag_enable = @abap_true.

    IF sy-subrc <> 0.
      rs_result-success = abap_false.
      rs_result-esito   = 'ERROR'.
      rs_result-message = |Query { iv_query_id } non trovata o disabilitata|.
      persist_result( is_result = rs_result iv_sql = '' iv_step_key = iv_step_key ).
      RETURN.
    ENDIF.

    " 2. Leggi SQL template
    DATA(lv_sql) = read_sql( iv_query_id = iv_query_id iv_provider_type = lv_provider_type ).
    IF lv_sql IS INITIAL.
      rs_result-success = abap_false.
      rs_result-esito   = 'ERROR'.
      rs_result-message = |SQL vuoto per query { iv_query_id }|.
      persist_result( is_result = rs_result iv_sql = '' iv_step_key = iv_step_key ).
      RETURN.
    ENDIF.

    " 3. Carica defaults e merge con runtime
    DATA(lt_defaults) = load_defaults( iv_query_id ).
    DATA(lt_final)    = merge_params( it_defaults = lt_defaults it_runtime = it_params ).

    " 4. Sostituisci placeholder
    DATA(lv_final_sql) = substitute( iv_sql = lv_sql it_params = lt_final ).

    " 5. Esegui SQL
    DATA lv_row_count TYPE i.
    rs_result = exec_sql( EXPORTING iv_sql = lv_final_sql
                          IMPORTING ev_row_count = lv_row_count ).
    rs_result-query_id = iv_query_id.

    " 6. Determina esito
    rs_result-esito = determine_esito( iv_success = rs_result-success
                                        iv_row_count = rs_result-row_count ).

    " 7. Persisti e logga
    persist_result( is_result = rs_result iv_sql = lv_final_sql iv_step_key = iv_step_key ).
    log_to_bal( is_result = rs_result iv_sql = lv_final_sql ).

  ENDMETHOD.


  METHOD check_result.

    CLEAR rs_result.

    SELECT SINGLE zquery_id, zid_run, zesito, zrow_count, zmessage, zduration_ms
      FROM zafc_query_result
      INTO CORRESPONDING FIELDS OF @rs_result
      WHERE zquery_id = @iv_query_id
        AND zid_step  = @iv_step_key
      ORDER BY ztimestamp_end DESCENDING.

    IF sy-subrc = 0.
      rs_result-query_id = iv_query_id.
      rs_result-success  = COND #( WHEN rs_result-esito = 'OK' THEN abap_true ELSE abap_false ).
    ENDIF.

  ENDMETHOD.


  METHOD read_sql.

    CASE iv_provider_type.
      WHEN 'SO10'.
        rv_sql = read_sql_from_so10( iv_query_id ).
      WHEN OTHERS.
        rv_sql = read_sql_from_table( iv_query_id ).
    ENDCASE.

  ENDMETHOD.


  METHOD read_sql_from_table.

    SELECT SINGLE zsql_script
      FROM zafc_query_def
      INTO @rv_sql
      WHERE zquery_id = @iv_query_id.

  ENDMETHOD.


  METHOD read_sql_from_so10.

    DATA lt_lines TYPE TABLE OF tline.

    CALL FUNCTION 'READ_TEXT'
      EXPORTING
        id       = 'ST'
        language = sy-langu
        name     = CONV tdobname( iv_query_id )
        object   = 'TEXT'
      TABLES
        lines    = lt_lines
      EXCEPTIONS
        not_found = 1
        OTHERS    = 2.

    IF sy-subrc = 0.
      LOOP AT lt_lines INTO DATA(ls_line).
        rv_sql = rv_sql && | | && ls_line-tdline.
      ENDLOOP.
      CONDENSE rv_sql.
    ENDIF.

  ENDMETHOD.


  METHOD load_defaults.

    TYPES: BEGIN OF ty_map_row,
             zparam_name  TYPE char30,
             zparam_value TYPE char255,
             zparam_type  TYPE char10,
             zparam_logic TYPE char50,
           END OF ty_map_row.

    DATA lt_map TYPE TABLE OF ty_map_row.

    SELECT zparam_name, zparam_value, zparam_type, zparam_logic
      FROM zafc_query_map
      INTO TABLE @lt_map
      WHERE zquery_id = @iv_query_id
         OR zquery_id = '*'.

    LOOP AT lt_map INTO DATA(ls_map).
      DATA(ls_param) = VALUE ty_param( name = ls_map-zparam_name ).

      CASE ls_map-zparam_type.
        WHEN 'STATIC'.
          ls_param-value = ls_map-zparam_value.
        WHEN 'DYNAMIC'.
          ls_param-value = ''.
        WHEN 'COMPUTED'.
          ls_param-value = resolve_computed( iv_logic = ls_map-zparam_logic
                                             it_params = rt_params ).
      ENDCASE.

      APPEND ls_param TO rt_params.
    ENDLOOP.

  ENDMETHOD.


  METHOD merge_params.

    rt_merged = it_defaults.

    LOOP AT it_runtime INTO DATA(ls_runtime).
      READ TABLE rt_merged ASSIGNING FIELD-SYMBOL(<fs_param>)
        WITH KEY name = ls_runtime-name.
      IF sy-subrc = 0.
        <fs_param>-value = ls_runtime-value.
      ELSE.
        APPEND ls_runtime TO rt_merged.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  METHOD substitute.

    rv_sql = iv_sql.

    LOOP AT it_params INTO DATA(ls_param).
      CHECK ls_param-value IS NOT INITIAL.
      DATA(lv_placeholder) = |%%{ ls_param-name }%%|.
      REPLACE ALL OCCURRENCES OF lv_placeholder IN rv_sql WITH ls_param-value.
    ENDLOOP.

  ENDMETHOD.


  METHOD resolve_computed.

    DATA(lv_logic) = iv_logic.

    IF lv_logic CS 'YEAR_OF(CALMONTH)'.
      READ TABLE it_params INTO DATA(ls_calmonth) WITH KEY name = 'CALMONTH'.
      IF sy-subrc = 0 AND ls_calmonth-value IS NOT INITIAL.
        DATA(lv_year) = ls_calmonth-value(4).
        DATA(lv_suffix) = lv_logic.
        REPLACE 'YEAR_OF(CALMONTH) &&' IN lv_suffix WITH ''.
        CONDENSE lv_suffix NO-GAPS.
        rv_value = lv_year && lv_suffix.
      ENDIF.
    ELSEIF lv_logic CS 'SY-DATUM'.
      rv_value = sy-datum.
    ELSEIF lv_logic CS 'SY-UZEIT'.
      rv_value = sy-uzeit.
    ELSE.
      rv_value = lv_logic.
    ENDIF.

  ENDMETHOD.


  METHOD exec_sql.

    DATA: lv_start TYPE i,
          lv_end   TYPE i.

    CLEAR rs_result.

    GET RUN TIME FIELD lv_start.

    TRY.
        DATA(lo_conn) = cl_sql_connection=>get_connection( ).
        DATA(lo_stmt) = lo_conn->create_statement( ).
        DATA(lo_res)  = lo_stmt->execute_query( iv_sql ).

        DATA lt_result TYPE REF TO data.
        lo_res->set_param_table( lt_result ).
        DATA(lv_rows) = lo_res->next_package( ).
        lo_res->close( ).
        lo_conn->close( ).

        GET RUN TIME FIELD lv_end.

        rs_result-success     = abap_true.
        rs_result-row_count   = lv_rows.
        ev_row_count          = lv_rows.
        rs_result-duration_ms = ( lv_end - lv_start ) / 1000.

      CATCH cx_sql_exception INTO DATA(lx_sql).
        GET RUN TIME FIELD lv_end.
        rs_result-success     = abap_false.
        rs_result-message     = lx_sql->get_text( ).
        rs_result-duration_ms = ( lv_end - lv_start ) / 1000.
        TRY.
            lo_conn->close( ).
          CATCH cx_sql_exception.
        ENDTRY.
    ENDTRY.

  ENDMETHOD.


  METHOD determine_esito.

    IF iv_success = abap_false.
      rv_esito = 'ERROR'.
    ELSEIF iv_row_count = 0.
      rv_esito = 'OK'.
    ELSE.
      rv_esito = 'KO'.
    ENDIF.

  ENDMETHOD.


  METHOD submit_as_job.

    DATA: lv_jobname  TYPE btcjob,
          lv_jobcount TYPE btcjobcnt.

    lv_jobname = |ZAFC_QRY_{ iv_query_id(20) }|.

    CALL FUNCTION 'JOB_OPEN'
      EXPORTING
        jobname  = lv_jobname
      IMPORTING
        jobcount = lv_jobcount
      EXCEPTIONS
        OTHERS   = 1.

    IF sy-subrc <> 0.
      rv_success = abap_false.
      RETURN.
    ENDIF.

    SUBMIT zafc_query_runner
      WITH p_qryid = iv_query_id
      WITH p_runid = iv_run_id
      VIA JOB lv_jobname
      NUMBER lv_jobcount
      AND RETURN.

    IF sy-subrc <> 0.
      rv_success = abap_false.
      RETURN.
    ENDIF.

    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING
        jobname   = lv_jobname
        jobcount  = lv_jobcount
        strtimmed = abap_true
      EXCEPTIONS
        OTHERS    = 1.

    rv_success = COND #( WHEN sy-subrc = 0 THEN abap_true ELSE abap_false ).

  ENDMETHOD.


  METHOD persist_result.

    DATA ls_db TYPE zafc_query_result.

    ls_db-zid_run       = is_result-run_id.
    ls_db-zquery_id     = is_result-query_id.
    ls_db-zid_step      = iv_step_key.
    ls_db-ztimestamp_end = sy-datum && sy-uzeit.
    ls_db-zesito        = is_result-esito.
    ls_db-zrow_count    = is_result-row_count.
    ls_db-zmessage      = is_result-message.
    ls_db-zduration_ms  = is_result-duration_ms.
    ls_db-zexecuted_sql = iv_sql.

    MODIFY zafc_query_result FROM ls_db.
    IF sy-subrc = 0.
      COMMIT WORK.
    ENDIF.

  ENDMETHOD.


  METHOD log_to_bal.

    DATA: ls_log        TYPE bal_s_log,
          lv_log_handle TYPE balloghndl,
          ls_msg        TYPE bal_s_msg.

    ls_log-object    = 'ZAFC'.
    ls_log-subobject = 'QUERY'.
    ls_log-extnumber = is_result-query_id.

    CALL FUNCTION 'BAL_LOG_CREATE'
      EXPORTING
        i_s_log      = ls_log
      IMPORTING
        e_log_handle = lv_log_handle
      EXCEPTIONS
        OTHERS       = 1.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    ls_msg-msgty = COND #( WHEN is_result-esito = 'OK'    THEN 'S'
                           WHEN is_result-esito = 'KO'    THEN 'W'
                           ELSE 'E' ).
    ls_msg-msgid = 'ZAFC_MSG'.
    ls_msg-msgno = '023'.
    ls_msg-msgv1 = is_result-query_id.
    ls_msg-msgv2 = is_result-esito.
    ls_msg-msgv3 = CONV msgv3( is_result-row_count ).
    ls_msg-msgv4 = CONV msgv4( is_result-duration_ms ).

    CALL FUNCTION 'BAL_LOG_MSG_ADD'
      EXPORTING
        i_log_handle = lv_log_handle
        i_s_msg      = ls_msg
      EXCEPTIONS
        OTHERS       = 1.

    CALL FUNCTION 'BAL_DB_SAVE'
      EXCEPTIONS
        OTHERS = 1.

  ENDMETHOD.

ENDCLASS.
