class ZCL_AFC_STEP definition
  public
  final
  create public .

public section.

  data AS_AFC_STEP_CUST type ZAFC_STEP_CUST .
  data AS_AFC_TASK type ZAFC_TASK .
  data AV_MESSAGE type ZAFC_DE_MESSAGE .

  class-methods FACTORY
    importing
      value(IS_AFC_STEP) type ZAFC_STEP
    returning
      value(EO_INSTANCE) type ref to ZCL_AFC_STEP .
  methods GET_CUSTOMIZING_STEP
    returning
      value(RS_AFC_STEP_CUST) type ZAFC_STEP_CUST .
  methods GET_STEP
    returning
      value(RS_AFC_STEP) type ZAFC_STEP .
  methods GET_STATO_TECNICO
    returning
      value(EV_STATO_TECNICO) type ZAFC_DE_STATO_TEC .
  methods GET_STATO_LOGICO
    returning
      value(EV_STATO_LOGICO) type ZAFC_DE_STATO_LOG .
*      value(EV_STATO_LOGICO) type ZAFC_DE_STATO_LOG .
  methods LOG_STEP .
  methods UPDATE_STATO_LOGICO
    importing
      value(IV_AFC_STATO_LOGIC) type ZAFC_DE_STATO_LOG
      !IV_MESSAGE type ZAFC_DE_MESSAGE optional .
  methods UPDATE_STATO_TECNICO
    importing
      value(IV_AFC_STATO_TECH) type ZAFC_DE_STATO_TEC
      !IV_MESSAGE type ZAFC_DE_MESSAGE optional .
  methods CHECK_TIME_OUT .
  methods INITIAL_CHECK
    returning
      value(RV_STATUS) type ABAP_BOOL .
  methods PRE_ACTIVITIES
    returning
      value(RV_RESULT) type ABAP_BOOL .
  methods SUBMIT .
  methods POST_ACTIVITIES
    returning
      value(RV_RESULT) type ABAP_BOOL .
  methods FINAL_CHECK .
  methods SYNC_AFC_TASK .
  methods SYNC_AFC_STEP
    importing
      !IV_MESSAGE type ZAFC_DE_MESSAGE optional .
  methods CONSTRUCTOR
    importing
      value(IS_AFC_STEP) type ZAFC_STEP .
  methods UPDATE_EXEC_ENDTIME
    importing
      !IV_DATA type ZAFC_DATA_F
      !IV_ORA type ZAFC_ORA_F .
protected section.
private section.

  data AS_AFC_STEP type ZAFC_STEP .

  methods CHECK_TWINS
    importing
      !IV_LENTITY type BUKRS
      !IV_ID_TASK type ZAFC_DE_TASKID
      !IV_PERIODO type ZAFC_DE_PERIODO
    returning
      value(RT_STATUS) type ABAP_BOOL .
  methods SPECIAL_FUNCTION
    returning
      value(RV_STATUS) type ABAP_BOOL .
  methods VALIDATE_PREREQUISITES
    returning
      value(RV_STATUS) type ABAP_BOOL .
  methods VALIDATE_PREDECESSOR
    returning
      value(RV_CHECK) type ABAP_BOOL .
  methods VALIDATE_PARALLELISM
    returning
      value(RV_CHECK) type ABAP_BOOL .
  methods VALIDATE_EXECUTION_MONTH
    returning
      value(RV_VALID) type ABAP_BOOL .
  methods RETRY_ON_FAILURE .
  methods RESET .
  methods LOAD_DATA .
  methods CHECK_JOB_LOG .
  methods UPDATE_STATO_STEP
    importing
      !IV_STATO_TECNICO type ZAFC_DE_STATO_TEC optional
      !IV_STATO_LOGICO type ZAFC_DE_STATO_LOG optional
      !IV_MESSAGE type ZAFC_DE_MESSAGE optional .
  methods RESET_STEP .
ENDCLASS.



CLASS ZCL_AFC_STEP IMPLEMENTATION.


  METHOD check_job_log.

*--------------------------------------------------------------------*
* Verifica il log del job associato allo step
*
* Il metodo controlla il log del job eseguito dallo step tramite la
* funzione Z_AFC_CHECK_JOB_LOG.
*
* Per gli step di tipo PRG associati a un sistema remoto, il controllo
* viene eseguito tramite la destinazione RFC configurata. Per gli altri
* step, la funzione viene richiamata localmente.
*
* Se dal controllo emerge un'anomalia, lo step viene impostato nello
* stato logico ON HOLD e il messaggio restituito dal job log viene
* registrato tramite UPDATE_STATO_LOGICO.
*--------------------------------------------------------------------*

** -->> CHECK job LOG se tipo prg (locale o remoto) se messggi "E" stato logico onhold e primo messaggio del joblog
    DATA: lv_message   TYPE zafc_de_message,
          lv_status    TYPE abap_bool,
          lv_stato_log TYPE zafc_de_stato_log.

    DATA: ls_conf TYPE zcl_afc_step_executor=>ts_step_config.

    CLEAR: lv_message, lv_status, lv_stato_log, ls_conf.

    CHECK as_afc_step_cust-z_step_type = 'PRG'.

    zcl_afc_db=>get_rfc_destination(
      EXPORTING
        iv_id_system             =  as_afc_step_cust-zid_system
      IMPORTING
        ev_desination            =  DATA(lv_dest)
        ev_error                 =  DATA(lv_dest_err)
    ).

    IF lv_dest_err IS NOT INITIAL.
      update_stato_logico(
        EXPORTING
          iv_afc_stato_logic = zcl_afc_db=>cv_log_onhold
          iv_message         = lv_dest_err
      ).

      EXIT.
    ENDIF.

    IF lv_dest IS NOT INITIAL.

      CALL FUNCTION 'Z_AFC_CHECK_JOB_LOG'
        DESTINATION lv_dest
        EXPORTING
          i_jobname  = as_afc_step-zjobname
          i_jobcount = as_afc_step-zjobcount
        IMPORTING
          e_status   = lv_status
          e_message  = lv_message.

    ELSE.

      CALL FUNCTION 'Z_AFC_CHECK_JOB_LOG'
        EXPORTING
          i_jobname  = as_afc_step-zjobname
          i_jobcount = as_afc_step-zjobcount
        IMPORTING
          e_status   = lv_status
          e_message  = lv_message.

    ENDIF.

    IF lv_status = abap_true.

      lv_stato_log = zcl_afc_db=>cv_log_onhold.

      update_stato_logico( iv_afc_stato_logic = lv_stato_log iv_message = lv_message ).

    ENDIF.

  ENDMETHOD.


METHOD check_time_out.

*--------------------------------------------------------------------*
* Verifica il timeout di elaborazione dello step
*
* Il metodo calcola il tempo trascorso dall'avvio dello step e lo
* confronta con il timeout configurato nel customizing per lo stesso.
*
* Il controllo viene eseguito per gli step di tipo PRG e PAPM, solo se
* è stato configurato un valore di timeout maggiore di zero.
*
* Se il timeout viene superato, lo step viene posto in stato tecnico e
* logico ON HOLD e viene registrato il messaggio "raggiunto timeout".
* In caso contrario, gli stati tecnico e logico vengono reimpostati a
* NEW, consentendo la successiva rielaborazione dello step.
*--------------------------------------------------------------------*

** metodo timeout stesso calcolo di zcl_afc_task_checker->timeout, se superiamo tempo timeout mettiamo stato logico e tecnico ON hold (messaggio "raggiunto timeout")
** altrimenti continuiamo con la logica attuale di impostare il tecnico a new (in modo che venga rielaborato)

  DATA: lv_date_1     TYPE aldate,
        lv_time_1     TYPE altime,
        lv_date_2     TYPE aldate,
        lv_time_2     TYPE altime,
        lv_seconds    TYPE int4,
        lv_hours      TYPE int4,
        lv_update_new TYPE abap_bool..

  DATA(ls_step) = get_step( ).

  IF as_afc_step_cust-z_step_timeout > 0.

*     Verifica se supera il numero massimo di ore consentite
    IF as_afc_step_cust-z_step_type = 'PRG'
    OR as_afc_step_cust-z_step_type = 'PAPM'.

      lv_date_1 = sy-datum.
      lv_time_1 = sy-uzeit.
      lv_date_2 = ls_step-zdata.
      lv_time_2 = ls_step-zora.

      CALL FUNCTION 'SALP_SM_CALC_TIME_DIFFERENCE'
        EXPORTING
          date_1  = lv_date_1
          time_1  = lv_time_1
          date_2  = lv_date_2
          time_2  = lv_time_2
        IMPORTING
          seconds = lv_seconds.

      lv_hours = lv_seconds / 3600.

      IF lv_hours > as_afc_step_cust-z_step_timeout.

        MESSAGE e013(zafc_msg) INTO DATA(lv_mex) .
        update_stato_step(
          EXPORTING
            iv_stato_tecnico = zcl_afc_db=>cv_tec_onhold                 " Stato tecnico
            iv_stato_logico  = zcl_afc_db=>cv_log_onhold                 " Stato logico
            iv_message       = conv #( lv_mex )                 " Messaggio Warning/error
        ).

      ELSE.

        lv_update_new = abap_true.

      ENDIF.

    ENDIF.

  ELSE.

    lv_update_new = abap_true.

  ENDIF.
  IF lv_update_new = abap_true.

        MESSAGE e026(ZAFC_MSG) INTO DATA(lv_message).
        update_stato_step(
          EXPORTING
            iv_stato_tecnico = zcl_afc_db=>cv_tec_new                 " Stato tecnico
            iv_stato_logico  = zcl_afc_db=>cv_log_new                 " Stato logico
            iv_message  = conv #( lv_message ) "'Riciclo Step'
        ).

  ENDIF.

ENDMETHOD.


METHOD check_twins.

  rt_status = abap_true.  " abap_true = non esistono task gemelli, controllo ok

*  "Converto i valori singoli in range
*  DATA: lr_lentity TYPE zcl_afc_db=>tyr_lentity,
*        lr_id_task TYPE zcl_afc_db=>tyr_id_task,
*        lr_periodo TYPE zcl_afc_db=>tyr_periodo.
*
*  lr_lentity = VALUE #( ( sign = 'I' option = 'EQ' low = iv_lentity ) ).
*  lr_id_task = VALUE #( ( sign = 'I' option = 'EQ' low = iv_id_task ) ).
*  lr_periodo = VALUE #( ( sign = 'I' option = 'EQ' low = iv_periodo ) ).
*
*  "Chiamo il metodo di zcl_afc_db e mi faccio restituire la tabella
*  DATA(lt_task) = zcl_afc_db=>get_task_list(
*    ir_lentity = lr_lentity
*    ir_id_task = lr_id_task
*    ir_periodo = lr_periodo
*  ).
*
*  IF lines( lt_task ) > 0.
*    MESSAGE e035(zafc_msg) WITH iv_id_task INTO DATA(lv_message).
*    update_stato_step(
*      EXPORTING
*        iv_stato_tecnico = zcl_afc_db=>cv_tec_ok                 " Stato tecnico
*        iv_stato_logico  = zcl_afc_db=>cv_log_completed          " Stato logico
*        iv_message       = CONV #( lv_message ) "Task gemello di & gia' eseguito
*      ).
*    rt_status = abap_false. " abap_false = esistono task gemelli, controllo ko
*  ENDIF.


ENDMETHOD.


  METHOD constructor.

  as_afc_step = is_afc_step.

  me->load_data( ).

  ENDMETHOD.


  METHOD factory.

    " Istanzia la classe con i parametri ricevuti
    CREATE OBJECT eo_instance
      EXPORTING
        is_afc_step    = is_afc_step.

  ENDMETHOD.


  METHOD final_check.

*--------------------------------------------------------------------*
* Esegue i controlli finali dello step
*
* Il metodo verifica il log del job e completa l'elaborazione dello
* step tramite le attività successive configurate.
*
* Se lo step termina nello stato logico COMPLETED WITH ERROR, viene
* avviata la procedura di retry prevista per la gestione dell'errore.
*--------------------------------------------------------------------*

** -->> CHECK job LOG se tipo prg (locale o remoto) se messggi "E" stato logico onhold e primo messaggio del joblog
    check_job_log( ).

    IF get_stato_logico( ) <> zcl_afc_db=>cv_log_onhold.

      post_activities( ).

    ENDIF.
*   Il retry va fatto solamente quando ho lo step nello stato logico KO.
    IF get_stato_logico( ) EQ zcl_afc_db=>cv_log_comp_err.

      retry_on_failure( ).

    ENDIF.

  ENDMETHOD.


  METHOD get_customizing_step.

*--------------------------------------------------------------------*
* Restituisce il customizing dello step
*--------------------------------------------------------------------*

    rs_afc_step_cust = as_afc_step_cust.

  ENDMETHOD.


  METHOD get_stato_logico.

*--------------------------------------------------------------------*
* Restituisce lo stato logico dello step
*--------------------------------------------------------------------*

    ev_stato_logico = as_afc_step-zstato_logico.

  ENDMETHOD.


  METHOD GET_STATO_TECNICO.

*--------------------------------------------------------------------*
* Restituisce lo stato tecnico dello step
*--------------------------------------------------------------------*

    ev_stato_tecnico = as_afc_step-zstato_tecnico.

  ENDMETHOD.


  METHOD get_step.

*--------------------------------------------------------------------*
* Restituisce i dati dello step
*--------------------------------------------------------------------*

    rs_afc_step = as_afc_step.

  ENDMETHOD.


  METHOD initial_check.

*--------------------------------------------------------------------*
* Esegue i controlli preliminari dello step
*
* Il metodo verifica in sequenza il rispetto delle propedeuticità e
* l'esito delle attività preliminari dello step.
*--------------------------------------------------------------------*

   "Se abap_true = OK, se abap_false = KO
    rv_status = abap_false.

    CHECK validate_prerequisites( ).

    CHECK pre_activities( ).

*    CHECK special_function( ).

    rv_status = abap_true.

  ENDMETHOD.


  METHOD load_data.

*--------------------------------------------------------------------*
* Carica i dati necessari per la gestione dello step AFC
*
* Il metodo recupera il customizing associato allo step corrente
* tramite l'ID dello step e l'entità legale.
*
* Se i dati del task non sono già presenti nell'istanza, il metodo
* recupera anche il task associato alla transazione e all'ID task
* dello step.
*--------------------------------------------------------------------*

    as_afc_step_cust = zcl_afc_db=>get_customizing_step( iv_id_step   = as_afc_step-zid_step
                                                           iv_lentity   = as_afc_step-zlentity ).

    IF as_afc_task IS INITIAL.
      as_afc_task =  zcl_afc_db=>get_task( iv_id_transazione = as_afc_step-zid_transazione
                                             iv_id_task        = as_afc_step-zid_task ).
    ENDIF.

  ENDMETHOD.


  method LOG_STEP.
  endmethod.


  METHOD post_activities.

*--------------------------------------------------------------------*
* Esegue le attività successive all'elaborazione dello step
*
* Se configurata, viene richiamata la funzione di post-check definita
* nel customizing dello step. La funzione verifica l'esito logico
* dell'elaborazione e restituisce il risultato del controllo insieme
* all'eventuale messaggio.
*
* In base all'esito del post-check, lo step viene impostato nello stato
* logico COMPLETED, COMPLETED WITH WARNINGS oppure COMPLETED WITH ERROR.
* La scelta tra warning ed errore dipende dalla tipologia di errore
* definita nel customizing dello step.
*
* Il nuovo stato logico e il messaggio del post-check vengono quindi
* aggiornati e sincronizzati tramite UPDATE_STATO_LOGICO.
*--------------------------------------------------------------------*

    DATA: lv_stato_log TYPE zafc_de_stato_log,
          lv_funcname  TYPE rs38l-name,
          lv_status    TYPE abap_bool,
          lv_message   TYPE zafc_de_message.

    rv_result = abap_true.

    IF me->as_afc_step_cust-z_step_post_check IS NOT INITIAL.

      CASE as_afc_step_cust-z_step_status_mode.

        WHEN 'FM'.
          " Logica FM

          lv_funcname = me->as_afc_step_cust-z_step_post_check.
          CALL FUNCTION 'FUNCTION_EXISTS'
            EXPORTING
              funcname           = lv_funcname
            EXCEPTIONS
              function_not_exist = 1
              OTHERS             = 2.

          IF sy-subrc <> 0.
            lv_stato_log = zcl_afc_db=>cv_log_onhold.

            MESSAGE e016(ZAFC_MSG) WITH lv_funcname INTO lv_message.

          ELSE.
            CALL FUNCTION me->as_afc_step_cust-z_step_post_check
              EXPORTING
                is_step    = me->as_afc_step
                is_cust    = me->as_afc_step_cust
              IMPORTING
                ev_status  = lv_status    " RITORNA TRUE E FALSE, RV_RESULT
                ev_message = lv_message.

            lv_stato_log = lv_status.

          ENDIF.
        WHEN 'QRY'.
          " Logica Query
          DATA(ls_qry_res) = zcl_afc_query=>execute(
            iv_query_id = me->as_afc_step_cust-z_step_post_check
            iv_id_transazione = me->as_afc_step-zid_transazione
            iv_id_step = me->as_afc_step-zid_step
          ).

          CASE ls_qry_res-esito.
            WHEN 'ERROR'.
              rv_result = abap_false.
              lv_stato_log = zcl_afc_db=>cv_log_onhold.
              lv_message = ls_qry_res-message.
            WHEN 'OK'.
              lv_stato_log = zcl_afc_db=>cv_log_completed.
            WHEN 'KO'.
              lv_stato_log = zcl_afc_db=>cv_log_comp_err.
              lv_message = ls_qry_res-message.
          ENDCASE.


        WHEN OTHERS.
          lv_stato_log = zcl_afc_db=>cv_log_completed.
      ENDCASE.
    ELSE.
      lv_stato_log = zcl_afc_db=>cv_log_completed.
    ENDIF.

    update_exec_endtime(
        iv_data = sy-datum       " Data fine Step
        iv_ora  = sy-uzeit       " Ora fine Step
    ).

    update_stato_logico( iv_afc_stato_logic =  lv_stato_log iv_message = lv_message ).

  ENDMETHOD.


METHOD pre_activities.

*--------------------------------------------------------------------*
* Esegue le attività preliminari dello step
*
* Se configurata, viene richiamata la funzione di pre-check definita
* nel customizing dello step: la funzione riceve i dati dello step e
* il relativo customizing e restituisce l'esito del controllo insieme
* all'eventuale messaggio.
*
* In base all'esito del pre-check, lo step viene impostato nello stato
* tecnico READY, se il controllo è superato, oppure ON HOLD in caso di
* esito negativo.
*
* Il nuovo stato tecnico e il messaggio restituito dal controllo vengono
* quindi salvati nella tabella ZAFC_STEP tramite UPDATE_STATO_STEP.
*--------------------------------------------------------------------*

  DATA: lv_message   TYPE zafc_de_message,
        lv_funcname  TYPE rs38l-name,
        lv_status    TYPE abap_bool,
        lv_dest      TYPE rfcdest,
        lv_uname     TYPE uname,
        lv_stato_log TYPE zafc_de_stato_log,
        lv_stato_tec TYPE zafc_de_stato_tec.

  rv_result = abap_true.

  IF me->as_afc_step_cust-z_step_pre_check IS NOT INITIAL.

    zcl_afc_db=>get_rfc_destination(
      EXPORTING
        iv_id_system             = me->as_afc_step_cust-zid_system
      IMPORTING
        ev_desination            = lv_dest
        ev_error                 = DATA(lv_dest_error)
        ev_uname                 = lv_uname
    ).

    IF lv_dest_error IS NOT INITIAL.

      rv_result = abap_false.

      update_stato_step(
        EXPORTING
          iv_stato_tecnico = zcl_afc_db=>cv_tec_onhold                  " Stato tecnico
          iv_stato_logico  = zcl_afc_db=>cv_log_onhold                " Stato logico
          iv_message       = lv_dest_error                 " Messaggio Warning/error
      ).
      EXIT.
    ENDIF.

    lv_funcname = me->as_afc_step_cust-z_step_pre_check.
    CALL FUNCTION 'FUNCTION_EXISTS'
      EXPORTING
        funcname           = lv_funcname
      EXCEPTIONS
        function_not_exist = 1
        OTHERS             = 2.

    IF sy-subrc <> 0.
      update_stato_step(
    EXPORTING
      iv_stato_tecnico =  zcl_afc_db=>cv_tec_onhold               " Stato tecnico
      iv_stato_logico  =  zcl_afc_db=>cv_log_onhold                " Stato logico
      iv_message       =  |Funzione { lv_funcname } non esistente |               " Messaggio Warning/error
  ).
      EXIT.
    ENDIF.

    CALL FUNCTION me->as_afc_step_cust-z_step_pre_check
      EXPORTING
        is_step    = me->as_afc_step
        is_cust    = me->as_afc_step_cust
      IMPORTING
        ev_status  = lv_status    " RITORNA TRUE E FALSE, RV_RESULT
        ev_message = lv_message.

    rv_result = lv_status.

  ENDIF.

  IF rv_result = abap_true.
    lv_stato_tec = zcl_afc_db=>cv_tec_ready.
    lv_stato_log = zcl_afc_db=>cv_log_new.
  ELSE.
    lv_stato_tec = zcl_afc_db=>cv_tec_ko.
    lv_stato_log = zcl_afc_db=>cv_log_onhold.
  ENDIF.

  update_stato_step(
    EXPORTING
      iv_stato_tecnico =  lv_stato_tec                " Stato tecnico
      iv_stato_logico  =  lv_stato_log                " Stato logico
      iv_message       =  lv_message                " Messaggio Warning/error
  ).
ENDMETHOD.


  METHOD reset.
*--------------------------------------------------------------------*
*   Pulizia attributi classe
*--------------------------------------------------------------------*
    CLEAR:as_afc_step, as_afc_task, as_afc_step_cust.

  ENDMETHOD.


  method RESET_STEP.

    CLEAR me->as_afc_step.

  endmethod.


METHOD retry_on_failure.

*--------------------------------------------------------------------*
* Gestisce il retry dello step in caso di errore logico e se flaggato
* il campo z_f_step_recyc
*--------------------------------------------------------------------*

  IF as_afc_step_cust-z_f_step_recyc = abap_true.

    check_time_out( ).

  ENDIF.

ENDMETHOD.


METHOD special_function.

  rv_status = abap_true.

  SPLIT as_afc_step_cust-z_additional_param
    AT ':'
    INTO DATA(function_code)
         DATA(function_parameters).

  CASE function_code.
    WHEN '01'.
      IF function_parameters IS NOT INITIAL.
        SPLIT function_parameters
         AT '-'
         INTO DATA(zlentity)
              DATA(zidtask).
      ENDIF.

      rv_status = check_twins(
                   iv_lentity = CONV #( zlentity )
                   iv_id_task = CONV #( zidtask )
                   iv_periodo = as_afc_task-zperiodo ).

    WHEN OTHERS.
        "Do something...
  ENDCASE.

ENDMETHOD.


METHOD submit.

*--------------------------------------------------------------------*
* Avvia l'esecuzione di uno step
*
* Il metodo prepara la configurazione dello step utilizzando i dati
* dello step e i parametri definiti nel relativo customizing.
*
* La configurazione viene quindi passata allo Step Executor, che avvia
* l'elaborazione sul sistema target e restituisce i dati del job
* generato, l'eventuale identificativo della chain e l'esito dell'avvio.
*
* In caso di avvio corretto, lo step viene aggiornato con i dati
* dell'elaborazione e con gli stati tecnico e logico corrispondenti
* all'esecuzione in corso. Infine, le modifiche vengono salvate nella
* tabella ZAFC_STEP tramite UPDATE_STEP.
*--------------------------------------------------------------------*

  DATA: ls_conf   TYPE zcl_afc_step_executor=>ts_step_config,
        ls_result TYPE zcl_afc_step_executor=>ts_result,
        lv_ok     TYPE abap_bool.

  ls_conf = CORRESPONDING #( as_afc_step ).
  ls_conf-zid_system      = as_afc_step_cust-zid_system.
  ls_conf-z_step_type     = as_afc_step_cust-z_step_type.
  ls_conf-z_step_name     = as_afc_step_cust-z_step_name.
  ls_conf-z_step_variant  = as_afc_step_cust-z_step_variant.

  zcl_afc_db=>get_rfc_destination(
    EXPORTING
      iv_id_system             =   as_afc_step_cust-zid_system
    IMPORTING
      ev_desination            = ls_conf-rfcdest
      ev_error                 = DATA(lv_dest_error)
      ev_uname                 = ls_conf-uname
  ).

  IF lv_dest_error IS NOT INITIAL.

    update_stato_step(
      EXPORTING
        iv_stato_tecnico = zcl_afc_db=>cv_tec_onhold                  " Stato tecnico
        iv_stato_logico  = zcl_afc_db=>cv_log_onhold                " Stato logico
        iv_message       = lv_dest_error                 " Messaggio Warning/error
    ).
    EXIT.
  ENDIF.

  zcl_afc_step_executor=>execute(
  EXPORTING
    is_step_config = ls_conf
    IMPORTING
    es_result      = ls_result
    ev_status      = lv_ok
  ).

  as_afc_step-zjobname     = ls_result-job_name.
  as_afc_step-zjobcount    = ls_result-job_count.

  IF as_afc_step-zora IS INITIAL.
    as_afc_step-zora         = ls_result-ora.
  ENDIF.

  IF as_afc_step-zdata IS INITIAL.
    as_afc_step-zdata        = ls_result-data.
  ENDIF.

  as_afc_step-zchain_logid = ls_result-chain_logid.

IF ls_result-success <> abap_true AND ls_result-message IS INITIAL.
MESSAGE e008(zafc_msg) INTO ls_result-message.
ENDIF.
update_stato_step(
      EXPORTING
        iv_stato_tecnico = COND #( WHEN ls_result-success = abap_true THEN zcl_afc_db=>cv_tec_ip ELSE zcl_afc_db=>cv_tec_ko )     " Stato tecnico
        iv_stato_logico  = COND #( WHEN ls_result-success = abap_true THEN zcl_afc_db=>cv_log_wip ELSE zcl_afc_db=>cv_log_onhold )     " Stato logico
        iv_message       = COnv zafc_de_message( ls_result-message )                 " Messaggio Warning/error
    ).


ENDMETHOD.


  METHOD sync_afc_step.

*--------------------------------------------------------------------*
* Sincronizza i dati dello step con il database
*--------------------------------------------------------------------*

    zcl_afc_db=>update_step( is_step = as_afc_step iv_log_message = iv_message ).

  ENDMETHOD.


  METHOD sync_afc_task.

*    UPDATE zafc_task FROM me->as_afc_task.

  ENDMETHOD.


  method UPDATE_EXEC_ENDTIME.
    as_afc_step-zdata_f = iv_data.
    as_afc_step-zora_f = iv_ora.
  endmethod.


  METHOD update_stato_logico.

*--------------------------------------------------------------------*
* Aggiorna lo stato logico dello step
* Il metodo verifica se lo stato logico dello step è diverso da quello
* ricevuto in ingresso. In caso di variazione, aggiorna lo stato nella
* struttura dello step e sincronizza le modifiche tramite il metodo
* SYNC_AFC_STEP.
*--------------------------------------------------------------------*

*   as_afc_task nella tabella di testata non lo vado ad aggiornare per ogni change degli step, sarà "sempre in wip" una volta che ho terminato tutti gli step (oppure quando ho un errore Block...), aggiorno la tabella
    IF me->as_afc_step-zstato_logico <> iv_afc_stato_logic.

      me->as_afc_step-zstato_logico = iv_afc_stato_logic.

      me->sync_afc_step( iv_message = iv_message ).

    ENDIF.

    av_message = iv_message.

  ENDMETHOD.


  method UPDATE_STATO_STEP.
    CHECK iv_stato_logico IS NOT INITIAL OR iv_stato_logico IS INITIAL.
    IF iv_stato_logico IS NOT INITIAL.
      as_afc_step-zstato_logico = iv_stato_logico.
    ENDIF.

    IF iv_stato_tecnico IS NOT INITIAL.
      as_afc_step-zstato_tecnico = iv_stato_tecnico.
    ENDIF.

    sync_afc_step(
        iv_message = iv_message
    ).

    av_message = iv_message.

  endmethod.


  METHOD update_stato_tecnico.

*--------------------------------------------------------------------*
* Aggiorna lo stato tecnico dello step
* Il metodo verifica se lo stato tecnico dello step è diverso da quello
* ricevuto in ingresso. In caso di variazione, aggiorna lo stato nella
* struttura dello step e sincronizza le modifiche tramite il metodo
* SYNC_AFC_STEP.
*--------------------------------------------------------------------*

    IF  me->as_afc_step-zstato_tecnico <> iv_afc_stato_tech.

      me->as_afc_step-zstato_tecnico = iv_afc_stato_tech.

      me->sync_afc_step( iv_message = iv_message ).

    ENDIF.

  ENDMETHOD.


  METHOD validate_execution_month.

*--------------------------------------------------------------------*
* Verifica la validità del mese di esecuzione dello step
*
* Il metodo determina il mese di riferimento dal periodo del task e
* verifica se lo step è configurato per essere eseguito nel mese
* corrente.
*
* La verifica considera le diverse periodicità configurate per lo
* step: annuale, semestrale, trimestrale e mensile.
*
* Il risultato viene restituito tramite RV_VALID:
*   - ABAP_TRUE  se lo step è autorizzato all'esecuzione nel mese;
*   - ABAP_FALSE se il mese non è previsto dal customizing.
*--------------------------------------------------------------------*

*   Valida se lo step deve eseguire in questo mese
    DATA: lv_current_month TYPE i.
    DATA: is_month_valid TYPE abap_bool.

    is_month_valid = abap_false.

    lv_current_month = as_afc_task-zperiodo+4(2).

    IF  as_afc_step_cust-z_step_1_m  = abap_true.
      is_month_valid = abap_true.
    ELSE.
      CASE lv_current_month.
        WHEN 01.  " Gennaio
          IF as_afc_step_cust-z_step_gen  = abap_true.
            is_month_valid = abap_true.
          ENDIF.
        WHEN 04 OR 07 OR 10.  " Primo mese di ogni trimestre ( da aprile)
          IF as_afc_step_cust-z_step_3_m = 'I'.
            is_month_valid = abap_true.
          ENDIF.
        WHEN 03 OR 06 OR 09.  " Ultimo mese di ogni trimestre ( escluso dicembre)
          IF as_afc_step_cust-z_step_3_m = 'F'.
            is_month_valid = abap_true.
          ENDIF.
        WHEN 12. " Dicembre
          IF as_afc_step_cust-z_step_12_m = abap_true.
            is_month_valid = abap_true.
          ENDIF.
      ENDCASE.
    ENDIF.
    IF is_month_valid = abap_false.
      MESSAGE e027(zafc_msg) INTO DATA(lv_message).
      update_stato_step(
        EXPORTING
          iv_stato_tecnico = zcl_afc_db=>cv_tec_ok                 " Stato tecnico
          iv_stato_logico  = zcl_afc_db=>cv_log_completed                 " Stato logico
          iv_message       = CONV #( lv_message ) "|Step non da eseguire in questo mese|     Messaggio Warning/error
      ).
    ENDIF.
    rv_valid = is_month_valid.

  ENDMETHOD.


METHOD validate_parallelism.

*--------------------------------------------------------------------*
* Verifica i vincoli di esecuzione parallela dello step
*
* Il metodo controlla che lo step possa essere avviato nel rispetto
* dei limiti di parallelismo definiti nel customizing.
*
* La verifica considera:
*   - eventuali step dello stesso tipo già in esecuzione;
*   - il numero di step dello stesso task attualmente in esecuzione,
*     confrontato con il livello massimo di parallelismo configurato.
*
* Il risultato viene restituito tramite RV_CHECK:
*   - ABAP_TRUE  se l'esecuzione parallela è consentita;
*   - ABAP_FALSE se uno dei vincoli di parallelismo è stato superato.
*--------------------------------------------------------------------*
  DATA lv_mess TYPE zafc_de_message.
  rv_check = abap_false.

*** Esecuzione di step dello stesso task
  DATA(lt_step_running) = zcl_afc_db=>get_task_step_list(
                              iv_id_transazione = as_afc_step-zid_transazione
                              iv_id_task        = as_afc_step-zid_task
                              ir_stato_tec      = VALUE #( ( sign = 'I' option = 'EQ' low = zcl_afc_db=>cv_tec_ip ) )
                            ).

  IF lt_step_running IS NOT INITIAL.
    RETURN.
  ENDIF.

*** Esecuzione dello stesso programmi in altri STEP per la stessa legal entity
  lt_step_running =  zcl_afc_db=>get_running_parallel_step( iv_step_name = as_afc_step_cust-z_step_name iv_lentity = as_afc_step-zlentity ).

  IF lines( lt_step_running ) GE as_afc_step_cust-z_step_paral_lv AND lines( lt_step_running ) <> 0.
    MESSAGE e009(zafc_msg) WITH as_afc_step_cust-z_step_name INTO lv_mess.
    update_stato_step(
    iv_stato_tecnico =  as_afc_step-zstato_tecnico                " Stato tecnico
    iv_message        = lv_mess                                     " Messaggio Warning/error
).
    RETURN.
  ENDIF.

  rv_check = abap_true.

ENDMETHOD.


  METHOD validate_predecessor.

*--------------------------------------------------------------------*
* Verifica il completamento degli step predecessori
*
* Il metodo recupera gli stati logici degli eventuali step
* predecessori associati allo step corrente tramite il customizing.
*
* L'esecuzione dello step viene autorizzata quando non sono presenti
* predecessori oppure quando tutti i predecessori risultano completati
* con esito positivo o con warning.
*
* Lo step viene invece bloccato quando almeno un predecessore si trova
* in stato NEW, WIP, ON HOLD o COMPLETED WITH ERROR. In questo caso lo
* step corrente viene impostato nello stato tecnico ON HOLD e viene
* registrato un messaggio contenente l'identificativo del predecessore
* non completato.
*
* Il risultato della verifica viene restituito tramite RV_CHECK:
*   - ABAP_TRUE  se i prerequisiti sono soddisfatti;
*   - ABAP_FALSE se almeno un predecessore non consente l'esecuzione.
*--------------------------------------------------------------------*

    rv_check = abap_false.  "Non validato KO


    DATA: lv_mess TYPE zafc_de_message.

    DATA(lt_pred_status) = zcl_afc_db=>get_step_pred_status(
                             iv_id_step        = as_afc_step-zid_step
                             iv_lentity        = as_afc_step-zlentity
                             iv_step_cust_prec = as_afc_step_cust-zid_precgrp
                             iv_id_transazione = as_afc_step-zid_transazione
                           ).


    IF lt_pred_status IS INITIAL.
      rv_check = abap_true.
    ENDIF.
    LOOP AT lt_pred_status INTO DATA(ls_pred_status).
      CASE ls_pred_status-zstato_logico.
        WHEN zcl_afc_db=>cv_log_new OR zcl_afc_db=>cv_log_wip OR zcl_afc_db=>cv_log_onhold OR zcl_afc_db=>cv_log_comp_err.
          MESSAGE e001(zafc_msg) WITH ls_pred_status-zid_step INTO lv_mess.
          rv_check = abap_false.
          EXIT.
        WHEN zcl_afc_db=>cv_log_comp_wrg OR zcl_afc_db=>cv_log_completed.
          rv_check = abap_true.
      ENDCASE.
    ENDLOOP.

    IF rv_check = abap_false.
      update_stato_step(
        EXPORTING
          iv_stato_tecnico =  as_afc_step-zstato_tecnico                " Stato tecnico
          iv_message        = lv_mess                                     " Messaggio Warning/error
      ).
    ENDIF.

  ENDMETHOD.


  METHOD validate_prerequisites.

*--------------------------------------------------------------------*
* Verifica i prerequisiti di esecuzione dello step
*
* Il metodo controlla, nell'ordine, la possibilità di esecuzione in
* parallelo, la validità del periodo di esecuzione e il completamento
* degli step predecessori.
*
* Il risultato viene restituito tramite RV_STATUS:
*   - ABAP_TRUE  se tutti i prerequisiti sono soddisfatti;
*   - ABAP_FALSE se almeno una verifica ha esito negativo.
*--------------------------------------------------------------------*

    rv_status = abap_false.
*   Verifica la possibilità di esecuzione in parallelo, se lo step non lo prevede ( = 0 ) fermati, e se lo prevede ma è già in esecuzione (validate_status) fermati lo stesso
    IF validate_parallelism( ) = abap_false.
      RETURN.
    ENDIF.

*   Verifica che il periodo di esecuzione sia valido per lo step
    IF validate_execution_month( ) = abap_false.
      RETURN.
    ENDIF.

*   Verifica che i prerequisiti precedenti siano soddisfatti
    IF validate_predecessor( ) = abap_false.  " abap_true = OK, CONTINUA
      RETURN.
    ENDIF.

    rv_status = abap_true.

  ENDMETHOD.
ENDCLASS.
