*&---------------------------------------------------------------------*
*& Include          ZAFC_DASHBOARD_CLASS
*&---------------------------------------------------------------------*

CLASS lcl_handler DEFINITION.

  PUBLIC SECTION.
    CLASS-METHODS : handle_toolbar
                FOR EVENT toolbar OF cl_gui_alv_grid
      IMPORTING e_object e_interactive,

      handle_user_command
                  FOR EVENT user_command OF cl_gui_alv_grid
        IMPORTING e_ucomm,

      handle_hotspot_click
                  FOR EVENT hotspot_click OF cl_gui_alv_grid
        IMPORTING e_row_id e_column_id es_row_no,

      handle_data_changed
                  FOR EVENT data_changed OF cl_gui_alv_grid
        IMPORTING er_data_changed e_onf4 e_onf4_before e_onf4_after e_ucomm.

  PRIVATE SECTION.
    CLASS-METHODS:
      set_to_new IMPORTING it_rows TYPE lvc_t_row iv_button TYPE syst_ucomm,
      update_selected IMPORTING it_rows TYPE lvc_t_row.

ENDCLASS.

CLASS lcl_handler IMPLEMENTATION.

  METHOD handle_toolbar.

    DATA : is_btn TYPE stb_button.

    e_object->mt_toolbar = VALUE #( BASE e_object->mt_toolbar
                                    ( function  = '&CHANGE'   quickinfo = 'Modifica stato' text = 'Modifica stato' )
                                    ( function  = '&REFR_TAB' quickinfo = 'Refresh'        icon = icon_refresh )
                                    ( function  = '&H_TO_NEW' quickinfo = 'Inizializza on Hold' text = 'Init. on Hold' )
                                    ( function  = '&E_TO_NEW' quickinfo = 'Inizializza Errot' text = 'Init. Error' )
                                    ( function  = '&H_TO_COMP' quickinfo = 'Completare on Hold' text = 'Comp. on Hold' )
                                    ( function  = '&E_TO_COMP' quickinfo = 'Completare Errot' text = 'Comp. Error' )
                                    ).

  ENDMETHOD.

  METHOD handle_user_command.

    DATA: lv_valid TYPE c,
          lv_error TYPE abap_bool VALUE abap_false,
          lv_ans.

*   Flush dati editati
    c_alv1->check_changed_data( IMPORTING e_valid = lv_valid ).
    IF lv_valid IS INITIAL.
      RETURN.
    ENDIF.

    DATA:
      lt_rows TYPE lvc_t_row,
      ls_row  TYPE lvc_s_row,
      ls_data TYPE ty_data.

    c_alv1->get_selected_rows(
      IMPORTING
        et_index_rows = lt_rows ).

    CASE e_ucomm.
      WHEN '&CHANGE'.
        update_selected( lt_rows  ).

      WHEN '&H_TO_NEW' OR '&E_TO_NEW' OR '&H_TO_COMP' OR '&E_TO_COMP'.
        set_to_new( it_rows = lt_rows  iv_button = e_ucomm ).
    ENDCASE.

*      WHEN '&REFR_TAB' AND Tutti gli altri bottoni.
    CLEAR: gt_data, gt_old, gt_modified_rows.
    PERFORM fetch_data.
    c_alv1->refresh_table_display( ).

  ENDMETHOD.

  METHOD set_to_new.
    DATA: lv_ans,
          lr_task  TYPE RANGE OF zafc_de_taskid,
          lv_quest TYPE string.

    CASE iv_button.
      WHEN '&H_TO_NEW'.
        lv_quest = |Selezionare le righe da inizializzare, altrimenti verranno inizializzati tutti gli Step on Hold |.
        DATA(lv_stato) = zcl_afc_db=>cv_log_onhold.
        DATA(lv_stato_tec) = zcl_afc_db=>cv_tec_new.
        DATA(lv_stato_log) = zcl_afc_db=>cv_log_new.
      WHEN '&E_TO_NEW'.
        lv_quest = |Selezionare le righe da inizializzare, altrimenti verranno inizializzati tutti gli step Completed With Error|.
        lv_stato = zcl_afc_db=>cv_log_comp_err.
        lv_stato_tec = zcl_afc_db=>cv_tec_new.
        lv_stato_log = zcl_afc_db=>cv_log_new.
      WHEN '&H_TO_COMP'.
        lv_quest = |Selezionare le righe da forzare a Completed , altrimenti verrano forzati tutti gli step on Hold|.
        lv_stato = zcl_afc_db=>cv_log_onhold.
        lv_stato_tec = zcl_afc_db=>cv_tec_ok.
        lv_stato_log = zcl_afc_db=>cv_log_completed.
      WHEN '&E_TO_COMP'.
        lv_quest = |Selezionare le righe da forzare a Completed, altrimenti verrano forzati tutti gli step Completed With Error|.
        lv_stato = zcl_afc_db=>cv_log_comp_err.
        lv_stato_tec = zcl_afc_db=>cv_tec_ok.
        lv_stato_log = zcl_afc_db=>cv_log_completed.
    ENDCASE.
    IF it_rows IS INITIAL OR lines( it_rows ) = 0.
      CALL FUNCTION 'POPUP_TO_CONFIRM'
        EXPORTING
          titlebar              = 'Conferma modifica massiva'
          text_question         = lv_quest
          icon_button_1         = CONV iconname( icon_checked )
          icon_button_2         = CONV iconname( icon_incomplete )
          display_cancel_button = 'X'
        IMPORTING
          answer                = lv_ans
        EXCEPTIONS
          text_not_found        = 1
          OTHERS                = 2.
      CHECK sy-subrc = 0.

      CASE lv_ans.
        WHEN '1'.
          LOOP AT gt_data INTO DATA(ls_data) WHERE step_stato_logico = lv_stato.
            zcl_afc_db=>update_stato_step(
              EXPORTING
                iv_stato_tec      = lv_stato_tec
                iv_stato_log      = lv_stato_log
                iv_id_step        = ls_data-zid_step
                iv_id_transazione = ls_data-zid_transazione
                iv_log_message    = TEXT-i01
            ).
          ENDLOOP.
        WHEN '2' OR 'A'.
          RETURN.
      ENDCASE.

    ELSE.
      LOOP AT it_rows INTO DATA(ls_row).
        zcl_afc_db=>update_stato_step(
              EXPORTING
                iv_stato_tec      = lv_stato_tec
                iv_stato_log      = lv_stato_log
                iv_id_step        = gt_data[ ls_row-index ]-zid_step
                iv_id_transazione = gt_data[ ls_row-index ]-zid_transazione
                iv_log_message    = TEXT-i01
            ).
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD update_selected.
    IF it_rows IS INITIAL OR lines( it_rows ) = 0.
      MESSAGE i004(zafc_msg).
      RETURN.
    ENDIF.

    LOOP AT it_rows INTO DATA(ls_row).
*
      READ TABLE gt_data INTO DATA(ls_data) INDEX ls_row-index.  "Qui ho la riga appena stata modificata
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      zcl_afc_db=>update_stato_step(
        EXPORTING
          iv_stato_tec      = ls_data-step_stato_tecnico
          iv_stato_log      = ls_data-step_stato_logico
          iv_id_step        = ls_data-zid_step
          iv_id_transazione = ls_data-zid_transazione
          iv_log_message    = TEXT-i01                          " Messaggio Warning/error
      ).

      zcl_afc_db=>update_stato_task_from_step(
        EXPORTING
          iv_id_task        = ls_data-zid_task
          iv_id_transazione = ls_data-zid_transazione
      ).

    ENDLOOP.

    MESSAGE s005(zafc_msg).
  ENDMETHOD.
  METHOD handle_hotspot_click.
    DATA: lv_width     TYPE i VALUE 180,
          lv_height    TYPE i VALUE 20,
          lv_start_col TYPE i,
          lv_start_row TYPE i,
          lv_end_col   TYPE i,
          lv_end_row   TYPE i.

    READ TABLE gt_data INTO DATA(ls_data) INDEX e_row_id-index.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.

    CASE e_column_id.
      WHEN 'LOG'.
        IF ls_data-log = icon_list.
          CLEAR gt_fcat_log.

          CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
            EXPORTING
              i_structure_name = 'ZAFC_LOG'
            CHANGING
              ct_fieldcat      = gt_fcat_log.

          IF sy-subrc <> 0.

          ENDIF.

          LOOP AT gt_fcat_log ASSIGNING FIELD-SYMBOL(<fs_fcat>).

            CASE <fs_fcat>-fieldname.
              WHEN 'ZJOBNAME'
                OR 'ZCHAIN_LOGID'.

                <fs_fcat>-no_out = abap_true.
            ENDCASE.

          ENDLOOP.

          SELECT *
          FROM zafc_log
          WHERE zid_transazione = @ls_data-zid_transazione
          AND zid_task = @ls_data-zid_task
          AND zid_step = @ls_data-zid_step
          INTO TABLE @DATA(lt_log).

          IF lt_log IS NOT INITIAL.

*           Calcolo per centratura
            lv_start_col = ( sy-scols - lv_width ) / 2.
            lv_start_row = ( sy-srows - lv_height ) / 2 - 5.
            lv_end_col   = lv_start_col + lv_width.
            lv_end_row   = lv_start_row + lv_height.

            CALL FUNCTION 'REUSE_ALV_POPUP_TO_SELECT'
              EXPORTING
                i_title               = 'Messaggi di LOG'
                i_tabname             = 'LT_LOG'
                it_fieldcat           = gt_fcat_log
                i_callback_program    = sy-repid
                i_zebra               = 'X'
                i_screen_start_column = lv_start_col
                i_screen_start_line   = lv_start_row
                i_screen_end_column   = lv_end_col
                i_screen_end_line     = lv_end_row
              TABLES
                t_outtab              = lt_log.

          ENDIF.
        ENDIF.

      WHEN 'ZJOBCOUNT'.

*        CALL FUNCTION 'BP_JOBLOG_SHOW'
*         EXPORTING
*            jobname  = ls_data-zjobname
*            jobcount = ls_data-zjobcount
*         EXCEPTIONS
*           error_reading_jobdata           = 1
*           error_reading_joblog_data       = 2
*           JOBCOUNT_MISSING                = 3
*           JOBLOG_DOES_NOT_EXIST           = 4
*           JOBLOG_IS_EMPTY                 = 5
*           JOBLOG_SHOW_CANCELED            = 6
*           JOBNAME_MISSING                 = 7
*           JOB_DOES_NOT_EXIST              = 8
*           NO_JOBLOG_THERE_YET             = 9
*           NO_SHOW_PRIVILEGE_GIVEN         = 10
*           OTHERS                          = 11.

        IF ls_data-zjobcount IS NOT INITIAL.
          gv_show_jobname  = ls_data-zjobname.
          gv_show_jobcount = ls_data-zjobcount.
          cl_gui_cfw=>set_new_ok_code( 'SHOW_JOBLOG' ).
        ENDIF.

*        DATA: lt_joblog TYPE TABLE OF tbtc5.
*
*        CALL FUNCTION 'BP_JOBLOG_READ'
*          EXPORTING
*            jobname  = ls_data-zjobname
*            jobcount = ls_data-zjobcount
*          TABLES
*            joblogtbl = lt_joblog
*          EXCEPTIONS
*            cant_read_joblog      = 1
*            jobcount_missing      = 2
*            joblog_does_not_exist = 3
*            joblog_is_empty       = 4
*            jobname_missing       = 5
*            job_does_not_exist    = 6
*            OTHERS                = 7.
*
*        IF lt_joblog IS NOT INITIAL.
*
**         Calcolo per centratura
*          lv_start_col = ( sy-scols - lv_width ) / 2.
*          lv_start_row = ( sy-srows - lv_height ) / 2 - 5.
*          lv_end_col   = lv_start_col + lv_width.
*          lv_end_row   = lv_start_row + lv_height.
*
*          CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
*            EXPORTING
*              i_structure_name = 'TBTC5'
*            CHANGING
*              ct_fieldcat      = gt_fcat_job.
*
*          CALL FUNCTION 'REUSE_ALV_POPUP_TO_SELECT'
*            EXPORTING
*              i_title               = |Job Log { ls_data-zjobname }|
*              i_tabname             = 'LT_JOBLOG'
*              it_fieldcat           = gt_fcat_job
*              i_callback_program    = sy-repid
*              i_zebra               = abap_true
*              i_screen_start_column = lv_start_col
*              i_screen_start_line   = lv_start_row
*              i_screen_end_column   = lv_end_col
*              i_screen_end_line     = lv_end_row
*           TABLES
*              t_outtab              = lt_joblog.

*        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD handle_data_changed.

    DATA: lt_sel_rows TYPE lvc_t_row,
          ls_sel_row  TYPE lvc_s_row.

    FIELD-SYMBOLS <fs_data> TYPE ty_data.

    LOOP AT er_data_changed->mt_good_cells INTO DATA(ls_cell).

      READ TABLE gt_data ASSIGNING <fs_data> INDEX ls_cell-row_id.

      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      CASE ls_cell-fieldname.

        WHEN 'STEP_STATO_TECNICO'.

          <fs_data>-step_stato_tecnico = ls_cell-value.

          IF ls_cell-value = zcl_afc_db=>cv_tec_new.
            <fs_data>-step_stato_logico = zcl_afc_db=>cv_log_new.
            er_data_changed->modify_cell(
            EXPORTING
              i_row_id    = ls_cell-row_id
              i_fieldname = 'STEP_STATO_LOGICO'
              i_value     = zcl_afc_db=>cv_log_new ).
          ENDIF.

          PERFORM determine_description USING ls_cell-row_id.
*          PERFORM determine_icons.

          er_data_changed->modify_cell(
            EXPORTING
              i_row_id    = ls_cell-row_id
              i_fieldname = 'DESCR_STAT_TECN'
              i_value     = <fs_data>-descr_stat_tecn ).

          er_data_changed->modify_cell(
            EXPORTING
              i_row_id    = ls_cell-row_id
              i_fieldname = 'DESCR_STAT_LOG'
              i_value     = <fs_data>-descr_stat_log ).

          er_data_changed->modify_cell(
            EXPORTING
              i_row_id    = ls_cell-row_id
              i_fieldname = 'ICON'
              i_value     = <fs_data>-icon ).

        WHEN 'STEP_STATO_LOGICO'.

          <fs_data>-step_stato_logico = ls_cell-value.

          PERFORM determine_description USING ls_cell-row_id.

          er_data_changed->modify_cell(
            EXPORTING
              i_row_id    = ls_cell-row_id
              i_fieldname = 'DESCR_STAT_LOG'
              i_value     = <fs_data>-descr_stat_log ).

      ENDCASE.

      c_alv1->get_selected_rows(
        IMPORTING
          et_index_rows = lt_sel_rows ).

      "Se entrambe le celle sono uguali a quelle originarie presente in gt_old allora deseleziona la riga, se almeno una è diversa colora la riga
      IF gt_data[ ls_cell-row_id ]-step_stato_tecnico <> gt_old[ ls_cell-row_id ]-step_stato_tecnico OR gt_data[ ls_cell-row_id ]-step_stato_logico <> gt_old[ ls_cell-row_id ]-step_stato_logico.
        " Seleziona la riga
        ls_sel_row-index = ls_cell-row_id.

        READ TABLE gt_modified_rows WITH KEY index = ls_cell-row_id TRANSPORTING NO FIELDS.

        IF sy-subrc <> 0.
          APPEND ls_sel_row TO gt_modified_rows.
        ENDIF.

      ELSE.

        DELETE gt_modified_rows WHERE index = ls_cell-row_id.

      ENDIF.

      c_alv1->set_selected_rows( it_index_rows = gt_modified_rows ).

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
