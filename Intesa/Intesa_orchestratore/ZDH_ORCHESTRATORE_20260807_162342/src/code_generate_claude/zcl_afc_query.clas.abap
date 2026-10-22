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
        VALUE(iv_query_id) TYPE char30
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS load_defaults
      IMPORTING
        VALUE(iv_query_id) TYPE char30
      RETURNING
        VALUE(rt_params) TYPE tt_params.

    CLASS-METHODS substitute_params
      IMPORTING
        VALUE(iv_sql)      TYPE string
        VALUE(it_defaults) TYPE tt_params
        VALUE(it_runtime)  TYPE tt_params
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS exec_sql
      IMPORTING
        VALUE(iv_sql)    TYPE string
        VALUE(iv_run_id) TYPE sysuuid_x16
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
      persist_result( is_result   = VALUE #( query_id = iv_query_id
                                              run_id   = rs_result-run_id
                                              esito    = 'RUNNING' )
                      iv_sql      = ''
                      iv_step_key = iv_step_key ).

      DATA(lv_job_ok) = submit_as_job( iv_query_id = iv_query_id
                                        it_params   = it_params
                                        iv_run_id   = rs_result-run_id ).

      rs_result-esito   = 'SUBMITTED'.
      rs_result-success = lv_job_ok.
      RETURN.
    ENDIF.

    " === SYNC: esecuzione immediata ===

    " 1. Leggi SQL
    DATA(lv_sql) = read_sql( iv_query_id ).
    IF lv_sql IS INITIAL.
      rs_result-success = abap_false.
      rs_result-esito   = 'ERROR'.
      rs_result-message = |Query { iv_query_id } non trovata in ZAFC_QUERY_DEF|.
      persist_result( is_result = rs_result iv_sql = '' iv_step_key = iv_step_key ).
      RETURN.
    ENDIF.

    " 2. Carica defaults e sostituisci placeholder
    DATA(lt_defaults) = load_defaults( iv_query_id ).
    DATA(lv_final_sql) = substitute_params( iv_sql      = lv_sql
                                             it_defaults = lt_defaults
                                             it_runtime  = it_params ).

    " 3. Esegui SQL
    rs_result = exec_sql( iv_sql = lv_final_sql iv_run_id = rs_result-run_id ).
    rs_result-query_id = iv_query_id.

    " 4. Determina esito
    rs_result-esito = determine_esito( iv_success   = rs_result-success
                                        iv_row_count = rs_result-row_count ).

    " 5. Persisti e logga
    persist_result( is_result = rs_result iv_sql = lv_final_sql iv_step_key = iv_step_key ).
    log_to_bal( is_result = rs_result iv_sql = lv_final_sql ).

  ENDMETHOD.


  METHOD check_result.

    CLEAR rs_result.

    SELECT SINGLE zquery_id, zid_run, zesito, zmessage
      FROM zafc_query_result
      INTO CORRESPONDING FIELDS OF @rs_result
      WHERE zquery_id = @iv_query_id
        AND zid_step  = @iv_step_key
      ORDER BY ztimestamp DESCENDING.

    IF sy-subrc = 0.
      rs_result-query_id = iv_query_id.
      rs_result-success  = COND #( WHEN rs_result-esito = 'OK' THEN abap_true ELSE abap_false ).
    ENDIF.

  ENDMETHOD.


  METHOD read_sql.

    SELECT SINGLE zsql_script
      FROM zafc_query_def
      INTO @rv_sql
      WHERE zquery_id = @iv_query_id.

  ENDMETHOD.


  METHOD load_defaults.

    SELECT zparam_name AS name,
           zparam_value AS value
      FROM zafc_query_map
      INTO TABLE @rt_params
      WHERE zquery_id = @iv_query_id
         OR zquery_id = '*'.

  ENDMETHOD.


  METHOD substitute_params.

    " 1. Merge: parto dai defaults, sovrascrivo con runtime
    DATA(lt_params) = it_defaults.
    LOOP AT it_runtime INTO DATA(ls_runtime).
      READ TABLE lt_params ASSIGNING FIELD-SYMBOL(<fs_param>)
        WITH KEY name = ls_runtime-name.
      IF sy-subrc = 0.
        <fs_param>-value = ls_runtime-value.
      ELSE.
        APPEND ls_runtime TO lt_params.
      ENDIF.
    ENDLOOP.

    " 2. Sostituisci tutti i %%PLACEHOLDER%%
    rv_sql = iv_sql.
    LOOP AT lt_params INTO DATA(ls_param).
      CHECK ls_param-value IS NOT INITIAL.
      DATA(lv_placeholder) = |%%{ ls_param-name }%%|.
      REPLACE ALL OCCURRENCES OF lv_placeholder IN rv_sql WITH ls_param-value.
    ENDLOOP.

  ENDMETHOD.


  METHOD exec_sql.

    DATA: lv_start    TYPE i,
          lv_end      TYPE i,
          lv_record   TYPE numc5.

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

        GET RUN TIME FIELD lv_end.

        rs_result-success     = abap_true.
        rs_result-row_count   = lv_rows.
        rs_result-duration_ms = ( lv_end - lv_start ) / 1000.

        " Se KO (righe > 0) salva il dettaglio in ZAFC_QUERY_ESITI
        IF lv_rows > 0.
          FIELD-SYMBOLS <lt_data> TYPE STANDARD TABLE.
          ASSIGN lt_result->* TO <lt_data>.
          IF sy-subrc = 0.
            LOOP AT <lt_data> ASSIGNING FIELD-SYMBOL(<ls_row>).
              ADD 1 TO lv_record.
              DATA ls_esito TYPE zafc_query_esiti.
              CLEAR ls_esito.
              ls_esito-zid_run    = iv_run_id.
              ls_esito-zid_record = lv_record.

              " Mappa i campi dinamici della riga nei CAMPO01-10
              DATA(lo_struct) = CAST cl_abap_structdescr(
                cl_abap_typedescr=>describe_by_data( <ls_row> ) ).
              DATA lv_idx TYPE i.
              LOOP AT lo_struct->components INTO DATA(ls_comp).
                ADD 1 TO lv_idx.
                IF lv_idx > 10.
                  EXIT.
                ENDIF.
                ASSIGN COMPONENT ls_comp-name OF STRUCTURE <ls_row> TO FIELD-SYMBOL(<fv>).
                IF sy-subrc = 0.
                  DATA(lv_campo) = |CAMPO{ lv_idx WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
                  ASSIGN COMPONENT lv_campo OF STRUCTURE ls_esito TO FIELD-SYMBOL(<fc>).
                  IF sy-subrc = 0.
                    <fc> = CONV char255( <fv> ).
                  ENDIF.
                ENDIF.
              ENDLOOP.

              INSERT zafc_query_esiti FROM ls_esito.
              CLEAR: lv_idx.
            ENDLOOP.
            COMMIT WORK.
          ENDIF.
        ENDIF.

        lo_conn->close( ).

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

    ls_db-zid_run    = is_result-run_id.
    ls_db-zquery_id  = is_result-query_id.
    ls_db-zid_step   = iv_step_key.
    ls_db-ztimestamp = sy-datum && sy-uzeit.
    ls_db-zesito     = is_result-esito.
    ls_db-zmessage   = is_result-message.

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
