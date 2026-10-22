FUNCTION Z_AFC_CHECK_JOB_LOG .
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(I_JOBNAME) TYPE  BTCJOB
*"     REFERENCE(I_JOBCOUNT) TYPE  BTCJOBCNT
*"  EXPORTING
*"     REFERENCE(E_STATUS) TYPE  CHAR1
*"     REFERENCE(E_MESSAGE) TYPE  CHAR120
*"     REFERENCE(E_ENDDATE) TYPE  DATS
*"     REFERENCE(E_ENDTIME) TYPE  T
*"----------------------------------------------------------------------

*--------------------------------------------------------------------*
* Verifica la presenza di errori nel job log
*
* Il modulo legge il job log associato al nome e al numero del job
* ricevuti in ingresso tramite la funzione standard BP_JOBLOG_READ.
*
* Se nel job log viene rilevato almeno un messaggio di tipo E, il
* modulo restituisce un esito negativo e valorizza il messaggio con il
* testo dell'errore rilevato.
*
* In assenza di messaggi di errore, il controllo viene considerato
* superato.
*--------------------------------------------------------------------*

** Check job log

  DATA: lv_status   TYPE tbtcjob-status,
        lv_jobcount TYPE tbtcjob-jobcount,
        lv_jobname  TYPE tbtcjob-jobname,
        lt_joblog   TYPE TABLE OF tbtc5,
        ls_joblog   TYPE tbtc5,
        lv_message  TYPE char120.

  CLEAR: e_status,
  e_message,
  lv_jobcount,
  lv_jobname,
  lv_status,
  lt_joblog,
  ls_joblog.

  lv_jobcount = i_jobcount.
  lv_jobname  = i_jobname.

  CALL FUNCTION 'BP_JOBLOG_READ'
    EXPORTING
      jobname               = lv_jobname
      jobcount              = lv_jobcount
    TABLES
      joblogtbl             = lt_joblog
    EXCEPTIONS
      cant_read_joblog      = 1
      jobcount_missing      = 2
      joblog_does_not_exist = 3
      joblog_is_empty       = 4
      jobname_missing       = 5
      job_does_not_exist    = 6
      OTHERS                = 7.

  IF sy-subrc <> 0.
* Implement suitable error handling here
    RETURN.
  ENDIF.

  e_enddate = VALUE #( lt_joblog[ msgid = '00' msgno = '517' ]-enterdate ).
  e_endtime = VALUE #( lt_joblog[ msgid = '00' msgno = '517' ]-entertime ).

  READ TABLE lt_joblog INTO ls_joblog WITH KEY msgtype = 'E'.

  IF sy-subrc = 0.
    MESSAGE ID ls_joblog-msgid
    TYPE 'E'
    NUMBER ls_joblog-msgno
    WITH ls_joblog-msgv1
    ls_joblog-msgv2
    ls_joblog-msgv3
    ls_joblog-msgv4
    INTO lv_message.

    e_status  = abap_true.   "KO
    e_message = lv_message.

  ELSE.
    e_status = abap_false.    "OK
  ENDIF.

ENDFUNCTION.
