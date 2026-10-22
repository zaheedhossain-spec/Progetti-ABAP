FUNCTION z_afc_get_task.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IV_ID_TRANSAZIONE) TYPE  ZAFC_DE_ID_TRANSAZIONE
*"  EXPORTING
*"     VALUE(ES_STATO) TYPE  ZAFC_DE_STATO_LOG
*"     VALUE(ES_MESSAGE) TYPE  ZAFC_DE_MESSAGE
*"----------------------------------------------------------------------

  DATA(es_task) = zcl_afc_db=>get_task( iv_id_transazione = iv_id_transazione ).

  CLEAR: es_stato, es_message.
  es_stato   = es_task-zstato_logico.
  es_message = es_task-message.

ENDFUNCTION.
