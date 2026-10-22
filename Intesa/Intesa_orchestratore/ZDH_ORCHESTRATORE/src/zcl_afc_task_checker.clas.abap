class ZCL_AFC_TASK_CHECKER definition
  public
  final
  create protected .

public section.

  class-methods CLASS_CONSTRUCTOR .
  class-methods EXECUTE .
protected section.

  types:
    tt_o_step TYPE STANDARD TABLE OF REF TO zcl_afc_step WITH EMPTY KEY .
  types:
    BEGIN OF TY_TASK_DETAILS.
         INCLUDE TYPE zafc_task.
 TYPES:  tcl_step TYPE tt_o_step,
         END OF ty_task_details .
  types:
    tt_task_detail TYPE STANDARD TABLE OF ty_task_details .

  class-data AT_TASK_DETAILS type TT_TASK_DETAIL .
private section.

  class-methods GET_NEXT_STEP
    importing
      !IT_TASK_STEP type TT_O_STEP
    returning
      value(RO_NEXT_STEP) type ref to ZCL_AFC_STEP .
  class-methods CHECK_STATUS
    importing
      !IV_STEP type ref to ZCL_AFC_STEP .
  class-methods GET_DESTINATION
    importing
      !IS_CUST type ZAFC_STEP_CUST
    returning
      value(EV_DEST) type RFCDEST .
  class-methods CHECK_JOB_STATUS
    importing
      !IV_STEP type ref to ZCL_AFC_STEP
      !IV_DEST type RFCDEST .
  class-methods CHECK_CHAIN_STATUS
    importing
      !IV_STEP type ref to ZCL_AFC_STEP
      !IV_DEST type RFCDEST .
  class-methods CHECK_PAPM_STATUS
    importing
      !IV_STEP type ref to ZCL_AFC_STEP
      !IV_DEST type RFCDEST .
  class-methods TIMEOUT
    importing
      !IV_STEP type ref to ZCL_AFC_STEP .
ENDCLASS.



CLASS ZCL_AFC_TASK_CHECKER IMPLEMENTATION.


  METHOD check_chain_status.

*--------------------------------------------------------------------*
* Verifica lo stato di una process chain in esecuzione.
*
* Il controllo viene eseguito localmente oppure sul sistema remoto
* tramite la destinazione RFC ricevuta in ingresso. Lo stato restituito
* dalla funzione di controllo viene applicato allo step.
*--------------------------------------------------------------------*

    DATA lv_status  TYPE zafc_de_stato_tec.
    DATA(ls_step) = iv_step->get_step( ).

    CLEAR: lv_status.
    IF iv_dest IS NOT INITIAL.
      CALL FUNCTION 'Z_AFC_CHECK_CHAIN_STAT' DESTINATION iv_dest
        EXPORTING
          i_chain  = iv_step->as_afc_step_cust-z_step_name
          i_logid  = ls_step-zchain_logid
        IMPORTING
          e_status = lv_status.
    ELSE.
      CALL FUNCTION 'Z_AFC_CHECK_CHAIN_STAT'
        EXPORTING
          i_chain  = iv_step->as_afc_step_cust-z_step_name
          i_logid  = ls_step-zchain_logid
        IMPORTING
          e_status = lv_status.
    ENDIF.

    IF lv_status IS NOT INITIAL.
      iv_step->update_stato_tecnico( iv_afc_stato_tech = lv_status ).
    ENDIF.

  ENDMETHOD.


  METHOD check_job_status.

*--------------------------------------------------------------------*
* Verifica lo stato di un job batch associato a uno step.
*
* Il controllo viene eseguito localmente oppure sul sistema remoto
* tramite la destinazione RFC ricevuta in ingresso. Se viene restituito
* uno stato valido, questo viene aggiornato sullo step.
*--------------------------------------------------------------------*

    DATA lv_status  TYPE zafc_de_stato_tec.
    DATA(ls_step) = iv_step->get_step( ).

    CLEAR: lv_status.
    IF iv_dest IS NOT INITIAL.
      CALL FUNCTION 'Z_AFC_CHECK_JOB_STAT' DESTINATION iv_dest
        EXPORTING
          i_jobname  = ls_step-zjobname
          i_jobcount = ls_step-zjobcount
        IMPORTING
          e_status   = lv_status.
    ELSE.
      CALL FUNCTION 'Z_AFC_CHECK_JOB_STAT'
        EXPORTING
          i_jobname  = ls_step-zjobname
          i_jobcount = ls_step-zjobcount
        IMPORTING
          e_status   = lv_status.
    ENDIF.

    IF lv_status IS INITIAL.
* controllo spostato nel runner
*      timeout( iv_step = iv_step ).
    ELSE.
      iv_step->update_stato_tecnico( iv_afc_stato_tech = lv_status ).
    ENDIF.

  ENDMETHOD.


  METHOD check_papm_status.

*--------------------------------------------------------------------*
* Verifica lo stato di esecuzione di un job PAPM.
*
* Il metodo richiama la funzione di controllo del job utilizzando il
* nome e il numero del job associati allo step e, se disponibile,
* aggiorna lo stato tecnico dello step.
*--------------------------------------------------------------------*

    DATA lv_status  TYPE zafc_de_stato_tec.
    DATA(ls_step) = iv_step->get_step( ).

    CLEAR: lv_status.
    CALL FUNCTION 'Z_AFC_CHECK_PAPM_RUN_STAT'
      EXPORTING
        i_jobname  = ls_step-zjobname
        i_jobcount = ls_step-zjobcount
      IMPORTING
        e_status   = lv_status.

    IF lv_status IS INITIAL.
*      timeout( iv_step = iv_step ).
    ELSE.
      iv_step->update_stato_tecnico( iv_afc_stato_tech = lv_status ).
    ENDIF.

  ENDMETHOD.


  METHOD check_status.

*--------------------------------------------------------------------*
* Verifica lo stato tecnico dello step in base alla tipologia configurata.
*
* Il metodo recupera la destinazione RFC del sistema target e indirizza
* il controllo alla logica specifica per programmi, process chain o
* processi PAPM.
*--------------------------------------------------------------------*

*    DATA(lv_dest) = get_destination( is_cust = iv_step->as_afc_step_cust ).

    zcl_afc_db=>get_rfc_destination(
      EXPORTING
        iv_id_system             =  iv_step->as_afc_step_cust-zid_system
      IMPORTING
        ev_desination            =  DATA(lv_dest)
        ev_error                 =  DATA(lv_dest_err)
    ).
    IF lv_dest_err IS NOT INITIAL .
      iv_step->update_stato_tecnico(
        EXPORTING
          iv_afc_stato_tech = zcl_afc_db=>cv_tec_onhold
          iv_message        = lv_dest_err
      ).
      EXIT.
    ENDIF.

    CASE iv_step->as_afc_step_cust-z_step_type.

      WHEN 'PRG'.
        check_job_status(
          EXPORTING
            iv_step = iv_step                 " Classe per la gestione di un singolo step
            iv_dest = lv_dest                 " Destinazione logica (viene indicata alla chiamata funzione)
        ).

      WHEN 'CHAIN'.
        check_chain_status(
          EXPORTING
            iv_step = iv_step                 " Classe per la gestione di un singolo step
            iv_dest = lv_dest                 " Destinazione logica (viene indicata alla chiamata funzione)
        ).

      WHEN 'PAPM'.
        check_papm_status(
          EXPORTING
            iv_step = iv_step                 " Classe per la gestione di un singolo step
            iv_dest = lv_dest                 " Destinazione logica (viene indicata alla chiamata funzione)
        ).

    ENDCASE.

  ENDMETHOD.


  method CLASS_CONSTRUCTOR.

    DATA ls_task_details TYPE ty_task_details.

*    DATA(lt_open_task) = zcl_afc_db=>get_task_list( ir_stato_tec = VALUE #( ( sign = 'I' option = 'EQ' low = zcl_afc_db=>cv_tec_ip ) )
    DATA(lt_open_task) = zcl_afc_db=>get_task_list( ir_stato_log = VALUE #( ( sign = 'I' option = 'EQ' low = zcl_afc_db=>cv_log_wip ) )
                                               ).

    LOOP AT lt_open_task INTO DATA(ls_task).
      ls_task_details = CORRESPONDING #( ls_task ).

      DATA(lt_step) =  zcl_afc_db=>get_task_step_list( iv_id_transazione = ls_task-zid_transazione
                                                         iv_id_task        = ls_task-zid_task     ).

      SORT lt_step BY zid_step.

      LOOP AT lt_step INTO DATA(ls_step).
        APPEND zcl_afc_step=>factory( is_afc_step =  ls_step ) TO ls_task_details-tcl_step.
      ENDLOOP.

        APPEND ls_task_details TO at_task_details.

    ENDLOOP.

    SORT at_task_details BY zid_transazione.

  endmethod.


  METHOD execute.

*--------------------------------------------------------------------*
* Verifica gli step attualmente in esecuzione dei task caricati.
*
* Per ogni task individua il prossimo step in stato tecnico In Progress
* e ne controlla lo stato sul sistema di esecuzione corrispondente.
*--------------------------------------------------------------------*

    LOOP AT at_task_details INTO DATA(ls_task_details).


      DATA(lo_next_step) = get_next_step( it_task_step = ls_task_details-tcl_step ).

      CHECK lo_next_step IS BOUND.

      check_status( iv_step = lo_next_step ).

    ENDLOOP.

  ENDMETHOD.


  METHOD get_destination.

*--------------------------------------------------------------------*
* Recupera la destinazione RFC associata al sistema configurato per
* lo step.
*
* Il metodo legge la configurazione dalla tabella ZAFC_CONN e restituisce
* la destinazione RFC, se presente.
*--------------------------------------------------------------------*

    CLEAR: ev_dest.
    SELECT SINGLE * INTO @DATA(ls_conn)
      FROM zafc_conn
     WHERE zid_system = @is_cust-zid_system
      .
    IF sy-subrc EQ 0.
      ev_dest = ls_conn-zdestination.
    ENDIF.

  ENDMETHOD.


  METHOD get_next_step.

*--------------------------------------------------------------------*
* Individua il prossimo step attualmente in esecuzione.
*
* Il metodo analizza gli step del task e restituisce il primo step con
* stato tecnico In Progress. Se non viene trovato alcuno step in corso,
* non viene restituito alcun riferimento.
*--------------------------------------------------------------------*

    LOOP AT it_task_step INTO DATA(lo_step).

      DATA(lv_tabix) = sy-tabix.
      DATA(lv_stato_tecnico) = lo_step->get_stato_tecnico( ).
      DATA(lv_stato_logico) = lo_step->get_stato_logico( ).

      IF lv_stato_tecnico <> zcl_afc_db=>cv_tec_ip.  " Running
        CONTINUE.
      ENDIF.

      ro_next_step = lo_step.
      EXIT.

    ENDLOOP.

  ENDMETHOD.


  METHOD timeout.

*    DATA: lv_date_1  TYPE aldate,
*          lv_time_1  TYPE altime,
*          lv_date_2  TYPE aldate,
*          lv_time_2  TYPE altime,
*          lv_seconds TYPE int4,
*          lv_hours   TYPE int4.
*
*    CHECK iv_step->as_afc_step_cust-z_step_timeout <> 0.
*
*    "verifica se supera il numero massimo di ore consentite
*    IF iv_step->as_afc_step_cust-z_step_type = 'PRG'
*    OR iv_step->as_afc_step_cust-z_step_type = 'PAPM'.
*
*      DATA(ls_step) = iv_step->get_step( ).
*
*      lv_date_1 = sy-datum.
*      lv_time_1 = sy-uzeit.
*      lv_date_2 = ls_step-zdata.
*      lv_time_2 = ls_step-zora.
*      CLEAR: lv_seconds,
*             lv_hours.
*
*      CALL FUNCTION 'SALP_SM_CALC_TIME_DIFFERENCE'
*        EXPORTING
*          date_1  = lv_date_1
*          time_1  = lv_time_1
*          date_2  = lv_date_2
*          time_2  = lv_time_2
*        IMPORTING
*          seconds = lv_seconds.
*
*      lv_hours = lv_seconds / 3600.
*
*      IF lv_hours > iv_step->as_afc_step_cust-z_step_timeout.
*
*        CALL FUNCTION 'BP_JOB_ABORT'
*          EXPORTING
*            jobcount                   = ls_step-zjobname
*            jobname                    = ls_step-zjobcount
*          EXCEPTIONS
*            checking_of_job_has_failed = 1
*            job_abort_has_failed       = 2
*            job_does_not_exist         = 3
*            job_is_not_active          = 4
*            no_abort_privilege_given   = 5
*            OTHERS                     = 6.
*        IF sy-subrc <> 0.
** Implement suitable error handling here
*        ENDIF.
*
*        iv_step->update_stato_logico( iv_afc_stato_logic = zcl_afc_db=>cv_log_onhold ).
*        iv_step->update_stato_tecnico( iv_afc_stato_tech = zcl_afc_db=>cv_tec_onhold ).
*
*        zcl_afc_db=>update_stato_task(
*          EXPORTING
*            iv_stato_log      = zcl_afc_db=>cv_log_onhold
*            iv_id_task        = ls_step-zid_task
*            iv_id_transazione = ls_step-zid_transazione )
*            .
*      ENDIF.
*
*    ENDIF.

  ENDMETHOD.
ENDCLASS.
