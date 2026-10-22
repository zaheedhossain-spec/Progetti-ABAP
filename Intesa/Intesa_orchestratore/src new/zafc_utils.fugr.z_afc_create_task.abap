FUNCTION z_afc_create_task.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IV_ID_TRANSAZIONE) TYPE  ZAFC_DE_ID_TRANSAZIONE
*"     VALUE(IV_ID_TASK) TYPE  ZAFC_DE_TASKID
*"     VALUE(IV_LENTITY) TYPE  BUKRS
*"     VALUE(IV_PERIODO) TYPE  ZAFC_DE_PERIODO
*"  EXPORTING
*"     VALUE(ES_RETURN) TYPE  BAPIRET2
*"----------------------------------------------------------------------

  CLEAR: es_return.

  zcl_afc_db=>create_task(
    EXPORTING
      iv_id_task        =  iv_id_task                " ID Task
      iv_lentity        =  iv_lentity                " Società
      iv_periodo        =  iv_periodo                " Periodo Contabile
*      iv_id_transazione =  iv_id_transazione                " ID transazione
    EXCEPTIONS
      ex_inert_task     = 1                " Errore inserimento nuovo task
      ex_insert_step    = 2                " Errore inserimento Step
      OTHERS            = 3
  ).
  zcl_afc_db=>create_task(
    EXPORTING
      iv_id_task        =  iv_id_task                " ID Task
      iv_lentity        =  iv_lentity                " Società
      iv_periodo        =  iv_periodo                " Periodo Contabile
*      iv_referenceid    =                  " referenceID
*      iv_user           =                  " Indirizzo e-mail
*      iv_jobname        =                  " Job Name
*    IMPORTING
*      ev_id_transazione =                  " ID transazione
    EXCEPTIONS
      ex_inert_task     = 1                " Errore inserimento nuovo task
      ex_insert_step    = 2                " Errore inserimento Step
      OTHERS            = 3
  ).
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*   WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    es_return-type       = sy-msgty.
    es_return-id         = sy-msgid.
    es_return-number     = sy-msgno.
    es_return-message_v1 = sy-msgv1.
    es_return-message_v2 = sy-msgv2.
    es_return-message_v3 = sy-msgv3.
    es_return-message_v4 = sy-msgv4.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
      INTO es_return-message.
  ENDIF.


ENDFUNCTION.
