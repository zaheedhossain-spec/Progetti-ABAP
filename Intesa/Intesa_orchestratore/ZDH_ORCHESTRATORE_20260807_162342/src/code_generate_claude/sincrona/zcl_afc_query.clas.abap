CLASS zcl_afc_query DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_param,
        name  TYPE char30,
        value TYPE char255,
      END OF ty_param,
      tt_params TYPE STANDARD TABLE OF ty_param WITH KEY name.

    TYPES:
      BEGIN OF ty_result,
        query_id    TYPE zafc_query_id,
        run_id      TYPE zafc_de_id_run,
        success     TYPE abap_bool,
        esito       TYPE char10,
        row_count   TYPE i,
        message     TYPE zafc_de_message,
        duration_ms TYPE i,
      END OF ty_result.

    CLASS-METHODS execute
      IMPORTING
        VALUE(iv_query_id)       TYPE zafc_query_id
        VALUE(iv_id_transazione) TYPE zafc_de_id_transazione
        VALUE(iv_id_step)        TYPE zafc_de_stepid
      RETURNING
        VALUE(rs_result) TYPE ty_result.

  PRIVATE SECTION.

    CLASS-METHODS read_sql
      IMPORTING
        VALUE(iv_query_id) TYPE zafc_query_id
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS read_sql_from_so10
      IMPORTING
        VALUE(iv_query_id) TYPE zafc_query_id
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS load_defaults
      IMPORTING
        VALUE(iv_query_id) TYPE zafc_query_id
      RETURNING
        VALUE(rt_params) TYPE tt_params.

    CLASS-METHODS substitute_params
      IMPORTING
        VALUE(iv_sql)  TYPE string
        VALUE(it_map)  TYPE tt_params
        VALUE(is_step) TYPE zafc_step
        VALUE(is_task) TYPE zafc_task
        VALUE(is_cust) TYPE zafc_step_cust
      RETURNING
        VALUE(rv_sql) TYPE string.

    CLASS-METHODS exec_sql
      IMPORTING
        VALUE(iv_sql)    TYPE string
        VALUE(iv_run_id) TYPE zafc_de_id_run
      RETURNING
        VALUE(rs_result) TYPE ty_result.

    CLASS-METHODS determine_esito
      IMPORTING
        VALUE(iv_success)   TYPE abap_bool
        VALUE(iv_row_count) TYPE i
      RETURNING
        VALUE(rv_esito) TYPE char10.

    CLASS-METHODS write_result
      IMPORTING
        VALUE(is_result)  TYPE ty_result
        VALUE(iv_id_step) TYPE zafc_de_stepid.

ENDCLASS.



CLASS zcl_afc_query IMPLEMENTATION.

  METHOD execute.

    CLEAR rs_result.
    rs_result-query_id = iv_query_id.

    " UUID
    TRY.
        rs_result-run_id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
    ENDTRY.

    " 1. Leggo le strutture dall'orchestratore
    DATA(ls_step) = zcl_afc_db=>get_step( iv_id_transazione = iv_id_transazione
                                            iv_id_step        = iv_id_step ).

    DATA(ls_task) = zcl_afc_db=>get_task( iv_id_transazione = iv_id_transazione
                                            iv_id_task        = ls_step-zid_task ).

    DATA(ls_cust) = zcl_afc_db=>get_customizing_step( iv_id_step = iv_id_step
                                                        iv_lentity = ls_step-zlentity ).

    " 2. Leggo il SQL
    DATA(lv_sql) = read_sql( iv_query_id ).
    IF lv_sql IS INITIAL.
      rs_result-esito   = 'ERROR'.
      rs_result-message = |Query { iv_query_id } non trovata|.
      write_result( is_result = rs_result iv_id_step = iv_id_step ).
      RETURN.
    ENDIF.

    " 3. Carico mapping da ZAFC_QUERY_MAP
    DATA(lt_map) = load_defaults( iv_query_id ).

    " 4. Sostituisco placeholder
    DATA(lv_final_sql) = substitute_params( iv_sql  = lv_sql
                                             it_map  = lt_map
                                             is_step = ls_step
                                             is_task = ls_task
                                             is_cust = ls_cust ).

    " 5. Eseguo SQL
    rs_result = exec_sql( iv_sql = lv_final_sql iv_run_id = rs_result-run_id ).
    rs_result-query_id = iv_query_id.

    " 6. Determino esito
    rs_result-esito = determine_esito( iv_success   = rs_result-success
                                        iv_row_count = rs_result-row_count ).

    " 7. Salvo risultato
    write_result( is_result = rs_result iv_id_step = iv_id_step ).

  ENDMETHOD.


  METHOD read_sql.

    DATA lv_provider TYPE char4.

    SELECT SINGLE zsql_script, zprovider
      FROM zafc_query_def
      INTO (@rv_sql, @lv_provider)
      WHERE zquery_id = @iv_query_id.

    IF lv_provider = 'SO10'.
      rv_sql = read_sql_from_so10( iv_query_id ).
    ENDIF.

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

    SELECT zparam_name AS name,
           zparam_value AS value
      FROM zafc_query_map
      INTO TABLE @rt_params
      WHERE zquery_id = @iv_query_id
         OR zquery_id = '*'.

  ENDMETHOD.


  METHOD substitute_params.

    rv_sql = iv_sql.

    LOOP AT it_map INTO DATA(ls_map).
      DATA lv_value TYPE char255.
      CLEAR lv_value.

      IF ls_map-value CS 'TASK-'.
        DATA(lv_field_task) = ls_map-value+5.
        ASSIGN COMPONENT lv_field_task OF STRUCTURE is_task TO FIELD-SYMBOL(<fv>).
        IF sy-subrc = 0.
          lv_value = <fv>.
        ENDIF.

      ELSEIF ls_map-value CS 'STEP-'.
        DATA(lv_field_step) = ls_map-value+5.
        ASSIGN COMPONENT lv_field_step OF STRUCTURE is_step TO <fv>.
        IF sy-subrc = 0.
          lv_value = <fv>.
        ENDIF.

      ELSEIF ls_map-value CS 'CUST-'.
        DATA(lv_field_cust) = ls_map-value+5.
        ASSIGN COMPONENT lv_field_cust OF STRUCTURE is_cust TO <fv>.
        IF sy-subrc = 0.
          lv_value = <fv>.
        ENDIF.

      ELSE.
        lv_value = ls_map-value.

      ENDIF.

      IF lv_value IS NOT INITIAL.
        REPLACE ALL OCCURRENCES OF |%%{ ls_map-name }%%| IN rv_sql WITH lv_value.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD exec_sql.

    DATA: lv_start  TYPE i,
          lv_end    TYPE i,
          lv_record TYPE numc5.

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

        " Se KO (righe > 0): salva dettaglio in ZAFC_QUERY_ESITI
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

              DATA(lo_struct) = CAST cl_abap_structdescr(
                cl_abap_typedescr=>describe_by_data( <ls_row> ) ).
              DATA lv_idx TYPE i.
              CLEAR lv_idx.
              LOOP AT lo_struct->components INTO DATA(ls_comp).
                ADD 1 TO lv_idx.
                IF lv_idx > 10.
                  EXIT.
                ENDIF.
                ASSIGN COMPONENT ls_comp-name OF STRUCTURE <ls_row> TO FIELD-SYMBOL(<fv_col>).
                IF sy-subrc = 0.
                  DATA(lv_campo) = |CAMPO{ lv_idx WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
                  ASSIGN COMPONENT lv_campo OF STRUCTURE ls_esito TO FIELD-SYMBOL(<fc>).
                  IF sy-subrc = 0.
                    <fc> = CONV char255( <fv_col> ).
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


  METHOD write_result.

    DATA ls_db TYPE zafc_query_result.

    ls_db-zid_run   = is_result-run_id.
    ls_db-zquery_id = is_result-query_id.
    ls_db-zid_step  = iv_id_step.
    ls_db-zdata     = sy-datum.
    ls_db-zora      = sy-uzeit.
    ls_db-zesito    = is_result-esito.
    ls_db-zmessage  = is_result-message.

    MODIFY zafc_query_result FROM ls_db.
    IF sy-subrc = 0.
      COMMIT WORK.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
