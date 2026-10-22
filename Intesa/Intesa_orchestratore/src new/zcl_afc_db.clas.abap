class ZCL_AFC_DB definition
  public
  final
  create public .

public section.

  types:
    BEGIN OF ty_predecessor_state,
             zid_step       TYPE zafc_de_stepid,
             zstato_tecnico TYPE zafc_de_stato_tec,
             zstato_logico  TYPE zafc_de_stato_log,
             Z_STEP_ER_TYPE TYPE zAFC_DE_STEP_ER_TYPE,
           END OF ty_predecessor_state .
  types:
    tt_predecessor_state TYPE STANDARD TABLE OF ty_predecessor_state WITH EMPTY KEY .
  types:
    tyr_stato_tec TYPE RANGE OF zafc_de_stato_tec .
  types:
    tyr_id_transazione TYPE RANGE OF zafc_de_id_transazione .
  types:
    tyr_lentity TYPE RANGE OF bukrs .
  types:
    tyr_periodo TYPE RANGE OF zafc_de_periodo .
  types:
    tyr_id_task TYPE RANGE OF zafc_de_taskid .
  types:
    tyr_stato_log TYPE RANGE OF zafc_de_stato_log .

  constants CV_TEC_ONHOLD type ZAFC_DE_STATO_TEC value '5' ##NO_TEXT.
  constants CV_TEC_KO type ZAFC_DE_STATO_TEC value '4' ##NO_TEXT.
  constants CV_TEC_OK type ZAFC_DE_STATO_TEC value '3' ##NO_TEXT.
  constants CV_TEC_IP type ZAFC_DE_STATO_TEC value '2' ##NO_TEXT.
  constants CV_TEC_READY type ZAFC_DE_STATO_TEC value '1' ##NO_TEXT.
  constants CV_TEC_NEW type ZAFC_DE_STATO_TEC value '0' ##NO_TEXT.
  constants CV_LOG_ONHOLD type ZAFC_DE_STATO_LOG value '5' ##NO_TEXT.
  constants CV_LOG_COMP_ERR type ZAFC_DE_STATO_LOG value '4' ##NO_TEXT.
  constants CV_LOG_COMP_WRG type ZAFC_DE_STATO_LOG value '3' ##NO_TEXT.
  constants CV_LOG_COMPLETED type ZAFC_DE_STATO_LOG value '2' ##NO_TEXT.
  constants CV_LOG_WIP type ZAFC_DE_STATO_LOG value '1' ##NO_TEXT.
  constants CV_LOG_NEW type ZAFC_DE_STATO_LOG value '0' ##NO_TEXT.

  class-methods GET_TASK
    importing
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
      !IV_ID_TASK type ZAFC_DE_TASKID optional
    returning
      value(RS_TASK) type ZAFC_TASK .
  class-methods CREATE_TASK
    importing
      !IV_ID_TASK type ZAFC_DE_TASKID
      !IV_LENTITY type BUKRS
      !IV_PERIODO type ZAFC_DE_PERIODO
      !IV_REFERENCEID type ZAFC_DE_REFERENCEID optional
      !IV_USER type AD_SMTPADR optional
      !IV_JOBNAME type ZAFC_DE_JOBNAME optional
    exporting
      value(EV_ID_TRANSAZIONE) type ZAFC_DE_ID_TRANSAZIONE
    exceptions
      EX_INERT_TASK
      EX_INSERT_STEP .
  class-methods UPDATE_STATO_STEP
    importing
      !IV_STATO_TEC type ZAFC_DE_STATO_TEC optional
      !IV_STATO_LOG type ZAFC_DE_STATO_LOG optional
      !IV_ID_STEP type ZAFC_DE_STEPID
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
      !IV_LOG_MESSAGE type ZAFC_DE_MESSAGE .
  class-methods UPDATE_STEP
    importing
      !IS_STEP type ZAFC_STEP
      !IV_LOG_MESSAGE type ZAFC_DE_MESSAGE optional .
  class-methods UPDATE_STATO_TASK_FROM_STEP
    importing
      !IV_ID_TASK type ZAFC_DE_TASKID
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE .
  class-methods UPDATE_STATO_TASK
    importing
      !IV_STATO_LOG type ZAFC_DE_STATO_LOG optional
      !IV_ID_TASK type ZAFC_DE_TASKID
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
      !IV_MESSAGE type ZAFC_DE_MESSAGE optional .
  class-methods GET_TASK_LIST
    importing
      !IR_ID_TRANSAZIONE type TYR_ID_TRANSAZIONE optional
      !IR_LENTITY type TYR_LENTITY optional
      !IR_STATO_LOG type TYR_STATO_LOG optional
      !IR_PERIODO type TYR_PERIODO optional
      !IR_ID_TASK type TYR_ID_TASK optional
    returning
      value(RT_TASK) type ZAFC_TASK_T .
  class-methods GET_TASK_STEP_LIST
    importing
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
      !IV_ID_TASK type ZAFC_DE_TASKID
      !IR_STATO_LOG type TYR_STATO_LOG optional
      !IR_STATO_TEC type TYR_STATO_TEC optional
    returning
      value(RT_STEP) type ZAFC_STEP_T .
  class-methods UPDATE_TASK
    importing
      !IS_TASK type ZAFC_TASK .
  class-methods GET_STEP
    importing
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
      !IV_ID_STEP type ZAFC_DE_STEPID
    returning
      value(RS_STEP) type ZAFC_STEP .
  class-methods GET_STEP_PRED_STATUS
    importing
      !IV_ID_STEP type ZAFC_DE_STEPID
      !IV_LENTITY type BUKRS
      !IV_STEP_CUST_PREC type ZAFC_DE_STEPID
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
    returning
      value(RT_PREDECESSOR) type TT_PREDECESSOR_STATE .
  class-methods GET_CUSTOMIZING_STEP
    importing
      !IV_ID_STEP type ZAFC_DE_STEPID
      !IV_LENTITY type BUKRS
    returning
      value(RS_STEP_CUST) type ZAFC_STEP_CUST .
  class-methods GET_RUNNING_PARALLEL_STEP
    importing
      !IV_STEP_NAME type ZAFC_DE_STEP_NAME
      !IV_LENTITY type BUKRS
    returning
      value(RT_STEP) type ZAFC_STEP_T .
  class-methods GET_RFC_DESTINATION
    importing
      !IV_ID_SYSTEM type ZAFC_DE_SYSTEM
    exporting
      !EV_DESINATION type RFCDEST
      !EV_ERROR type ZAFC_DE_MESSAGE
      !EV_UNAME type UNAME
    exceptions
      EX_DESTINATION_NOT_FOUND .
  class-methods RESET_STEP
    importing
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
      !IV_ID_STEP type ZAFC_DE_STEPID
      !IV_LOG_MESSAGE type ZAFC_DE_MESSAGE .
  class-methods RESET_TASK
    importing
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
      !IV_ID_TASK type ZAFC_DE_TASKID optional
      !IV_LOG_MESSAGE type ZAFC_DE_MESSAGE .
protected section.
private section.

  class-methods LOG
    importing
      !IS_STEP type ZAFC_STEP
      !IV_MESSAGE type ZAFC_DE_MESSAGE optional
      !IV_ORA type UZEIT
      !IV_DATA type DATS .
  class-methods CREATE_TASK_STEP
    importing
      !IV_ID_TASK type ZAFC_DE_TASKID
      !IV_LENTITY type BUKRS
      !IV_ID_TRANSAZIONE type ZAFC_DE_ID_TRANSAZIONE
    returning
      value(RV_ERROR) type STRING
    exceptions
      EX_INSERT_STEP .
ENDCLASS.



CLASS ZCL_AFC_DB IMPLEMENTATION.


  METHOD create_task.

*--------------------------------------------------------------------*
* Crea un nuovo task AFC e i relativi step.
*
* Inizializza il task con i dati ricevuti in ingresso e con gli stati
* iniziali previsti dall'Orchestratore. Il task viene quindi salvato
* nella tabella ZAFC_TASK.
*
* In caso di errore durante l'inserimento del task, l'eccezione
* applicativa EX_INERT_TASK viene sollevata per notificare il mancato
* completamento dell'operazione.
*
* A seguito della creazione del task, il metodo richiama
* CREATE_TASK_STEP per generare gli step associati, sulla base
* del customizing previsto per la combinazione di transazione, task
* ed entità legale.
*--------------------------------------------------------------------*

    DATA: ls_task          TYPE zafc_task,
          lt_step          TYPE zafc_step_t,
          lv_idtransazione TYPE zafc_de_id_transazione.

*   Get next id_transazione from range Number ZID_TRANS

    CALL FUNCTION 'NUMBER_GET_NEXT'
      EXPORTING
        nr_range_nr = '01'
        object      = 'ZID_TRANS'
        quantity    = '1'
      IMPORTING
        number      = lv_idtransazione.

    IF sy-subrc <> 0.
    ENDIF.

    ls_task = VALUE #(  zid_transazione = lv_idtransazione
                        zid_task        = iv_id_task
                        zlentity        = iv_lentity
                        zperiodo        = iv_periodo
                        zstato_logico   = cv_tec_new
                        referenceid     = iv_referenceid
                        erdat           = sy-datum
                        erzet           = sy-uzeit
                        zuser           = iv_user
                        jobname         = iv_jobname
                      ).

    TRY.
        INSERT zafc_task FROM ls_task.
      CATCH cx_root.
        RAISE ex_inert_task.
    ENDTRY.

    create_task_step(
      EXPORTING
        iv_id_task        =  iv_id_task
        iv_lentity        =  iv_lentity
        iv_id_transazione =  lv_idtransazione
    ).

    ev_id_transazione = lv_idtransazione.

  ENDMETHOD.


  METHOD CREATE_TASK_STEP.

*--------------------------------------------------------------------*
* Crea gli step associati a un task
*
* Il metodo recupera dal customizing gli step configurati per il task
* e l'entità legale ricevuti in ingresso. Per ogni step viene creato
* un record inizializzato con gli identificativi della transazione,
* del task e dell'entità legale, oltre agli stati tecnico e logico
* iniziali.
*
* Gli step vengono inseriti nella tabella ZAFC_STEP. In caso di errore
* durante l'inserimento viene sollevata l'eccezione EX_INSERT_STEP.
*
* Al termine della creazione, ogni step viene registrato nella tabella
* ZAFC_LOG tramite il metodo LOG.
*--------------------------------------------------------------------*

    DATA: lt_step TYPE zafc_step_t.

    " recupero Step da customizing
    SELECT zid_step
      FROM zafc_step_cust
        INTO TABLE @DATA(lt_id_step)
        WHERE zid_task = @iv_id_task
          AND zlentity = @iv_lentity.

    DATA(lv_ora)  = sy-uzeit.
    DATA(lv_data) = sy-datum.

    LOOP AT lt_id_step INTO DATA(lv_id_step).

      lt_step = VALUE #( BASE lt_step ( zid_transazione = iv_id_transazione
                                        zlentity        = iv_lentity
                                        zid_task        = iv_id_task
                                        zid_step        = lv_id_step
                                        zstato_tecnico  = cv_tec_new
                                        zstato_logico   = cv_log_new ) ).

    ENDLOOP.

    TRY.
        IF lt_step IS NOT INITIAL .
          INSERT zafc_step FROM TABLE lt_step .
        ENDIF.
      CATCH cx_root.
        RAISE ex_insert_step.
    ENDTRY.

    LOOP AT lt_step INTO DATA(ls_step).
      log(   is_step    =  ls_step
             iv_ora     =  lv_ora
             iv_data    =  lv_data
         ).
    ENDLOOP.

  ENDMETHOD.


  method GET_CUSTOMIZING_STEP.

*--------------------------------------------------------------------*
* Recupera il customizing di uno step
*--------------------------------------------------------------------*

    SELECT SINGLE *
       FROM zafc_step_cust
        INTO rs_step_cust
          WHERE zlentity = iv_lentity
            AND zid_step = iv_id_step.

  endmethod.


  METHOD get_rfc_destination.

*--------------------------------------------------------------------*
* Recupera e verifica la destinazione RFC associata a un sistema
*
* Il metodo legge dalla tabella ZAFC_CONN la destinazione RFC e
* l'utente associati all'identificativo del sistema ricevuto in
* ingresso.
*
* Se la destinazione è valorizzata, ne verifica la raggiungibilità
* tramite RFC_VERIFY_DESTINATION. In caso di errore, il messaggio
* restituito dal sistema viene valorizzato nel parametro EV_ERROR.
*--------------------------------------------------------------------*
    DATA:
        ld_rfc_mess TYPE c LENGTH 100.

    SELECT SINGLE zdestination uname
     FROM zafc_conn
      INTO (ev_desination , ev_uname )
       WHERE zid_system = iv_id_system
    .

    IF ev_desination IS NOT INITIAL.
      CALL FUNCTION 'RFC_VERIFY_DESTINATION'
        EXPORTING
          destination                = CONV string( ev_desination )
        EXCEPTIONS
          internal_failure           = 1
          timeout                    = 2
          dest_communication_failure = 3
          dest_system_failure        = 4
          update_failure             = 5
          no_update_authority        = 6
          OTHERS                     = 7.
      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
          WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 INTO ev_error.
        EXIT.
      ENDIF.
    ENDIF.

    CALL FUNCTION 'RFCPING' DESTINATION ev_desination
      EXCEPTIONS
        communication_failure = 1 MESSAGE ld_rfc_mess
        system_failure        = 2 MESSAGE ld_rfc_mess
        OTHERS                = 3.

    IF sy-subrc <> 0.
      ev_error = ld_rfc_mess.
    ENDIF.

  ENDMETHOD.


  method GET_RUNNING_PARALLEL_STEP.

*--------------------------------------------------------------------*
* Recupera gli step paralleli attualmente in esecuzione
*--------------------------------------------------------------------*

    SELECT a~*
      INTO TABLE @rt_step
      FROM zafc_step as a
      JOIN zafc_step_cust as b
        ON a~zid_step = b~zid_step
       AND a~zlentity = b~zlentity
        WHERE b~z_step_name = @iv_step_name
          AND a~zlentity = @iv_lentity
          AND a~zstato_tecnico = @cv_tec_ip.

  endmethod.


  method GET_STEP.

*--------------------------------------------------------------------*
* Recupera uno step AFC tramite ID transazione e ID step
*--------------------------------------------------------------------*

     SELECT SINGLE *
      FROM zafc_step
       INTO rs_step
       WHERE zid_transazione = iv_id_transazione
         AND zid_step = iv_id_step.

  endmethod.


  METHOD GET_STEP_PRED_STATUS.

*--------------------------------------------------------------------*
* Recupera lo stato degli step predecessori di uno step
*--------------------------------------------------------------------*

    DATA lr_id_step TYPE RANGE OF zafc_de_stepid.

    "Recupera gli step predecessori di iv_id_step
    SELECT 'I', 'EQ', zid_precgrp
     FROM zafc_predecessor
     WHERE zid_step = @iv_id_step
       AND zlentity = @iv_lentity
     INTO TABLE @lr_id_step.

    "Se non risultano step predecessori di iv_id_step consideri come unico step predecessore quello specificato a customizing
    IF sy-subrc <> 0 AND iv_id_step IS NOT INITIAL.
      lr_id_step = VALUE #( ( sign = 'I' option = 'EQ' low = iv_step_cust_prec ) ).
    ENDIF.

    CHECK lr_id_step IS NOT INITIAL.

    "Se esistono step predecessori allora recuperi lo stato di ciasuno di essi
    SELECT a~zid_step a~zstato_tecnico a~zstato_logico b~z_step_er_type
       INTO TABLE rt_predecessor
       FROM zafc_step AS a
       JOIN zafc_step_cust AS b
          ON a~zlentity = b~zlentity
         AND a~zid_task = b~zid_task
         AND a~zid_step = b~zid_step
          WHERE a~zid_transazione = iv_id_transazione
            AND a~zlentity = iv_lentity
            AND a~zid_step IN lr_id_step.

  ENDMETHOD.


  method GET_TASK.

*--------------------------------------------------------------------*
* Recupera il task AFC identificato da ID transazione + ID task
*
* Legge dalla tabella custom ZAFC_TASK il singolo record corrispondente
* a uno specifico task.
*--------------------------------------------------------------------*
IF iv_id_task IS SUPPLIED.
SELECT SINGLE *
      FROM zafc_task
        INTO rs_task
          WHERE zid_transazione = iv_id_transazione
            AND zid_task        = iv_id_task.
ELSE.
  SELECT SINGLE *
      FROM zafc_task
        INTO rs_task
          WHERE zid_transazione = iv_id_transazione.
ENDIF.


  endmethod.


METHOD GET_TASK_LIST.

*--------------------------------------------------------------------*
* Recupera la lista dei task eventualmente filtrata
*--------------------------------------------------------------------*

    SELECT *
      FROM zafc_task
      INTO TABLE rt_task
        WHERE zid_transazione IN ir_id_transazione
          AND zlentity IN ir_lentity
          AND zperiodo IN ir_periodo
          AND zid_task IN ir_id_task
          AND zstato_logico IN ir_stato_log.

ENDMETHOD.


  method GET_TASK_STEP_LIST.

*--------------------------------------------------------------------*
* Recupera la lista degli step associati a un task.
*
* Il metodo legge dalla tabella ZAFC_STEP tutti gli step appartenenti
* al task identificato dalla combinazione tra ID transazione e ID task.
* La selezione può essere ulteriormente filtrata in base allo stato
* tecnico e allo stato logico degli step.
*--------------------------------------------------------------------*

    SELECT *
      FROM zafc_step
       INTO TABLE rt_step
       WHERE zid_transazione = iv_id_transazione
         AND zid_task = iv_id_task
         AND zstato_logico IN ir_stato_log
         AND zstato_tecnico IN ir_stato_tec.

  endmethod.


  METHOD LOG.

*--------------------------------------------------------------------*
* Registra un messaggio di log associato a uno step
*--------------------------------------------------------------------*

    DATA ls_log TYPE zafc_log.

    SELECT MAX( zid_log )
      FROM zafc_log
        INTO @DATA(lv_id_log).

    ls_log = CORRESPONDING #( is_step ).
    ls_log = VALUE #( BASE ls_log zid_log = lv_id_log + 1
                                  message = iv_message
                                  zora     = iv_ora
                                  zdata     = iv_data ).

    INSERT zafc_log FROM ls_log.

  ENDMETHOD.


METHOD reset_step.

  update_stato_step(
    EXPORTING
      iv_stato_tec      = zcl_afc_db=>cv_tec_new
      iv_stato_log      = zcl_afc_db=>cv_log_new
      iv_id_transazione = iv_id_transazione
      iv_id_step        = iv_id_step
      iv_log_message    = iv_log_message
   ).

ENDMETHOD.


METHOD reset_task.

  update_stato_task(
    EXPORTING
      iv_stato_log       = zcl_afc_db=>cv_log_new
      iv_id_transazione  = iv_id_transazione
      iv_id_task         = iv_id_task
      iv_message         = iv_log_message
   ).

ENDMETHOD.


  METHOD UPDATE_STATO_STEP.

*--------------------------------------------------------------------*
* Aggiorna lo stato tecnico e/o lo stato logico di uno step AFC
*
* Il metodo aggiorna il record dello step identificato dalla
* combinazione tra ID transazione e ID step nella tabella ZAFC_STEP.
*
* In base ai parametri forniti, è possibile aggiornare:
*   - il solo stato tecnico;
*   - il solo stato logico;
*   - entrambi gli stati.
*
* Lo stato tecnico rappresenta l'esito dell'esecuzione tecnica dello
* step, mentre lo stato logico rappresenta il risultato dell'elaborazione
* dal punto di vista funzionale o di business.
*
* Al termine dell'aggiornamento viene creato un nuovo record di log
* nella tabella ZAFC_LOG.
*--------------------------------------------------------------------*

    IF iv_stato_tec IS SUPPLIED AND iv_stato_log IS NOT SUPPLIED.
      UPDATE zafc_step SET zstato_tecnico = iv_stato_tec
                       WHERE zid_transazione = iv_id_transazione
                          AND zid_step        = iv_id_step.
    ENDIF.

    IF iv_stato_log IS SUPPLIED AND iv_stato_tec IS NOT SUPPLIED.
      UPDATE zafc_step SET zstato_logico = iv_stato_log
                       WHERE zid_transazione = iv_id_transazione
                         AND zid_step        = iv_id_step.
    ENDIF.

    IF iv_stato_log IS SUPPLIED AND iv_stato_tec IS SUPPLIED.
      UPDATE zafc_step SET zstato_logico = iv_stato_log
                           zstato_tecnico = iv_stato_tec
                       WHERE zid_transazione = iv_id_transazione
                         AND zid_step        = iv_id_step.
    ENDIF.

   log( is_step    = get_step( iv_id_transazione =  iv_id_transazione iv_id_step =  iv_id_step )
        iv_message = iv_log_message
        iv_ora     = sy-uzeit
        iv_data    = sy-datum
   ).

  ENDMETHOD.


METHOD update_stato_task.

*--------------------------------------------------------------------*
* Aggiorna lo stato logico di un task.
*--------------------------------------------------------------------*

  UPDATE zafc_task
    SET zstato_logico = iv_stato_log
        message = iv_message
    WHERE zid_transazione = iv_id_transazione
      AND zid_task        = iv_id_task.

ENDMETHOD.


  METHOD update_stato_task_from_step.

*--------------------------------------------------------------------*
* Aggiorna lo stato logico di un task.
*--------------------------------------------------------------------*
    DATA: lv_stato_task TYPE zafc_de_stato_log.

    DATA(lt_step)   =  get_task_step_list(  iv_id_transazione =  iv_id_transazione                " Tabella Task AFC
                                                iv_id_task        =  iv_id_task                " Tabella Task AFC
                                           ).
    DATA(ls_cust) = get_customizing_step(
                      iv_id_step = lt_step[ 1 ]-zid_step
                      iv_lentity = lt_step[ 1 ]-zlentity
                    ).

    DATA(lt_step_new) = lt_step.
    DELETE lt_step_new WHERE zstato_logico <> cv_log_new.
    DATA(lt_step_comp) = lt_step.
    DELETE lt_step_comp WHERE zstato_logico <> cv_log_completed.
    DATA(lt_step_comp_w) = lt_step.
    DELETE lt_step_comp_w WHERE zstato_logico <> cv_log_comp_wrg.

    IF line_exists( lt_step[ zstato_logico = cv_log_onhold ] ) .
      IF ls_cust-z_f_error_type = 'B'.
        lv_stato_task = cv_log_onhold.
      ELSE.
        lv_stato_task = cv_log_wip.
      ENDIF.

    ELSEIF line_exists( lt_step[ zstato_logico = cv_log_comp_err ] ) .
      IF ls_cust-z_f_error_type = 'B'.
        lv_stato_task = cv_log_comp_err.
      ELSE.
        lv_stato_task = cv_log_wip.
      ENDIF.

    ELSEIF line_exists( lt_step[ zstato_logico = cv_log_wip ] ).
      lv_stato_task = cv_log_wip.

    ELSEIF lines( lt_step_new ) = lines( lt_step ).
      lv_stato_task = cv_log_new.
    ELSEIF lines( lt_step_comp_w ) + lines( lt_step_comp ) = lines( lt_step ).
      IF lt_step_comp_w IS NOT INITIAL .
        lv_stato_task = cv_log_comp_wrg.
      ELSE.
        lv_stato_task = cv_log_completed.
      ENDIF.
    ELSEIF lines( lt_step_comp_w ) + lines( lt_step_comp ) > 0.
      lv_stato_task = cv_log_wip.
    ENDIF.

    UPDATE zafc_task SET zstato_logico = lv_stato_task message = space
                        WHERE zid_transazione = iv_id_transazione
                          AND zid_task        = iv_id_task  .
  ENDMETHOD.


  METHOD UPDATE_STEP.

*--------------------------------------------------------------------*
* Aggiorna tutti i dati di uno step nella tabella ZAFC_STEP.
*
* Al termine dell'operazione viene registrato il relativo log
* nella tabella ZAFC_LOG.
*--------------------------------------------------------------------*

      UPDATE zafc_step FROM is_step.

      log( is_step    = is_step
           iv_message = iv_log_message
           iv_ora     = sy-uzeit
           iv_data    = sy-datum
      ).
ENDMETHOD.


  method UPDATE_TASK.

*--------------------------------------------------------------------*
* Aggiorna tutti i dati di un task nella tabella ZAFC_TASK
*--------------------------------------------------------------------*

    UPDATE zafc_task FROM is_task.

  endmethod.
ENDCLASS.
