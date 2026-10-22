FUNCTION z_fm_check_qry_l3.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_STEP) TYPE  ZAFC_STEP
*"     REFERENCE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     REFERENCE(EV_STATUS) TYPE  ZAFC_DE_STATO_LOG
*"     REFERENCE(EV_MESSAGE) TYPE  ZAFC_DE_MESSAGE
*"----------------------------------------------------------------------


DATA lt_log TYPE STANDARD TABLE OF TBTC5.

CALL FUNCTION 'BP_JOBLOG_READ'
  EXPORTING
    jobcount              = is_step-zjobcount
    jobname                = is_step-zjobname
  TABLES
    joblogtbl             =  lt_log                " Job log inserimenti in formato lista
  EXCEPTIONS
    cant_read_joblog      = 1
    jobcount_missing      = 2
    joblog_does_not_exist = 3                " Log non trovato nel DB TEMSE
    joblog_is_empty       = 4                " Log vuoto
    joblog_name_missing   = 5
    jobname_missing       = 6                " Non è stato indicato il nome job
    job_does_not_exist    = 7                " Job già cancellato
    others                = 8
  .
CHECK sy-subrc = 0.
LOOP AT lt_log INTO DATA(ls_log).
  IF ls_log-text CS 'ID_RUN:'.
    DATA(lv_id_run) = replace( val = ls_log-msgv1 sub = 'ID_RUN:' with = '').
    CONDENSE lv_id_run NO-GAPS.
    EXIT.
  ENDIF.
ENDLOOP.
  SELECT *
    FROM ztb_qry_overview
    INTO TABLE @DATA(lt_overview)
      WHERE id_run = @lv_id_run.

IF sy-subrc <> 0.
    ev_status = zcl_afc_db=>cv_log_onhold.
*    ev_message = |Non esistono esiti per ID_RUN: { lv_id_run }|.
    MESSAGE e022(zafc_msg) WITH lv_id_run INTO ev_message.
    EXIT.
  ENDIF.

  IF line_exists( lt_overview[ esito = 'ERRORE' ] ). "Error
    ev_status = zcl_afc_db=>cv_log_onhold.
*    ev_message = |Errore esecuzione query { lt_overview[ esito = 'ERRORE' ]-query }|.
    MESSAGE e023(zafc_msg) WITH lt_overview[ esito = 'ERRORE' ]-query INTO ev_message.
    EXIT.
  ENDIF.

    IF line_exists( lt_overview[ esito = 'KO' ] ). "KO
    ev_status = zcl_afc_db=>cv_log_comp_err.
*    ev_message = |Verificare Dashboard controlli|.
    MESSAGE e024(zafc_msg) INTO ev_message.
    EXIT.
  ENDIF.

  IF line_exists( lt_overview[ esito = space ] ).
    ev_status = zcl_afc_db=>cv_log_wip.
    EXIT.
  ENDIF.

  IF line_exists( lt_overview[ zstato = icon_led_yellow ] ). "Warning
    ev_status = zcl_afc_db=>cv_log_comp_wrg.
    EXIT.
  ENDIF.

  IF lt_overview IS NOT INITIAL . "OK
    ev_status = zcl_afc_db=>cv_log_completed.
    EXIT.
  ENDIF.

ENDFUNCTION.
