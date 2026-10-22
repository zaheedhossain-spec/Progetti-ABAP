FUNCTION Z_FM_UPDATE_ZTB_FILE_ELAB.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IS_STEP) TYPE  ZAFC_STEP
*"     VALUE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     VALUE(EV_STATUS) TYPE  ABAP_BOOL
*"     VALUE(EV_MESSAGE) TYPE  ZAFC_DE_MESSAGE
*"----------------------------------------------------------------------

  DATA lr_flow TYPE RANGE OF zde_flow.

  CALL FUNCTION 'Z_FM_CHECK_TIME'
    EXPORTING
      is_step          = is_step
      is_cust          = is_cust
    IMPORTING
      ev_status        = ev_status
      ev_message       = ev_message.

  IF ev_status = abap_false.

    RETURN. " Se la check_time fallisce ritorna stato e messaggio della check_time

  ELSE.

    DATA(ls_task) = zcl_afc_db=>get_task( iv_id_transazione = is_step-zid_transazione
                                          iv_id_task        = is_step-zid_task    ).

    SELECT sign,
           opti AS option,
           low,
           high
      FROM tvarvc
      INTO CORRESPONDING FIELDS OF TABLE @lr_flow
      WHERE name = 'ZFLOW_ID'
        AND type = 'S'.

    IF sy-subrc = 0.

      UPDATE ztb_file_elab
        SET zflag_elab = abap_false
            zflag_elab_isa = abap_true
        WHERE zelab_period = ls_task-zperiodo
          AND zflow_id IN lr_flow.

      IF sy-subrc = 0.
        "Se riesce a fare almeno un aggiornamento in tabella ritorna successo (abap_true)
        COMMIT WORK.
        ev_status = abap_true.
        MESSAGE s037(zafc_msg) INTO ev_message. "Aggiornamento tabella ZTB_FILE_ELAB avvenuto con successo!
      ELSE.
        "Se non riesce a fare nemmeno un aggiornamento in tabella ritorna insuccesso (abap_false)
        ROLLBACK WORK.
        ev_status = abap_false.
        MESSAGE e038(zafc_msg) INTO ev_message. "Aggiornamento tabella ZTB_FILE_ELAB non riuscito!
      ENDIF.

    ENDIF.

  ENDIF.

ENDFUNCTION.
