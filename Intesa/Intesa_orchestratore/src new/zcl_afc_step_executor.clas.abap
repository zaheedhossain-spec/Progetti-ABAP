class ZCL_AFC_STEP_EXECUTOR definition
  public
  final
  create public .

public section.

  types:
    tv_percentage  TYPE p LENGTH 3 DECIMALS 2 .
  types:
    BEGIN OF ts_step_config,
        zid_system         TYPE zafc_step_cust-zid_system,
        z_step_type        TYPE zafc_step_cust-z_step_type,
        z_step_name        TYPE zafc_step_cust-z_step_name,
        z_step_variant     TYPE zafc_step_cust-z_step_variant,
        z_additional_param TYPE zafc_step_cust-z_additional_param,
        zid_transazione    TYPE zafc_de_id_transazione,
        zlentity           TYPE zafc_step-zlentity,
        zid_task           TYPE zafc_step-zid_task,
        zid_step           TYPE zafc_step-zid_step,
        rfcdest            TYPE rfcdest,
        uname              TYPE xubname,
      END OF ts_step_config .
  types:
    BEGIN OF ts_result,
        success     TYPE abap_bool,
        message     TYPE string,
        job_name    TYPE btcjob,
        job_count   TYPE btcjobcnt,
        chain_logid TYPE rspc_logid,
        data        TYPE dats,
        ora         TYPE uzeit,
        return_code TYPE sysubrc,
      END OF ts_result .

  class-methods EXECUTE
    importing
      value(IS_STEP_CONFIG) type TS_STEP_CONFIG
    exporting
      value(ES_RESULT) type TS_RESULT
      value(EV_STATUS) type ABAP_BOOL .
  class-methods CAN_START_BATCH
    importing
      value(IV_PERCENTAGE) type DEC6_2 default '0.80'
    exporting
      !EV_CAN_START type ABAP_BOOL .
  class-methods SEND_MAIL
    importing
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE optional
      !IV_ID_TASK type ZAFC_DE_TASKID optional .
  class-methods GET_RFC_DESTINATION
    importing
      value(IS_STEP_CONFIG) type TS_STEP_CONFIG
    returning
      value(EV_DESTSYST) type RFCDEST
    exceptions
      EX_DESTINATION_NOT_FOUND .
  class-methods CAN_START_BATCH_REMOTE
    importing
      value(IV_PERCENTAGE) type DEC6_2 default '0.80'
    exporting
      !EV_CAN_START type ABAP_BOOL .
  PROTECTED SECTION.
private section.

  class-data AS_RESULT type TS_RESULT .
  class-data AS_STEP_CONFIG type TS_STEP_CONFIG .

  class-methods EXECUTE_PRG .
  class-methods EXECUTE_FM .
  class-methods EXECUTE_CHAIN
    importing
      value(IV_SYNC) type RSPC_SYNCHRONOUS default SPACE
      value(IV_POLL) type RS_BOOL default SPACE
    exporting
      value(EV_STATUS) type ABAP_BOOL
    returning
      value(EV_LOGID) type RSPC_LOGID .
  class-methods EXECUTE_LOCAL .
  class-methods EXECUTE_REMOTE .
  class-methods ADD_EMAIL_BODY_LINE
    importing
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE optional
      !IV_ID_TASK type ZAFC_DE_TASKID optional
      !IV_MESSAGGIO type CHAR255 optional
    changing
      !CT_BODY type BCSY_TEXT optional .
  class-methods EXECUTE_DTP
    exporting
      !EV_STATUS type ABAP_BOOL
    returning
      value(EV_LOGID) type RSPC_LOGID .
ENDCLASS.



CLASS ZCL_AFC_STEP_EXECUTOR IMPLEMENTATION.


METHOD add_email_body_line.

*--------------------------------------------------------------------*
* Costruisce e aggiunge al corpo dell'e-mail una riga contenente
* gli identificativi del task, il periodo contabile, lo stato logico
* e l'eventuale messaggio associato.
*
* Il task viene recuperato tramite ID transazione e ID task.
*--------------------------------------------------------------------*

  DATA: lv_line   TYPE so_text255,
        lv_status TYPE so_text255,
        ls_task   TYPE zafc_task.

  "Recupero dettagli task
  TRY.
      ls_task = zcl_afc_db=>get_task( iv_id_transazione = iv_id_transazione
                                        iv_id_task = iv_id_task ).
    CATCH cx_root.
      CLEAR ls_task.
  ENDTRY.

  "Testo status da ZSTATO_LOGICO
  CLEAR lv_status.
  CASE ls_task-zstato_logico.
    WHEN '0'. lv_status = 'New.'.
    WHEN '1'. lv_status = 'Work in Progress - WIP.'.
    WHEN '2'. lv_status = 'Completed.'.
    WHEN '3'. lv_status = 'Completed with warnings.'.
    WHEN '4'. lv_status = 'Completed with error.'.
    WHEN '5'. lv_status = 'On-hold.'.
    WHEN OTHERS.
      CONCATENATE 'Unknown status (' ls_task-zstato_logico ')' INTO lv_status.
  ENDCASE.

  "Riga base: ID transazione | ID task | Periodo | Status
  CLEAR lv_line.

  CONCATENATE 'ID transazione'
  iv_id_transazione
  '| ID Task'
  iv_id_task
  '| Periodo Contabile'
  ls_task-zperiodo
  '| Stato'
  lv_status
  INTO lv_line
  SEPARATED BY space.

  "Accodo eventuale messaggio
  IF iv_messaggio IS NOT INITIAL.
    CONCATENATE lv_line ' ' iv_messaggio INTO lv_line.
  ENDIF.

  APPEND lv_line TO ct_body.

ENDMETHOD.


  METHOD can_start_batch.

*--------------------------------------------------------------------*
* Verifica la disponibilità di processi batch per l'avvio di una nuova
* elaborazione.
*
* Il metodo conta i work process di tipo batch disponibili e i job
* attualmente in esecuzione, quindi determina se il numero di job
* attivi più il peso del nuovo step (PRG=1, CHAIN=3) è inferiore
* alla percentuale massima di utilizzo consentita.
*--------------------------------------------------------------------*

    DATA: lt_wplist       TYPE TABLE OF wpinfo,
          lv_total_btc_wp TYPE i VALUE 0,
          lv_running_jobs TYPE i VALUE 0,
          lv_max_usable   TYPE i VALUE 0,
          lv_required     TYPE i VALUE 0.

    ev_can_start = abap_false.

    CASE as_step_config-z_step_type.
      WHEN 'PRG'.
        lv_required = 1.

      WHEN 'CHAIN'.
        lv_required = 3.

      WHEN OTHERS.
        ev_can_start = abap_true.
        RETURN.
    ENDCASE.

    CALL FUNCTION 'TH_WPINFO'
      TABLES
        wplist = lt_wplist
      EXCEPTIONS
        OTHERS = 1.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    LOOP AT lt_wplist INTO DATA(ls_wplist) WHERE wp_typ = 'BTC'.
      lv_total_btc_wp = lv_total_btc_wp + 1.
    ENDLOOP.

    IF lv_total_btc_wp = 0.
      RETURN.
    ENDIF.

    SELECT COUNT(*)
      FROM tbtco
      WHERE status = 'R'
    INTO @lv_running_jobs.

    lv_max_usable = trunc( lv_total_btc_wp * iv_percentage ).

    IF lv_running_jobs + lv_required <= lv_max_usable.
      ev_can_start = abap_true.
    ELSE.
      ev_can_start = abap_false.
    ENDIF.

  ENDMETHOD.


  METHOD can_start_batch_remote.

    ev_can_start = abap_false.

    CALL FUNCTION 'Z_AFC_CAN_START_BATCH'
      DESTINATION as_step_config-rfcdest
      EXPORTING
        iv_percentage = iv_percentage
      IMPORTING
        ev_can_start  = ev_can_start.

  ENDMETHOD.


METHOD execute.

*--------------------------------------------------------------------*
* Avvia l'esecuzione dello step in modalità locale o remota.
*
* La modalità di esecuzione viene determinata dalla presenza della
* destinazione RFC nella configurazione dello step. Il risultato
* dell'elaborazione viene restituito al chiamante.
*--------------------------------------------------------------------*

  CLEAR as_result.

  as_step_config = is_step_config.

  IF as_step_config-rfcdest IS INITIAL.
    execute_local( ).
  ELSE.
    execute_remote(  ).
  ENDIF.

  es_result = as_result.

ENDMETHOD.


METHOD execute_chain.

*--------------------------------------------------------------------*
* Avvia una process chain SAP e ne restituisce l'identificativo di log.
*
* La chain viene eseguita localmente quando non è configurata una
* destinazione RFC; in caso contrario viene avviata sul sistema remoto.
* Il metodo aggiorna inoltre l'esito e il codice di ritorno
* dell'operazione.
*--------------------------------------------------------------------*

  DATA lv_chain TYPE rspc_chain.
  DATA lv_dest  TYPE rfcdest.

  lv_chain = as_step_config-z_step_name.

  IF as_step_config-rfcdest IS INITIAL.

    CALL FUNCTION 'RSPC_API_CHAIN_START'
      EXPORTING
        i_chain       = lv_chain
        i_synchronous = iv_sync
        i_noplan      = 'X'
        i_poll        = iv_poll
      IMPORTING
        e_logid       = as_result-chain_logid
      EXCEPTIONS
        failed        = 1
        OTHERS        = 2.

  ELSE.

    CALL FUNCTION 'RSPC_API_CHAIN_START'
      DESTINATION as_step_config-rfcdest
      EXPORTING
        i_chain       = lv_chain
        i_synchronous = iv_sync
        i_noplan      = 'X'
        i_poll        = iv_poll
      IMPORTING
        e_logid       = as_result-chain_logid
      EXCEPTIONS
        failed        = 1
        OTHERS        = 2.

  ENDIF.

  as_result-return_code = sy-subrc.
  as_result-success = COND #( WHEN sy-subrc IS INITIAL THEN abap_true ELSE abap_false ).
  as_result-data      = sy-datum.
  as_result-ora       = sy-uzeit.
  ev_status = as_result-success.
  ev_logid = as_result-chain_logid.

ENDMETHOD.


  METHOD execute_dtp.

    DATA: lv_dtp TYPE rsbkdtpnm.

    lv_dtp = as_step_config-z_step_name.

** Avvio DTP
    CALL FUNCTION 'Z_AFC_START_DTP'
      EXPORTING
        iv_dtp        = lv_dtp
      IMPORTING
        ev_logid      = as_result-chain_logid
      EXCEPTIONS
        error_message = 1
        OTHERS        = 2.

    as_result-return_code = sy-subrc.
    as_result-success = COND #( WHEN sy-subrc IS INITIAL THEN abap_true ELSE abap_false ).
    as_result-data      = sy-datum.
    as_result-ora       = sy-uzeit.
    ev_status = as_result-success.
    ev_logid  = as_result-chain_logid.

  ENDMETHOD.


METHOD execute_fm.

*--------------------------------------------------------------------*
* Esegue una function module configurata come step.
*
* Il nome della function module viene determinato dalla configurazione
* dello step e utilizzato per avviare l'elaborazione prevista.
*--------------------------------------------------------------------*

  CALL FUNCTION as_step_config-z_step_name.

ENDMETHOD.


METHOD execute_local.

*--------------------------------------------------------------------*
* Esegue localmente lo step in base alla tipologia configurata.
*
* Il metodo inoltra l'elaborazione al metodo specifico per programmi,
* function module o process chain.
*--------------------------------------------------------------------*

  CASE as_step_config-z_step_type.

    WHEN 'PRG'.

      execute_prg( ).

    WHEN 'FM'.

      execute_fm( ).

    WHEN 'CHAIN'.

      execute_chain( ).

    WHEN 'PAPM'.

      execute_prg( ).

    WHEN OTHERS.

  ENDCASE.

ENDMETHOD.


METHOD execute_prg.

*--------------------------------------------------------------------*
* Pianifica l'esecuzione locale di un programma ABAP come job batch.
*
* Il metodo apre il job, esegue il programma con l'eventuale variante
* configurata, lo avvia immediatamente e restituisce i dati identificativi
* del job insieme all'esito dell'operazione.
*--------------------------------------------------------------------*

  DATA:
    lv_jobname  TYPE tbtcjob-jobname,
    lv_jobcount TYPE tbtcjob-jobcount,
    lv_rc       TYPE SYST_SUBRC.

  lv_jobname = |ZAFC_{  as_step_config-zlentity }_{ as_step_config-zid_task }_{ as_step_config-zid_step }|.

  CALL FUNCTION 'JOB_OPEN'
    EXPORTING
      jobname  = lv_jobname
    IMPORTING
      jobcount = lv_jobcount
    EXCEPTIONS
      OTHERS   = 1.

  IF sy-subrc <> 0.
    as_result-return_code = sy-subrc.
    MESSAGE e002(zafc_msg) INTO as_result-message.
    RETURN.
  ENDIF.

      IF as_step_config-z_step_variant IS INITIAL.

        SUBMIT (as_step_config-z_step_name)
          VIA JOB lv_jobname
          NUMBER lv_jobcount
          AND RETURN.

      ELSE.

        CALL FUNCTION 'RS_VARIANT_EXISTS'
          EXPORTING
            report           = CONV RALDB_REPO( as_step_config-z_step_name )
            variant          = CONV RALDB_VARI( as_step_config-z_step_variant )
          IMPORTING
            r_c              = lv_rc
          EXCEPTIONS
            not_exist        = 1
            object_not_found = 2
            OTHERS           = 3.

       IF lv_rc <> 0.
          MESSAGE e033(zafc_msg) WITH as_step_config-z_step_variant INTO as_result-message.
          as_result-success = abap_false.
          RETURN.
       ENDIF.

        SUBMIT (as_step_config-z_step_name)
          VIA JOB lv_jobname
          NUMBER lv_jobcount
          USING SELECTION-SET as_step_config-z_step_variant
          AND RETURN.

      ENDIF.


  CALL FUNCTION 'JOB_CLOSE'
    EXPORTING
      jobname   = lv_jobname
      jobcount  = lv_jobcount
      strtimmed = abap_true
    EXCEPTIONS
      OTHERS    = 1.

  as_result-job_count = lv_jobcount.
  as_result-job_name  = lv_jobname.
  as_result-data      = sy-datum.
  as_result-ora       = sy-uzeit.
  as_result-return_code = sy-subrc.
  as_result-success = abap_true.

ENDMETHOD.


METHOD execute_remote.

*--------------------------------------------------------------------*
* Esegue lo step su un sistema remoto tramite RFC.
*
* Per gli step di tipo PRG richiama la funzione remota di sottomissione
* del job; per le process chain utilizza la logica di esecuzione
* specifica. Le tipologie non supportate vengono segnalate come errore.
*--------------------------------------------------------------------*

  CASE as_step_config-z_step_type.
    WHEN 'PRG'.
      DATA: lv_data     TYPE sy-datum,
            lv_ora      TYPE sy-uzeit,
            lv_jobname  TYPE btcjob,
            lv_jobcount TYPE btcjobcnt.

      CALL FUNCTION 'Z_AFC_SUBMIT_JOB'
        DESTINATION as_step_config-rfcdest
        EXPORTING
          iv_prg_name = as_step_config-z_step_name
          iv_variant  = as_step_config-z_step_variant
          iv_lentity  = as_step_config-zlentity
          iv_zid_task = as_step_config-zid_task
          iv_zid_step = as_step_config-zid_step
          iv_uname    = as_step_config-uname
        IMPORTING
          ev_data     = lv_data
          ev_ora      = lv_ora
          ev_jobcount = lv_jobcount
          ev_jobname  = lv_jobname.

      as_result = VALUE #( data = lv_data
                           ora  = lv_ora
                           job_count = lv_jobcount
                           job_name = lv_jobname
                           return_code = sy-subrc
                           success = COND #( WHEN sy-subrc IS INITIAL THEN abap_true ) ).

    WHEN 'CHAIN'.

      execute_chain( ).

    WHEN OTHERS.

      as_result-success = abap_false.
      as_result-return_code = 4.

      MESSAGE e003(zafc_msg) WITH as_step_config-z_step_type INTO as_result-message.

  ENDCASE.
ENDMETHOD.


METHOD get_rfc_destination.

*--------------------------------------------------------------------*
* Recupera la destinazione RFC associata al sistema dello step.
*
* Il metodo legge la destinazione dalla tabella ZAFC_CONN utilizzando
* l'identificativo del sistema. Se la configurazione non viene trovata,
* solleva l'eccezione EX_DESTINATION_NOT_FOUND.
*--------------------------------------------------------------------*

  SELECT SINGLE z~zdestination
    FROM zafc_conn AS z
    WHERE z~zid_system = @is_step_config-zid_system
    INTO @DATA(lv_destination).

  ev_destsyst = lv_destination.

  IF sy-subrc <> 0.
    RAISE ex_destination_not_found.
  ENDIF.

ENDMETHOD.


METHOD send_mail.

*--------------------------------------------------------------------*
* Invia una notifica e-mail relativa a un task.
*
* Il metodo costruisce l'oggetto e il corpo del messaggio utilizzando
* gli identificativi del task e i relativi dati applicativi, quindi
* inoltra l'e-mail ai destinatari configurati tramite il gestore
* delle comunicazioni.
*--------------------------------------------------------------------*

  DATA: o_email_manager       TYPE REF TO zcl_email_manager,
        o_customizing_manager TYPE REF TO zcl_customizing_manager,
        lv_enable_email       TYPE zde_tab_reference,
        lv_messaggio          TYPE char255,
        lt_body               TYPE soli_tab,
        lv_subject            TYPE so_obj_des,
        lt_recipient          TYPE zcl_email_manager=>ty_tb_email_addr.

  CREATE OBJECT o_email_manager.

  CALL METHOD zcl_afc_step_executor=>add_email_body_line
    EXPORTING
      iv_id_transazione = iv_id_transazione && ''
      iv_id_task        = iv_id_task && ''
      iv_messaggio      = lv_messaggio && ''
    CHANGING
      ct_body           = lt_body.

  CONCATENATE iv_id_transazione iv_id_task INTO lv_subject SEPARATED BY space.

  APPEND VALUE #( email_addr = 'zaheed.hossain@pwc.com' )          TO lt_recipient.
  APPEND VALUE #( email_addr = 'mirco.zilio@pwc.com' )             TO lt_recipient.
  APPEND VALUE #( email_addr = 'stefano.moretton@pwc.com' )        TO lt_recipient.
  APPEND VALUE #( email_addr = 'mpikas.flavien.oparah@pwc.com' )   TO lt_recipient.

  CALL METHOD o_email_manager->send_email
    EXPORTING
      iv_subject   = lv_subject
      iv_type      = 'RAW'        "Documento editor SAP
      it_body      = lt_body
      iv_sender    = 'USR_TECH'
      it_recipient = lt_recipient.

ENDMETHOD.
ENDCLASS.
