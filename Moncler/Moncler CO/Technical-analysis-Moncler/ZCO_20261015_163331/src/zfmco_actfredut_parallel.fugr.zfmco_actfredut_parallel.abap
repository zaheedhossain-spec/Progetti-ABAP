FUNCTION zfmco_actfredut_parallel.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_SELECTION) TYPE  XSTRING
*"     VALUE(IV_CONTEXT) TYPE  XSTRING
*"  EXPORTING
*"     VALUE(EV_PAYLOAD) TYPE  XSTRING
*"     VALUE(EV_STATUS) TYPE  BAPI_MTYPE
*"     VALUE(EV_MESSAGE) TYPE  BAPI_MSG
*"----------------------------------------------------------------------
  DATA: lt_selection     TYPE STANDARD TABLE OF rsparams WITH DEFAULT KEY,
        lv_input_context TYPE xstring.

  CLEAR: ev_payload, ev_status, ev_message.
  ev_status = 'E'.
  FREE MEMORY ID 'ZACTP_CONTEXT'.
  FREE MEMORY ID 'ZACTP_RESULT'.
  TRY.
      IF iv_selection IS INITIAL OR iv_context IS INITIAL.
        ev_message = 'Missing selection or company calculation context'.
        RETURN.
      ENDIF.
      CALL TRANSFORMATION id SOURCE XML iv_selection
        RESULT selection = lt_selection.
      READ TABLE lt_selection WITH KEY selname = 'PA_WKR' kind = 'P'
        INTO DATA(ls_marker).
      IF sy-subrc <> 0 OR ls_marker-low <> 'X'.
        ev_message = 'Missing internal worker marker'.
        RETURN.
      ENDIF.
      lv_input_context = iv_context.
      EXPORT context = lv_input_context TO MEMORY ID 'ZACTP_CONTEXT'.


      SUBMIT zco_actfredut_paral_new
       WITH SELECTION-TABLE lt_selection
       AND RETURN.


      IMPORT payload = ev_payload status = ev_status message = ev_message
        FROM MEMORY ID 'ZACTP_RESULT'.
      IF sy-subrc <> 0 OR ev_payload IS INITIAL.
        ev_status = 'E'.
        ev_message =
          'Worker ended without result: inspect logs before any posting restart'.
      ENDIF.
    CATCH cx_root INTO DATA(lx_worker).
      ev_status = 'E'.
      ev_message = lx_worker->get_text( ).
      ROLLBACK WORK.
  ENDTRY.
  FREE MEMORY ID 'ZACTP_CONTEXT'.
  FREE MEMORY ID 'ZACTP_RESULT'.
ENDFUNCTION.
