FUNCTION Z_FM_FI_CHECK_PERIOD .
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IS_STEP) TYPE  ZAFC_STEP
*"     VALUE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     VALUE(EV_STATUS) TYPE  ABAP_BOOL
*"     VALUE(EV_MESSAGE) TYPE  ZAFC_DE_MESSAGE
*"----------------------------------------------------------------------

*--------------------------------------------------------------------*
* Verifica l'apertura del periodo contabile FI
*
* Il modulo recupera la destinazione RFC, il codice società e il periodo
* contabile associati allo step in elaborazione.
*
* Il periodo viene determinato dal periodo del task e verificato sul
* sistema FI tramite la funzione remota Z_AFC_CHECK_FI_PERIOD.
*
* L'esito del controllo viene restituito tramite EV_STATUS. Se il
* periodo risulta chiuso, viene valorizzato il messaggio EV_MESSAGE.
*--------------------------------------------------------------------*

  DATA: lv_dest   TYPE rfcdest,
        lv_bukrs  TYPE bukrs,
        lv_datum  TYPE sy-datum,
        lv_status TYPE char1.

  CLEAR: lv_dest,
         lv_bukrs,
         lv_datum,
         lv_status.

  SELECT SINGLE zdestination
    INTO lv_dest
    FROM zafc_conn
   WHERE zid_system = is_cust-zid_system.

  SELECT SINGLE bukrs INTO lv_bukrs
    FROM zafc_lentity
   WHERE zlentity = is_cust-zlentity.

  SELECT SINGLE * INTO @DATA(ls_task)
    FROM zafc_task
   WHERE zid_transazione = @is_step-zid_transazione.

  lv_datum = |{ ls_task-zperiodo }{ '01' }|.

  CALL FUNCTION 'Z_AFC_CHECK_FI_PERIOD' DESTINATION lv_dest
    EXPORTING
      i_bukrs  = lv_bukrs
      i_datum  = lv_datum
    IMPORTING
      e_status = lv_status.

  ev_status = lv_status.
  IF lv_status = space.
*    ev_message = 'Periodo contabile chiuso'.
    MESSAGE e025(zafc_msg) INTO ev_message.
  ENDIF.

ENDFUNCTION.
