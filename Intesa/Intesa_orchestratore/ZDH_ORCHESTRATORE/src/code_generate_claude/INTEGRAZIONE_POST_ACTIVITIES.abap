*&---------------------------------------------------------------------*
*& Integrazione ZCL_AFC_QUERY in ZCL_AFC_STEP=>POST_ACTIVITIES
*&
*& Il metodo POST_ACTIVITIES viene modificato per supportare
*& Z_STEP_STATUS_MODE = 'QRY'. In questo caso il post-check
*& non chiama un FM ma esegue una query SQL tramite ZCL_AFC_QUERY.
*&
*& Prerequisito: campo Z_STEP_STATUS_MODE aggiunto a ZAFC_STEP_CUST
*&---------------------------------------------------------------------*

* ===================================================================
* NUOVA VERSIONE DI POST_ACTIVITIES (sostituisce quella attuale)
* ===================================================================

  METHOD post_activities.

    DATA: lv_stato_log TYPE zafc_de_stato_log,
          lv_funcname  TYPE rs38l-name,
          lv_status    TYPE abap_bool,
          lv_message   TYPE zafc_de_message.

    rv_result = abap_true.

    CASE me->as_afc_step_cust-z_step_status_mode.

      WHEN 'QRY'.
        " === Modalità QUERY: esegue la query SQL configurata come post-check ===
        DATA(ls_qry_result) = zcl_afc_query=>execute(
          EXPORTING
            iv_query_id = CONV char30( me->as_afc_step_cust-z_step_post_check )
            it_params   = VALUE zcl_afc_placeholder_engine=>tt_params(
              ( name = 'CALMONTH'     value = CONV #( me->as_afc_task-zperiodo ) )
              ( name = 'LEGAL_ENTITY' value = CONV #( me->as_afc_step-zlentity ) )
              ( name = 'STEP'         value = CONV #( me->as_afc_step-zid_step ) )
              ( name = 'INTERFACE'    value = CONV #( me->as_afc_step_cust-z_step_name ) )
            )
        ).

        IF ls_qry_result-esito = 'OK'.
          lv_status = abap_true.
        ELSE.
          lv_status = abap_false.
          lv_message = CONV zafc_de_message( ls_qry_result-message ).
        ENDIF.

        rv_result = lv_status.

      WHEN 'FM'.
        " === Modalità FM: comportamento originale (CALL FUNCTION) ===
        IF me->as_afc_step_cust-z_step_post_check IS NOT INITIAL.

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
        " Nessun post-check configurato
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
