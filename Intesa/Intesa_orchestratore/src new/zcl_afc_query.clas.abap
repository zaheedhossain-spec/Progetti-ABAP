class ZCL_AFC_QUERY definition
  public
  final
  create public .

public section.

  types:
    BEGIN OF ty_param,
    name  TYPE char30,
    VALUE TYPE char255,
  END OF ty_param .
  types:
    tt_params TYPE STANDARD TABLE OF ty_param WITH KEY name .
  types:
    BEGIN OF ty_result,
    query_id    TYPE zafc_query_id,
    run_id      TYPE zafc_de_id_run,
    success     TYPE abap_bool,
    esito       TYPE char10,
    row_count   TYPE I,
    MESSAGE     TYPE zafc_de_message,
    duration_ms TYPE I,
  END OF ty_result .

  class-methods EXECUTE
    importing
      value(IV_QUERY_ID) type ZAFC_QUERY_ID
      value(IV_ID_TRANSAZIONE) type ZAFC_DE_ID_TRANSAZIONE
      value(IV_ID_STEP) type ZAFC_DE_STEPID
    returning
      value(RS_RESULT) type TY_RESULT .
private section.

  class-methods READ_SQL
    importing
      value(IV_QUERY_ID) type ZAFC_QUERY_ID
    returning
      value(RS_SQL) type ZAFC_QUERY_DEF .
  class-methods READ_SQL_FROM_SO10
    importing
      value(IV_QUERY_ID) type ZAFC_QUERY_ID
    returning
      value(RT_SQL) type TABLE_OF_STRINGS .
  class-methods LOAD_DEFAULTS
    importing
      value(IV_QUERY_ID) type ZAFC_QUERY_ID
      !IS_STEP type ZAFC_STEP
      !IS_TASK type ZAFC_TASK
      !IS_CUST type ZAFC_STEP_CUST
      !IV_FUNC_MAP type ZAFC_DE_FUNC_MAP
    returning
      value(RT_PARAMS) type TT_PARAMS .
  class-methods SUBSTITUTE_PARAMS
    importing
      value(IV_SQL) type STRING
      value(IT_MAP) type TT_PARAMS
    returning
      value(RV_SQL) type STRING .
  class-methods EXEC_SQL
    importing
      value(IV_SQL) type STRING
      value(IV_RUN_ID) type ZAFC_DE_ID_RUN
    returning
      value(RS_RESULT) type TY_RESULT .
  class-methods DETERMINE_ESITO
    importing
      value(IV_SUCCESS) type ABAP_BOOL
      value(IV_ROW_COUNT) type I
    returning
      value(RV_ESITO) type CHAR10 .
  class-methods WRITE_RESULT
    importing
      value(IS_RESULT) type TY_RESULT
      value(IV_ID_STEP) type ZAFC_DE_STEPID .
ENDCLASS.



CLASS ZCL_AFC_QUERY IMPLEMENTATION.


METHOD DETERMINE_ESITO.

  IF iv_success = abap_false.
    rv_esito = 'ERROR'.
  ELSEIF iv_row_count = 0.
    rv_esito = 'OK'.
  ELSE.
    rv_esito = 'KO'.
  ENDIF.

ENDMETHOD.


  METHOD EXECUTE.

    CLEAR rs_result.
    rs_result-query_id = iv_query_id.

    " 1. Leggo le strutture dall'orchestratore
    DATA(ls_step) = zcl_afc_db=>get_step( iv_id_transazione = iv_id_transazione
          iv_id_step        = iv_id_step ).

    DATA(ls_task) = zcl_afc_db=>get_task( iv_id_transazione = iv_id_transazione
          iv_id_task        = ls_step-zid_task ).

    DATA(ls_cust) = zcl_afc_db=>get_customizing_step( iv_id_step = iv_id_step
          iv_lentity = ls_step-zlentity ).

    " 2. Leggo il SQL
    DATA(ls_sql) = read_sql( iv_query_id ).
    IF ls_sql-zprovider = 'SO10'.
      DATA(lt_sql) = read_sql_from_so10( iv_query_id ).
    ENDIF.
    IF lt_sql IS INITIAL.
      rs_result-esito   = 'ERROR'.
      MESSAGE e028(zafc_msg) WITH iv_query_id INTO rs_result-message.
      write_result( is_result = rs_result iv_id_step = iv_id_step ).
      RETURN.
    ENDIF.

    " 3. Carico mapping da ZAFC_QUERY_MAP
    DATA(lt_map) = load_defaults(
                                  EXPORTING
                                    iv_query_id = iv_query_id
                                    iv_func_map = ls_sql-zfunc_map
                                    is_step = ls_step
                                    is_task = ls_task
                                    is_cust = ls_cust ).

    " 4. Sostituisco placeholder
    LOOP AT lt_sql INTO DATA(lv_sql).
      DATA(lv_tabix) = sy-tabix.
      DATA(lv_final_sql) = substitute_params(  iv_sql  = lv_sql
                                               it_map  = lt_map ).

      FIND REGEX '%%[^%]+%%' IN lv_final_sql.
      IF sy-subrc = 0.
        rs_result-esito = 'ERROR'.
        MESSAGE e015(zafc_msg) WITH iv_query_id INTO rs_result-message.
        EXIT.
      ELSE.
        " 5. Eseguo SQL
        TRY.
            DATA(lv_run_id) = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
        ENDTRY.

        rs_result = exec_sql( iv_sql = lv_final_sql iv_run_id = lv_run_id ).
      ENDIF.

      rs_result-query_id = iv_query_id.

      " 6. Determino esito
      rs_result-esito = determine_esito( iv_success   = rs_result-success
      iv_row_count = rs_result-row_count ).

      IF rs_result-esito = 'KO'.
        IF lines( lt_sql ) = 1.
          MESSAGE e032(zafc_msg) WITH iv_query_id rs_result-run_id INTO rs_result-message.
        ELSE.
          MESSAGE e034(zafc_msg) WITH iv_query_id lv_tabix rs_result-run_id INTO rs_result-message.
        ENDIF.

      ENDIF.

      " 7. Salvo risultato
      write_result( is_result = rs_result iv_id_step = iv_id_step ).
      IF rs_result-esito = 'KO'.
        EXIT.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  METHOD EXEC_SQL.

    DATA: lv_start  TYPE i,
          lv_end    TYPE i,
          lv_record TYPE numc5.

*    CLEAR rs_result.

    GET RUN TIME FIELD lv_start.

    rs_result-run_id = iv_run_id.

    TRY.
        DATA(lo_conn) = cl_sql_connection=>get_connection( ).
        DATA(lo_stmt) = lo_conn->create_statement( ).
        DATA(lo_res)  = lo_stmt->execute_query( iv_sql ).

        DATA lt_result TYPE REF TO data.

        """"""""""""""""""""""""""""""""""""""""""""""

        "Estraggo i metadati della del risultato della query (nome colonne, tipo colonne)
        DATA lt_md TYPE adbc_rs_metadata_descr_tab.
        lt_md = lo_res->get_metadata( ).

        DATA lt_comp TYPE cl_abap_structdescr=>component_table.

        LOOP AT lt_md INTO DATA(ls_md).
          APPEND VALUE #(
            name = ls_md-column_name
            type = cl_abap_elemdescr=>get_string( )
          ) TO lt_comp.
        ENDLOOP.

        TRY.
            DATA(lo_struct1) = cl_abap_structdescr=>create( lt_comp ).

            DATA(lo_table) = cl_abap_tabledescr=>create( p_line_type = lo_struct1 ).

            CREATE DATA lt_result TYPE HANDLE lo_table.
          CATCH cx_root.
            rs_result-success     = abap_false.
            rs_result-message     = |Errore nell'estrazione degli esiti|.
            EXIT.
        ENDTRY.
        """""""""""""""""""""""""""""""""""""""""

        lo_res->set_param_table( lt_result ).
        DATA(lv_rows) = lo_res->next_package( ).   "da testare se funziona
        lo_res->close( ).

        GET RUN TIME FIELD lv_end.

        rs_result-success     = abap_true.
        rs_result-row_count   = lv_rows.
        rs_result-duration_ms = ( lv_end - lv_start ) / 1000.

        " Se KO (righe > 0): salva dettaglio in ZAFC_QUERY_ESITI
        IF lv_rows > 0.

**          """"""""""""""""" SM Inserimento Header nella tabella degli esiti
*
*          DATA: ls_esiti     TYPE zafc_query_esiti,
*                lv_fieldname TYPE fieldname.
*
*          DATA lv_index TYPE i.
*
*          LOOP AT lt_comp INTO DATA(ls_comptmp).
*
*            lv_index += 1.
*
*            lv_fieldname = |CAMPO{ lv_index WIDTH = 2 PAD = '0' }|.
*
*            ASSIGN COMPONENT lv_fieldname
*              OF STRUCTURE ls_esiti
*              TO FIELD-SYMBOL(<fs_field>).
*
*            IF sy-subrc = 0.
*              <fs_field> = ls_comptmp-name.
*            ENDIF.
*
*          ENDLOOP.
*
*          ADD 1 TO lv_record.
*          ls_esiti-zid_run = iv_run_id.
*          ls_esiti-zid_record = lv_record.
*          INSERT zafc_query_esiti FROM ls_esiti.
*          IF sy-subrc eq 0.
*            COMMIT WORK.
*          ENDIF.
*
*
*          """"""""""""""""" SM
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


METHOD LOAD_DEFAULTS.

  CHECK iv_func_map IS NOT INITIAL.

  CALL FUNCTION 'FUNCTION_EXISTS'
    EXPORTING
      funcname           =  iv_func_map
    EXCEPTIONS
      function_not_exist = 1
      OTHERS             = 2.

  IF sy-subrc = 0.
    DATA lt_params TYPE STANDARD TABLE OF pat_param.

    " Chiamata dinamica FM
    CALL FUNCTION iv_func_map
      EXPORTING
        is_step = is_step
        is_task = is_task
        is_cust = is_cust
      IMPORTING
        tt_params = lt_params.

    rt_params = CORRESPONDING #( lt_params ).
  ENDIF.

ENDMETHOD.


METHOD READ_SQL.

  SELECT SINGLE *
    FROM zafc_query_def
    INTO @rs_sql
    WHERE zquery_id = @iv_query_id.

ENDMETHOD.


METHOD READ_SQL_FROM_SO10.

  DATA: lt_lines TYPE TABLE OF tline,
        lv_text TYPE string.

  CALL FUNCTION 'READ_TEXT'
    EXPORTING
      id        = 'ST'
      language  = sy-langu
      name      = CONV tdobname( iv_query_id )
      object    = 'TEXT'
    TABLES
      lines     = lt_lines
    EXCEPTIONS
      not_found = 1
      OTHERS    = 2.

  IF sy-subrc = 0.
    LOOP AT lt_lines INTO DATA(ls_line).

      REPLACE ALL OCCURRENCES OF '<(>' IN ls_line-tdline WITH ''.
      REPLACE ALL OCCURRENCES OF '<)>' IN ls_line-tdline WITH ''.
      REPLACE ALL OCCURRENCES OF ',,' IN  ls_line-tdline WITH ''.

      lv_text = lv_text && | | && ls_line-tdline.

    ENDLOOP.
    CONDENSE lv_text.

    SPLIT lv_text AT '$ENDOFQUERY$' INTO TABLE rt_sql.
  ENDIF.

ENDMETHOD.


METHOD SUBSTITUTE_PARAMS.

  rv_sql = iv_sql.

  LOOP AT it_map INTO DATA(ls_map).
    IF ls_map-value IS NOT INITIAL.
      REPLACE ALL OCCURRENCES OF ls_map-name IN rv_sql WITH ls_map-value.
    ENDIF.
  ENDLOOP.

ENDMETHOD.


METHOD WRITE_RESULT.

  DATA ls_db TYPE zafc_queryresult.

  ls_db-zid_run   = is_result-run_id.
  ls_db-zquery_id = is_result-query_id.
  ls_db-zid_step  = iv_id_step.
  ls_db-zdata     = sy-datum.
  ls_db-zora      = sy-uzeit.
  ls_db-zesito    = is_result-esito.
  ls_db-zmessage  = is_result-message.

  MODIFY zafc_queryresult FROM ls_db.

  IF sy-subrc = 0.
    COMMIT WORK.
  ENDIF.

ENDMETHOD.
ENDCLASS.
