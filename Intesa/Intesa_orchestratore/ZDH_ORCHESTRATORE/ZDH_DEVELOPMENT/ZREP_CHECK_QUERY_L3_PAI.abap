*&---------------------------------------------------------------------*
*& Include          ZREP_CHECK_QUERY_L3_PAI
*&---------------------------------------------------------------------*

  CLASS lcl_events IMPLEMENTATION.

    METHOD on_double_click.

      DATA lv_colname TYPE lvc_fname.

      DATA(lv_index) = e_row.
      lv_colname = e_column.
      READ TABLE gt_overview INTO gs_overview_200 INDEX lv_index.
      IF sy-subrc EQ 0 AND lv_colname NE 'QUERY'.
*        IF gs_overview_200-zcount NE 0.
*        IF gs_overview_200-zesiti_ko NE 0 OR gs_overview_200-zesiti_ok NE 0 OR gs_overview_200-zesiti_warning NE 0.
        IF gs_overview_200-zesiti_ko NE 0 OR gs_overview_200-zesiti_warning NE 0.

          CALL SCREEN 200.


*   SALV DISPLAY
*            TRY.
*             cl_salv_table=>factory(
*             IMPORTING
*               r_salv_table = DATA(lo_alv)
*             CHANGING
*               t_table      = lt_esiti ).
*
**                  PERFORM fieldcat_esiti USING lo_alv
**                                               ls_anag.
*                DO 35 TIMES.
*                  DATA long_text TYPE scrtext_l.
*                  DATA fieldcat TYPE lvc_fname.
*                  data indice TYPE c LENGTH 2.
*                  data campo(40).
*                  FIELD-SYMBOLS <FS_DYNAMIC> type any.
*                  ADD 1 TO indice.
*                  indice = |{ indice ALPHA = IN }|.
*                  fieldcat = 'CAMPO' && indice.
*                  campo = 'ls_anag-' && fieldcat.
*                  CLEAR long_text.
*
*                  ASSIGN (campo) TO <FS_DYNAMIC>.
*
*                  DATA(lo_column2) = lo_alv->get_columns( )->get_column( fieldcat ).
*                  IF <FS_DYNAMIC> IS ASSIGNED AND <FS_DYNAMIC> NE ''.
*                   long_text = <FS_DYNAMIC>.
*                   lo_column2->set_long_text( long_text ).
*                   lo_column2->set_medium_text( long_text(20) ).
*                   lo_column2->set_short_text( long_text(10) ).
*                  ELSE.
*                   lo_column2->set_visible( value  = if_salv_c_bool_sap=>false ).
*                  ENDIF.
*                ENDDO.
*
*               lo_alv->get_columns( )->set_optimize( abap_true ).
*               lo_alv->get_functions( )->set_default( abap_true ).
*               lo_alv->display( ).
*              CATCH: CX_SALV_MSG
*                     CX_SALV_NOT_FOUND.
*             ENDTRY.

        ENDIF.
      ENDIF.

      READ TABLE gt_overview INTO gs_overview_300 INDEX lv_index.
      IF sy-subrc EQ 0.
        IF lv_colname EQ 'QUERY'.
          IF gs_overview_300-query NE ''.
            CALL SCREEN 300.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDMETHOD.

    METHOD handle_toolbar.

      DATA: ls_toolbar  TYPE stb_button.

      CLEAR ls_toolbar.
      MOVE 3 TO ls_toolbar-butn_type.
      APPEND ls_toolbar TO e_object->mt_toolbar.
*           Append an icon to show booking table
      CLEAR ls_toolbar.
      MOVE 'REFRESH' TO ls_toolbar-function.
      MOVE icon_refresh TO ls_toolbar-icon.
      MOVE 'REFRESH' TO ls_toolbar-quickinfo.
      MOVE ' ' TO ls_toolbar-disabled.
      APPEND ls_toolbar TO e_object->mt_toolbar.


    ENDMETHOD.

    METHOD handle_user_command.
      CASE e_ucomm.
        WHEN 'REFRESH'.

          CLEAR: gt_overview[], gs_overview_ext, gt_overview_ext.

          PERFORM get_overview_data.

          " Copia i dati dalla tabella originale nella tabella estesa
          LOOP AT gt_overview INTO DATA(ls_overview).
            MOVE-CORRESPONDING ls_overview TO gs_overview_ext.

            " Assegna il valore di ordinamento basato su zstato
            CASE gs_overview_ext-zstato.
              WHEN '@42@'.
                gs_overview_ext-sort_order = 1.
              WHEN '@5C@'.
                gs_overview_ext-sort_order = 2.
              WHEN '@5B@'.
                gs_overview_ext-sort_order = 3.
              WHEN '@5D@'.
                gs_overview_ext-sort_order = 4.
              WHEN OTHERS.
                gs_overview_ext-sort_order = 99.
            ENDCASE.
            " Aggiungi il record alla tabella temporanea
            APPEND gs_overview_ext TO gt_overview_ext.
          ENDLOOP.

          " Ordina la tabella temporanea per sort_order
          SORT gt_overview_ext BY sort_order id_controllo timestamp_run.

          CLEAR: gt_overview[], gs_overview_ext, ls_overview.

          LOOP AT gt_overview_ext INTO gs_overview_ext.
            MOVE-CORRESPONDING gs_overview_ext TO ls_overview.
            APPEND ls_overview TO gt_overview.
          ENDLOOP.

          gt_stable_h-row = 'X'.
          gt_stable_h-col = 'X'.

          IF gv_last_esec EQ abap_true.
            SORT gt_overview[] BY id_controllo DESCENDING zesecuzione DESCENDING.
            DELETE ADJACENT DUPLICATES FROM gt_overview[] COMPARING id_controllo.
            SORT gt_overview[] BY zstato DESCENDING.
          ENDIF.

          CALL METHOD grid_100->refresh_table_display
            EXPORTING
              is_stable = gt_stable_h      " With Stable Rows/Columns
*             i_soft_refresh =                  " Without Sort, Filter, etc.
            EXCEPTIONS
              finished  = 1                " Display was Ended (by Export)
              OTHERS    = 2.
*           IF sy-subrc <> 0.
**            message id sy-msgid type sy-msgty number sy-msgno
**              with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*           ENDIF.
        WHEN OTHERS.
      ENDCASE.
    ENDMETHOD.


  ENDCLASS.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
  MODULE user_command_0100 INPUT.
    CASE sy-ucomm.
      WHEN '&BACK'.
        LEAVE TO SCREEN 0.
      WHEN '&EXIT'.
        LEAVE PROGRAM.
      WHEN 'BTN_ESEC'.
        IF gv_last_esec NE abap_true.
* VERSIONE ORIGINALE
*          gv_last_esec = abap_true.
*          SORT gt_overview[] BY id_controllo DESCENDING zesecuzione DESCENDING.
*          DELETE ADJACENT DUPLICATES FROM gt_overview[] COMPARING id_controllo.
*          btn_esec = 'Mostra tutte le esecuzioni'.
*Start of Zaheed 23.12.2024 18:12:34
*          gv_last_esec = abap_true.
*          SORT gt_overview[] BY timestamp_run DESCENDING.
*          READ TABLE gt_overview[] INTO DATA(ls_max_data) INDEX 1.
*          IF sy-subrc EQ 0.
*            DELETE gt_overview WHERE timestamp_run NE ls_max_data-timestamp_run.
*          ENDIF.
*          btn_esec = 'Mostra tutte le esecuzioni'.
          gv_last_esec = abap_true.
          SORT gt_overview[] BY id_controllo ASCENDING timestamp_run DESCENDING.
          DATA lv_tmp_present TYPE string.
          DATA lv_tmp_past TYPE string.
          DATA: BEGIN OF lt_overview OCCURS 0.
                  INCLUDE STRUCTURE ztb_qry_overview.
                DATA: END OF lt_overview.
          REFRESH lt_overview[].
          LOOP AT gt_overview INTO DATA(ls_overview_tmp).
            lv_tmp_present = ls_overview_tmp-id_controllo.
            IF lv_tmp_present <> lv_tmp_past.
              APPEND ls_overview_tmp TO lt_overview.
            ENDIF.
            lv_tmp_past = lv_tmp_present.
            CLEAR lv_tmp_present.
          ENDLOOP.
          REFRESH gt_overview[].
          APPEND LINES OF lt_overview TO gt_overview.
          REFRESH lt_overview[].

*End of Zaheed 23.12.2024 18:12:45
        ELSE.
          CLEAR gv_last_esec.
        ENDIF.

        LEAVE TO SCREEN 100.

      WHEN OTHERS.
    ENDCASE.

  ENDMODULE.
*&---------------------------------------------------------------------*
*& Form FIELDCAT_ESITI
*&---------------------------------------------------------------------*
*FORM fieldcat_esiti USING lo_alv TYPE REF TO CL_SALV_TABLE
*                          ls_anag TYPE ztb_qry_anag.
*
*  DATA long_text TYPE scrtext_l.
*
*  DATA(lo_column2) = lo_alv->get_columns( )->get_column( 'CAMPO01' ).
*    IF ls_anag-campo01 NE ''.
*     long_text = ls_anag-campo01.
*     lo_column2->set_long_text( long_text ).
**     lo_column2->set_medium_text( 'Calmonth' ).
**     lo_column2->set_short_text( 'Calmonth' ).
*    ELSE.
*     lo_column2->set_visible( value  = if_salv_c_bool_sap=>false ).
*    ENDIF.
*
*    CLEAR long_text.
*    lo_column2 = lo_alv->get_columns( )->get_column( 'CAMPO02' ).
*    IF ls_anag-campo02 NE ''.
*     long_text = ls_anag-campo02.
*     lo_column2->set_long_text( long_text ).
**     lo_column2->set_medium_text( 'Calmonth' ).
**     lo_column2->set_short_text( 'Calmonth' ).
*    ELSE.
*     lo_column2->set_visible( value  = if_salv_c_bool_sap=>false ).
*    ENDIF.
*
*    CLEAR long_text.
*    lo_column2 = lo_alv->get_columns( )->get_column( 'CAMPO03' ).
*    IF ls_anag-campo03 NE ''.
*     long_text = ls_anag-campo03.
*     lo_column2->set_long_text( long_text ).
**     lo_column2->set_medium_text( 'Calmonth' ).
**     lo_column2->set_short_text( 'Calmonth' ).
*    ELSE.
*     lo_column2->set_visible( value  = if_salv_c_bool_sap=>false ).
*    ENDIF.
*
*    CLEAR long_text.
*    lo_column2 = lo_alv->get_columns( )->get_column( 'CAMPO04' ).
*    IF ls_anag-campo04 NE ''.
*     long_text = ls_anag-campo04.
*     lo_column2->set_long_text( long_text ).
**     lo_column2->set_medium_text( 'Calmonth' ).
**     lo_column2->set_short_text( 'Calmonth' ).
*    ELSE.
*     lo_column2->set_visible( value  = if_salv_c_bool_sap=>false ).
*    ENDIF.
*
*    CLEAR long_text.
*    lo_column2 = lo_alv->get_columns( )->get_column( 'CAMPO05' ).
*    IF ls_anag-campo05 NE ''.
*     long_text = ls_anag-campo05.
*     lo_column2->set_long_text( long_text ).
**     lo_column2->set_medium_text( 'Calmonth' ).
**     lo_column2->set_short_text( 'Calmonth' ).
*    ELSE.
*     lo_column2->set_visible( value  = if_salv_c_bool_sap=>false ).
*    ENDIF.


*ENDFORM.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0200  INPUT
  MODULE user_command_0200 INPUT.
    CASE sy-ucomm.
      WHEN '&BACK'.
*    pulizia oggetti dynpro 200
        IF grid_200 IS BOUND.
          CALL METHOD grid_200->free.
        ENDIF.
        IF cc_200 IS BOUND.
          CALL METHOD cc_200->free.
        ENDIF.
        CLEAR: grid_200, cc_200.
        FREE: grid_200, cc_200.
        LEAVE TO SCREEN 0.
      WHEN '&EXIT'.
        LEAVE PROGRAM.
      WHEN OTHERS.
    ENDCASE.
  ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0300  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
  MODULE user_command_0300 INPUT.
    CASE sy-ucomm.
      WHEN '&BACK'.
*    pulizia oggetti dynpro 300
        IF grid_300 IS BOUND.
          CALL METHOD grid_300->free.
        ENDIF.
        IF cc_300 IS BOUND.
          CALL METHOD cc_300->free.
        ENDIF.
        CLEAR: grid_300, cc_300, gt_result, lt_sql_table, lv_offset, lv_length, lv_substring.
        FREE: grid_300, cc_300, lt_sql_table, lv_offset, lv_length, lv_substring.
        LEAVE TO SCREEN 0.
      WHEN '&EXIT'.
        LEAVE PROGRAM.
      WHEN OTHERS.
    ENDCASE.
  ENDMODULE.+