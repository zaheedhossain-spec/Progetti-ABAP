*&---------------------------------------------------------------------*
*& Integrazione ZCL_AFC_QUERY in ZCL_AFC_STEP=>POST_ACTIVITIES
*&
*& Il campo Z_STEP_STATUS_MODE (CHAR4) va aggiunto a ZAFC_STEP_CUST.
*& Valori: 'FM' = Function Module (default attuale)
*&          'QRY' = Query sincrona (veloci, 1-5 sec)
*&          'QRYA' = Query asincrona (pesanti, minuti, via job)
*&---------------------------------------------------------------------*

  METHOD post_activities.

    DATA: lv_stato_log TYPE zafc_de_stato_log,
          lv_status    TYPE abap_bool,
          lv_message   TYPE zafc_de_message.

    rv_result = abap_true.

    CASE me->as_afc_step_cust-z_step_status_mode.

      WHEN 'QRY'.
        " === Query SINCRONA (veloci) ===
        DATA(lv_year) = me->as_afc_task-zperiodo(4).

        DATA(ls_qry_result) = zcl_afc_query=>execute(
          EXPORTING
            iv_query_id = CONV char30( me->as_afc_step_cust-z_step_post_check )
            it_params   = VALUE zcl_afc_query=>tt_params(
              ( name = 'CALMONTH'     value = CONV #( me->as_afc_task-zperiodo ) )
              ( name = 'LEGAL_ENTITY' value = CONV #( me->as_afc_step-zlentity ) )
              ( name = 'STEP'         value = CONV #( me->as_afc_step-zid_step ) )
              ( name = 'INTERFACE'    value = CONV #( me->as_afc_step_cust-z_step_name ) )
              ( name = 'CALMONTH01'   value = CONV #( lv_year && '01' ) )
              ( name = 'CALMONTH02'   value = CONV #( lv_year && '02' ) )
              ( name = 'CALMONTH03'   value = CONV #( lv_year && '03' ) )
              ( name = 'CALMONTH04'   value = CONV #( lv_year && '04' ) )
              ( name = 'CALMONTH05'   value = CONV #( lv_year && '05' ) )
              ( name = 'CALMONTH06'   value = CONV #( lv_year && '06' ) )
              ( name = 'CALMONTH07'   value = CONV #( lv_year && '07' ) )
              ( name = 'CALMONTH08'   value = CONV #( lv_year && '08' ) )
              ( name = 'CALMONTH09'   value = CONV #( lv_year && '09' ) )
              ( name = 'CALMONTH10'   value = CONV #( lv_year && '10' ) )
              ( name = 'CALMONTH11'   value = CONV #( lv_year && '11' ) )
              ( name = 'CALMONTH12'   value = CONV #( lv_year && '12' ) )
            )
            iv_mode     = zcl_afc_query=>c_mode_sync
            iv_step_key = me->as_afc_step-zid_step
        ).

        IF ls_qry_result-esito = 'OK'.
          lv_status = abap_true.
        ELSE.
          lv_status = abap_false.
          lv_message = CONV zafc_de_message( ls_qry_result-message ).
        ENDIF.

        rv_result = lv_status.

      WHEN 'QRYA'.
        " === Query ASINCRONA (pesanti, via job) ===
        DATA(lv_year_a) = me->as_afc_task-zperiodo(4).

        DATA(ls_qry_async) = zcl_afc_query=>execute(
          EXPORTING
            iv_query_id = CONV char30( me->as_afc_step_cust-z_step_post_check )
            it_params   = VALUE zcl_afc_query=>tt_params(
              ( name = 'CALMONTH'     value = CONV #( me->as_afc_task-zperiodo ) )
              ( name = 'LEGAL_ENTITY' value = CONV #( me->as_afc_step-zlentity ) )
              ( name = 'STEP'         value = CONV #( me->as_afc_step-zid_step ) )
              ( name = 'INTERFACE'    value = CONV #( me->as_afc_step_cust-z_step_name ) )
              ( name = 'CALMONTH01'   value = CONV #( lv_year_a && '01' ) )
              ( name = 'CALMONTH02'   value = CONV #( lv_year_a && '02' ) )
              ( name = 'CALMONTH03'   value = CONV #( lv_year_a && '03' ) )
              ( name = 'CALMONTH04'   value = CONV #( lv_year_a && '04' ) )
              ( name = 'CALMONTH05'   value = CONV #( lv_year_a && '05' ) )
              ( name = 'CALMONTH06'   value = CONV #( lv_year_a && '06' ) )
              ( name = 'CALMONTH07'   value = CONV #( lv_year_a && '07' ) )
              ( name = 'CALMONTH08'   value = CONV #( lv_year_a && '08' ) )
              ( name = 'CALMONTH09'   value = CONV #( lv_year_a && '09' ) )
              ( name = 'CALMONTH10'   value = CONV #( lv_year_a && '10' ) )
              ( name = 'CALMONTH11'   value = CONV #( lv_year_a && '11' ) )
              ( name = 'CALMONTH12'   value = CONV #( lv_year_a && '12' ) )
            )
            iv_mode     = zcl_afc_query=>c_mode_async
            iv_step_key = me->as_afc_step-zid_step
        ).

        IF ls_qry_async-esito = 'SUBMITTED' OR ls_qry_async-esito = 'RUNNING'.
          " Job ancora in corso, non chiudere lo step
          rv_result = abap_true.
          RETURN.
        ENDIF.

        " Risultato disponibile
        IF ls_qry_async-esito = 'OK'.
          lv_status = abap_true.
        ELSE.
          lv_status = abap_false.
          lv_message = CONV zafc_de_message( ls_qry_async-message ).
        ENDIF.

        rv_result = lv_status.

      WHEN 'FM'.
        " === Function Module (comportamento originale) ===
        IF me->as_afc_step_cust-z_step_post_check IS NOT INITIAL.

          DATA lv_funcname TYPE rs38l-name.
          lv_funcname = me->as_afc_step_cust-z_step_post_check.

          CALL FUNCTION 'FUNCTION_EXISTS'
            EXPORTING
              funcname           = lv_funcname
            EXCEPTIONS
              function_not_exist = 1
              OTHERS             = 2.

          IF sy-subrc <> 0.
          ENDIF.

          CALL FUNCTION me->as_afc_step_cust-z_step_post_check
            EXPORTING
              is_step    = me->as_afc_step
              is_cust    = me->as_afc_step_cust
            IMPORTING
              ev_status  = lv_status
              ev_message = lv_message.

          rv_result = lv_status.
        ENDIF.

      WHEN OTHERS.
        rv_result = abap_true.

    ENDCASE.

    " === Logica comune: determina stato logico ===
    IF rv_result = abap_true.
      lv_stato_log = zcl_afc_db=>cv_log_completed.
    ELSE.
      IF get_customizing_step( )-z_f_error_type IS INITIAL.
        lv_stato_log = zcl_afc_db=>cv_log_comp_wrg.
      ELSE.
        lv_stato_log = zcl_afc_db=>cv_log_comp_err.
      ENDIF.
    ENDIF.

    update_stato_logico( iv_afc_stato_logic = lv_stato_log iv_message = lv_message ).

  ENDMETHOD.
