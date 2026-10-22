*&---------------------------------------------------------------------*
*& Include          ZAFC_DASHBOARD_CLASS
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Include          ZCOCAI0004
*&---------------------------------------------------------------------*
CLASS lcl_handler DEFINITION.

  PUBLIC SECTION.
    CLASS-METHODS : handle_toolbar
                FOR EVENT toolbar OF cl_gui_alv_grid
      IMPORTING e_object e_interactive.

    CLASS-METHODS : handle_user_command
                FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.

    CLASS-METHODS: handle_hotspot_click
                FOR EVENT hotspot_click OF cl_gui_alv_grid
      IMPORTING e_row_id e_column_id es_row_no.

    CLASS-METHODS: handle_on_f4
                FOR EVENT onf4 OF cl_gui_alv_grid
      IMPORTING e_fieldname es_row_no er_event_data e_display.

ENDCLASS.

CLASS lcl_handler IMPLEMENTATION.

  METHOD handle_toolbar.

    DATA : is_btn TYPE stb_button.

    is_btn-function  = '&CHANGE'.
    is_btn-text      = 'Modifica stato'.
    is_btn-quickinfo = 'Modifica stato'.
    is_btn-disabled  = ' '.
    APPEND is_btn TO e_object->mt_toolbar.

    CLEAR is_btn.
    is_btn-function  = '&REFR_TAB'.
*    is_btn-text      = 'Refresh'.
    is_btn-quickinfo = 'Refresh'.
    is_btn-icon      = icon_refresh.
    is_btn-disabled  = ' '.
    APPEND is_btn TO e_object->mt_toolbar.

  ENDMETHOD.

  METHOD handle_user_command.

    DATA: lv_valid TYPE c,
          lv_error TYPE abap_bool VALUE abap_false.

*   Flush dati editati
    c_alv1->check_changed_data( IMPORTING e_valid = lv_valid ).
    IF lv_valid IS INITIAL.
      RETURN.
    ENDIF.

    CASE e_ucomm.

      WHEN '&REFR_TAB'.
        CLEAR gt_data.
        PERFORM fetch_data.
        c_alv1->refresh_table_display( ).
      WHEN '&CHANGE'.

        DATA:
          lt_rows TYPE lvc_t_row,
          ls_row  TYPE lvc_s_row,
          ls_data TYPE ty_data.

        c_alv1->get_selected_rows(
          IMPORTING
            et_index_rows = lt_rows ).

        IF lt_rows IS INITIAL OR lines( lt_rows ) = 0.
          MESSAGE i004(zafc_msg).
          RETURN.
        ENDIF.

        LOOP AT lt_rows INTO ls_row.
*
          READ TABLE gt_data INTO ls_data INDEX ls_row-index.  "Qui ho la riga appena stata modificata
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

*********************         Controlli change stati

*          READ TABLE gt_old INTO DATA(ls_old) INDEX ls_row-index.  "Qui ho la riga originale
*          IF sy-subrc <> 0.
*            CONTINUE.
*          ENDIF.
*
*
*          IF ls_old-step_stato_tecnico <> ls_data-step_stato_tecnico.
*             IF ls_data-step_stato_tecnico <> 0.
*               CONTINUE.
*             ELSE.
*               IF ( ls_old-step_stato_tecnico <> 3 AND       "OK      -> NEW PERMESSO, PROCEDI
*                    ls_old-step_stato_tecnico <> 4 AND       "KO      -> NEW PERMESSO, PROCEDI
*                    ls_old-step_stato_tecnico <> 5 ).        "ON-HOLD -> MEW PERMESSO, PROCEDI
*                 CONTINUE.
*               ENDIF.
*             ENDIF.
*          ENDIF.
*
*
*          IF ls_old-step_stato_logico <> ls_data-step_stato_logico.
*            IF ls_data-step_stato_tecnico <> 0.
*              CONTINUE.
*            ENDIF.
*            IF ( ls_old-step_stato_logico <> 1 AND       "WIP     -> NEW PERMESSO, PROCEDI
*                 ls_old-step_stato_logico <> 4 AND       "ERROR   -> NEW PERMESSO, PROCEDI
*                 ls_old-step_stato_logico <> 5 ).        "ON-HOLD -> MEW PERMESSO, PROCEDI
*              CONTINUE.
*            ENDIF.
*          ENDIF.
*
*
*        IF ls_old-task_stato_tecnico <> ls_data-task_stato_tecnico.
*
*          "E' possibile modificare il vecchio stato tenico quando esso è (3), (4), (5) solo in NEW (0) o in WIP (2). Se vedi altri stati tecnici vecchi e nuovi non proseguire
*          IF ls_data-task_stato_tecnico <> 0 OR
*             ls_data-task_stato_tecnico <> 2 OR
*             ls_old-task_stato_tecnico <> 3 OR
*             ls_old-task_stato_tecnico <> 4 OR
*             ls_old-task_stato_tecnico <> 5.
*
*              CONTINUE.
*
*          ENDIF.
*
*          "Se sia lo stato tencico vecchio dello step che quello nuovo sono ammessi allora controlla tutti gli stati tecnici degli step associati al task corrente
*          DATA(lv_non_zero_found) = abap_false.
*
*          SELECT old~step_stato_tecnico
*            FROM @gt_old AS old
*            WHERE old~zid_transazione = @ls_old-zid_transazione
*              AND old~zlentity        = @ls_old-zlentity
*              AND old~zperiodo        = @ls_old-zperiodo
*              AND old~zid_task        = @ls_old-zid_task
*          INTO TABLE @DATA(lt_statitecnici).
*
*          LOOP AT lt_statitecnici INTO DATA(ls_stato).
*
*            IF ls_stato-step_stato_tecnico <> 0.
*              lv_non_zero_found = abap_true.
*              EXIT.
*            ENDIF.
*
*          ENDLOOP.
*
*
*          "E' possibile effettuare il cambio del vecchio stato tecnico a WIP (2) solo se almeno uno step tecnico del task è diverso da NEW (0)
*          "E' possibile effettuare il cambio del vecchio stato tecnico a NEW (0) solo se tutti gli step tecnici del task sono uguali a NEW (0)
*          IF lv_non_zero_found = abap_true.
*
*            IF ls_data-task_stato_tecnico <> 2.
*              CONTINUE.
*            ENDIF.
*          ELSE.
*            IF ls_data-task_stato_tecnico <> 0.
*              CONTINUE.
*            ENDIF.
*          ENDIF.
*
*********************         Controlli change stati

*         Sostituibile anche con il metodo della classe task
          UPDATE zafc_step
            SET zstato_tecnico = ls_data-step_stato_tecnico
                zstato_logico  = ls_data-step_stato_logico
            WHERE zid_transazione = ls_data-zid_transazione
              AND zlentity        = ls_data-zlentity
              AND zid_task        = ls_data-zid_task
              AND zid_step        = ls_data-zid_step.

          IF sy-subrc = 0.
            COMMIT WORK.
            PERFORM determine_icon USING ls_row-index.
          ELSE.
            ROLLBACK WORK.
            lv_error = abap_true.
            EXIT.
          ENDIF.

*          UPDATE zafc_task
*          SET zstato_tecnico = ls_data-task_stato_tecnico
*          WHERE zid_transazione = ls_data-zid_transazione
*          AND zlentity        = ls_data-zlentity
*          AND zid_task        = ls_data-zid_task.
*
*          IF sy-subrc = 0.
*            COMMIT WORK.
*          ELSE.
*            ROLLBACK WORK.
*            lv_error = abap_true.
*            EXIT.
*          ENDIF.

          "gt_old[] = gt_data[]
          zcl_afc_db=>update_stato_task_from_step(
            EXPORTING
              iv_id_task        = ls_data-zid_task                 " ID transazione
              iv_id_transazione = ls_data-zid_transazione                 " ID Task
          ).

        ENDLOOP.

        IF lv_error = abap_false.
          MESSAGE s005(zafc_msg).
        ELSE.
          MESSAGE e006(zafc_msg).
        ENDIF.

        PERFORM fetch_data.
        LEAVE TO SCREEN 100.

    ENDCASE.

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
    ENDCASE.
  ENDMETHOD.

  METHOD handle_on_f4.


  ENDMETHOD.

ENDCLASS.
