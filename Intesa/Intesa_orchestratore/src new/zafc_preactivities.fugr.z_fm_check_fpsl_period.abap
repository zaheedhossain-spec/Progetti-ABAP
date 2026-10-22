FUNCTION Z_FM_CHECK_FPSL_PERIOD .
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
* Verifica la disponibilità del periodo contabile FPSL
*
* Il modulo recupera il codice società, l'entità legale e la
* destinazione RFC a partire dal customizing dello step.
*
* Il periodo contabile viene determinato dal periodo del task e
* verificato sul sistema FPSL tramite la funzione remota
* Z_AFC_CHECK_FPSL_PERIOD.
*
* L'esito del controllo viene restituito tramite EV_STATUS. Se il
* periodo risulta chiuso, viene valorizzato il messaggio EV_MESSAGE.
*--------------------------------------------------------------------*

  DATA: lv_lentity TYPE char10,
        lv_bukrs   TYPE bukrs,
        lv_datum   TYPE sy-datum,
        lv_status  TYPE char1.

  CLEAR: lv_bukrs, lv_datum, lv_status.

  SELECT SINGLE zlent~bukrs AS bukrs, ztb~zvallegent AS zvallegent
    FROM zafc_lentity AS zlent
    INNER JOIN ztb_appl_if17_19 AS ztb ON zlent~zcompanybr = ztb~zcompanybr
    WHERE zlent~zlentity = @is_cust-zlentity
      AND ztb~zvariabile = 'C_CODE_ENTITY'
    INTO @DATA(ls_struct).

  SELECT SINGLE z~zdestination
    FROM zafc_conn AS z
    WHERE z~zid_system = @is_cust-zid_system
    INTO @DATA(lv_destination).

  SELECT SINGLE * INTO @DATA(ls_task)
        FROM zafc_task
        WHERE zid_transazione = @is_step-zid_transazione.

  lv_bukrs = ls_struct-bukrs.
  lv_datum = |{ ls_task-zperiodo }{ '01' }|.
  lv_lentity = |I17_{ ls_struct-zvallegent }|.

  CALL FUNCTION 'Z_AFC_CHECK_FPSL_PERIOD' DESTINATION lv_destination
    EXPORTING
      i_bukrs   = lv_bukrs
      i_datum   = lv_datum
      i_lentity = lv_lentity
    IMPORTING
      e_status = lv_status.

  ev_status = lv_status.

  IF lv_status = space.
*    ev_message = 'Periodo contabile chiuso'.
    MESSAGE e025(zafc_msg) INTO ev_message.
  ENDIF.

ENDFUNCTION.
