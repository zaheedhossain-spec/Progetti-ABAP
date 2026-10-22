FUNCTION z_fm_check_time_rfc .
*"--------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IS_STEP) TYPE  ZAFC_STEP
*"     VALUE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     VALUE(EV_STATUS) TYPE  ABAP_BOOL
*"     VALUE(EV_MESSAGE) TYPE  ZAFC_DE_MESSAGE
*"--------------------------------------------------------------------
  DATA(ls_task) = zcl_afc_db=>get_task( iv_id_transazione = is_step-zid_transazione
        iv_id_task        = is_step-zid_task    ).
  DATA: lv_dest TYPE rfcdest.
  IF ls_task IS INITIAL.
    ev_status = abap_false.
    EXIT.
  ENDIF.

  SELECT SINGLE zdestination
  INTO lv_dest
  FROM zafc_conn
  WHERE zid_system = is_cust-zid_system.

  CALL FUNCTION 'Z_FM_CHECK_TIME' DESTINATION lv_dest
    EXPORTING
      iv_period = ls_task-zperiodo
    IMPORTING
      ev_status  = ev_status.
      ev_message = ev_message.

ENDFUNCTION.
