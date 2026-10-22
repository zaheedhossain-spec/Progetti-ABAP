CLASS zcl_afc_task_runner DEFINITION
  PUBLIC
  CREATE PROTECTED .

  PUBLIC SECTION.

    CLASS-METHODS class_constructor .
    CLASS-METHODS execute .
  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES:
      tt_o_step TYPE STANDARD TABLE OF REF TO zcl_afc_step WITH EMPTY KEY .
    TYPES:
      BEGIN OF ty_task_details.
        INCLUDE TYPE zafc_task.
        TYPES:  tcl_step TYPE tt_o_step,
      END OF ty_task_details .
    TYPES:
      tt_task_detail TYPE STANDARD TABLE OF ty_task_details .

    CLASS-DATA at_task_details TYPE tt_task_detail .

    CLASS-METHODS check_on_hold_task
      IMPORTING
        VALUE(io_step)    TYPE REF TO zcl_afc_step
      RETURNING
        VALUE(rv_on_hold) TYPE abap_bool .
    CLASS-METHODS get_next_step
      IMPORTING
        !it_task_step       TYPE tt_o_step
      RETURNING
        VALUE(ro_next_step) TYPE REF TO zcl_afc_step .
ENDCLASS.



CLASS ZCL_AFC_TASK_RUNNER IMPLEMENTATION.


  METHOD check_on_hold_task.

*--------------------------------------------------------------------*
* Verifica se lo step richiede il blocco del task.
*
* Se lo step si trova in stato tecnico KO o ON HOLD e non è ancora in
* stato logico ON HOLD, il metodo aggiorna lo stato logico dello step.
* In presenza di un errore di tipo B, restituisce ABAP_TRUE
* per segnalare che anche il task deve essere posto ON HOLD.
*--------------------------------------------------------------------*

    IF ( ( io_step->get_stato_tecnico( ) = zcl_afc_db=>cv_tec_ko OR io_step->get_stato_tecnico( ) = zcl_afc_db=>cv_tec_onhold )
       AND io_step->get_stato_logico( ) <> zcl_afc_db=>cv_log_onhold  )                                                                        .
      io_step->update_stato_logico( iv_afc_stato_logic =  zcl_afc_db=>cv_log_onhold ).
      IF io_step->get_customizing_step( )-z_f_error_type = 'B'.
        rv_on_hold = abap_true.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  METHOD class_constructor.

    DATA ls_task_details TYPE ty_task_details.

    DATA(lt_open_task) = zcl_afc_db=>get_task_list( ir_stato_log = VALUE #( ( sign = 'I' option = 'EQ' low = zcl_afc_db=>cv_log_new )
                                                                            ( sign = 'I' option = 'EQ' low = zcl_afc_db=>cv_log_wip )
                                                                               )
                                               ).

*    DELETE lt_open_task WHERE zstato_logico = zcl_afc_db=>cv_log_completed.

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
  ENDMETHOD.


  METHOD execute.

*--------------------------------------------------------------------*
* Gestisce il ciclo di elaborazione dei task e dei relativi step.
*
* Il metodo verifica lo stato di ciascuno step, gestisce eventuali
* condizioni di errore o ON HOLD, esegue i controlli preliminari,
* avvia gli step e ne verifica l'esito finale.
*
* Al termine aggiorna lo stato logico del task in base all'esito degli
* step: WIP, COMPLETED, COMPLETED WITH WARNINGS, COMPLETED WITH ERROR
* oppure ON HOLD in caso di errore bloccante.
*--------------------------------------------------------------------*

    DATA: lv_stato_task TYPE zafc_de_stato_log,
          lv_comp_cnt   TYPE i,
          lv_wrng_cnt   TYPE i.

    LOOP AT at_task_details ASSIGNING FIELD-SYMBOL(<fs_task_details>).
*      DATA(lv_stato_task) = zcl_afc_db=>cv_log_completed.

      LOOP AT <fs_task_details>-tcl_step INTO DATA(lo_step).

        " Initial check + Submit Step
        IF lo_step->get_stato_tecnico( ) = zcl_afc_db=>cv_tec_new OR
           lo_step->get_stato_tecnico( ) = zcl_afc_db=>cv_tec_ready.

          DATA(lv_init_chek) = lo_step->initial_check( ).

          IF lv_init_chek = abap_true.
            lo_step->submit( ).
          ENDIF.

          IF lo_step->get_stato_logico( ) = zcl_afc_db=>cv_log_wip AND <fs_task_details>-zstato_logico = zcl_afc_db=>cv_log_new .
            lv_stato_task = zcl_afc_db=>cv_log_wip.
            CONTINUE.
          ENDIF.

        ENDIF.

        "Final Chek
        IF    lo_step->get_stato_tecnico( ) = zcl_afc_db=>cv_tec_ok
          AND ( lo_step->get_stato_logico( )  = zcl_afc_db=>cv_log_wip OR lo_step->get_stato_logico( )  = zcl_afc_db=>cv_log_new ).

          lo_step->final_check( ).

        ENDIF.

        " Check stato step bloccante
        IF lo_step->get_stato_logico( )  = zcl_afc_db=>cv_log_comp_err OR
           lo_step->get_stato_logico( )  = zcl_afc_db=>cv_log_onhold.
          IF lo_step->get_customizing_step( )-z_f_error_type = 'B'.
            lv_stato_task =   lo_step->get_stato_logico( ).
          ENDIF.
          EXIT.
        ENDIF.


        IF lo_step->get_stato_logico( ) = zcl_afc_db=>cv_log_comp_wrg.
          ADD 1 TO lv_wrng_cnt.
        ENDIF.

        IF lo_step->get_stato_logico( ) = zcl_afc_db=>cv_log_completed.
          ADD 1 TO lv_comp_cnt.
        ENDIF.

        CLEAR: lv_init_chek.
      ENDLOOP.

      IF lv_comp_cnt + lv_wrng_cnt = lines( <fs_task_details>-tcl_step ).
        IF lv_wrng_cnt > 0.
          lv_stato_task = zcl_afc_db=>cv_log_comp_wrg.
        ELSE.
          lv_stato_task =  zcl_afc_db=>cv_log_completed.
        ENDIF.
      ENDIF.

      IF lv_stato_task IS NOT INITIAL AND lv_stato_task <> <fs_task_details>-zstato_logico.
        zcl_afc_db=>update_stato_task(
          EXPORTING
            iv_stato_log      =  lv_stato_task
            iv_id_task        =  <fs_task_details>-zid_task
            iv_id_transazione =  <fs_task_details>-zid_transazione
        ).
      ENDIF.

      CLEAR: lv_comp_cnt,lv_wrng_cnt,lv_stato_task.
    ENDLOOP.

  ENDMETHOD.


  METHOD get_next_step.

*--------------------------------------------------------------------*
* Individua il prossimo step da elaborare.
*
* Il metodo analizza gli step in ordine e restituisce il primo step che
* non risulta già avviato, completato o in una condizione di errore o
* ON HOLD.
*
* Gli step completati correttamente o con warning vengono ignorati,
* mentre l'elaborazione si interrompe in presenza di uno step già in
* corso, fallito o sospeso.
*--------------------------------------------------------------------*

    LOOP AT it_task_step INTO DATA(lo_step).
      DATA(lv_tabix) = sy-tabix.
      DATA(lv_stato_tecnico) = lo_step->get_stato_tecnico( ).
      DATA(lv_stato_logico) = lo_step->get_stato_logico( ).

      IF    lv_stato_tecnico = zcl_afc_db=>cv_tec_ip  " Step già avviato
        OR  lv_stato_tecnico = zcl_afc_db=>cv_tec_ko  " Step terminato con errore
        OR  lv_stato_tecnico = zcl_afc_db=>cv_tec_onhold  " Step On Hold
        OR  lv_stato_logico  = zcl_afc_db=>cv_log_wip  " POST Activities già avviate
        OR  lv_stato_logico  = zcl_afc_db=>cv_log_comp_err  " Errore nelle POS Activities
        OR  lv_stato_logico  = zcl_afc_db=>cv_log_onhold.  " POST Activities già avviate On Hold

        EXIT.
      ENDIF.

      IF lv_stato_logico = zcl_afc_db=>cv_log_comp_wrg OR lv_stato_logico = zcl_afc_db=>cv_log_completed . "Post activitie completate
        CONTINUE.
      ENDIF.


      ro_next_step = lo_step.
      EXIT.

    ENDLOOP.


  ENDMETHOD.
ENDCLASS.
