*&---------------------------------------------------------------------*
*& Include          ZAFC_DASHBOARD_FORM
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module STATUS_0100 OUTPUT
*&---------------------------------------------------------------------*
MODULE status_0100 OUTPUT.
  SET PF-STATUS 'ZALV'.
  SET TITLEBAR 'ZREPORT'.
ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
MODULE user_command_0100 INPUT.
  CASE sy-ucomm.
    WHEN '&F03' OR 'F03'.
      LEAVE TO SCREEN 0.
    WHEN '&F15' OR 'F15'.
      LEAVE TO SCREEN 0.
    WHEN '&F12' OR 'F12'.
      LEAVE PROGRAM.
  WHEN 'SHOW_JOBLOG'.
    c_alv1->set_visible( abap_false ).
    cl_gui_cfw=>flush( ).

    CALL FUNCTION 'BP_JOBLOG_SHOW'
    EXPORTING
      jobname  = gv_show_jobname
      jobcount = gv_show_jobcount
    EXCEPTIONS
      OTHERS   = 11.

    c_alv1->set_visible( abap_true ).
    cl_gui_cfw=>flush( ).
    CLEAR: gv_show_jobname, gv_show_jobcount.
  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Form FETCH_DATA
*&---------------------------------------------------------------------*
FORM fetch_data .
  DATA: lv_step_cnt(3),
        lt_data TYPE STANDARD TABLE OF ty_data.

  SELECT
      task~zid_transazione,
      task~zlentity,
      task~zperiodo,
      task~zid_task,
      task~zstato_logico     AS task_stato_logico,
      task~loghandle,
      task~timstmp,
      task~message,
      step~zid_step,
      step~zjobname,
      step~zjobcount,
      step~zchain_logid,
      step~zdata,
      step~zora,
      step~zdata_f,
      step~zora_f,
      step~zstato_tecnico    AS step_stato_tecnico,
      step~zstato_logico     AS step_stato_logico,
      cust~zid_system,
      cust~z_step_descr
    FROM zafc_task AS task
    INNER JOIN zafc_step AS step
      ON  step~zid_transazione = task~zid_transazione
      AND step~zlentity        = task~zlentity
      AND step~zid_task        = task~zid_task
    INNER JOIN zafc_step_cust AS cust
      ON  cust~zlentity        = step~zlentity
      AND cust~zid_step        = step~zid_step
      AND cust~zid_task        = step~zid_task
    WHERE task~zid_transazione IN @so_trans
      AND task~zlentity        IN @so_bukrs
      AND task~zperiodo        IN @so_perio
      AND task~zid_task        IN @so_task
      AND ( @p_lstat IS INITIAL OR task~zstato_logico  = @p_lstat )
      AND task~erdat         IN @so_erdat
    ORDER BY   task~zid_transazione
    INTO TABLE @gt_data.

  DATA(lt_task) = gt_data.
  SORT lt_task BY zid_transazione.
  DELETE ADJACENT DUPLICATES FROM lt_task COMPARING zid_transazione.

  LOOP AT lt_task INTO DATA(ls_task).
    DO.
      lv_step_cnt = CONV i( lv_step_cnt ) + 1.
      CONDENSE lv_step_cnt NO-GAPS.
      TRY.
          APPEND gt_data[ zid_transazione = ls_task-zid_transazione zid_step = |{ ls_task-zid_task }.{ lv_step_cnt }| ] TO lt_data.
        CATCH cx_root.
          EXIT.
      ENDTRY.
    ENDDO.
    lv_step_cnt = 0.
  ENDLOOP.

  gt_data = lt_data.

  PERFORM determine_icons.

  PERFORM determine_descriptions.

  gt_old[] = gt_data[].

ENDFORM.
*&---------------------------------------------------------------------*
*& Module ALV_0100 OUTPUT
*&---------------------------------------------------------------------*
MODULE alv_0100 OUTPUT.

  IF c_alv1 IS INITIAL.

    CLEAR gs_variant.
    gs_variant-report = sy-repid.

    IF p_vari IS NOT INITIAL.
      gs_variant-variant = p_vari.
    ENDIF.

    PERFORM create_alv.

    CALL METHOD c_alv1->set_table_for_first_display
      EXPORTING
        is_layout            = ty_lay1
        it_toolbar_excluding = gt_exclude
        is_variant           = gs_variant
        i_save               = 'A'
      CHANGING
        it_outtab            = gt_data
        it_fieldcatalog      = gt_fcat.

    c_alv1->register_delayed_event( i_event_id = cl_gui_alv_grid=>mc_evt_delayed_change_select ).

    c_alv1->register_edit_event(
     i_event_id = cl_gui_alv_grid=>mc_evt_modified ).

    c_alv1->register_edit_event(
      i_event_id = cl_gui_alv_grid=>mc_evt_enter ).

    CALL METHOD c_alv1->register_edit_event
      EXPORTING
        i_event_id = cl_gui_alv_grid=>mc_evt_modified.

  ELSE.

    CALL METHOD c_alv1->refresh_table_display
      EXPORTING
        is_stable = VALUE lvc_s_stbl( row = 'X' col = 'X' )
      EXCEPTIONS
        finished  = 1
        OTHERS    = 2.

  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Form CREATE_ALV
*&---------------------------------------------------------------------*
FORM create_alv .

  CREATE OBJECT go_docking
    EXPORTING
      repid                       = sy-repid
      dynnr                       = sy-dynnr
      ratio                       = '100'
    EXCEPTIONS
      cntl_error                  = 1
      cntl_system_error           = 2
      create_error                = 3
      lifetime_error              = 4
      lifetime_dynpro_dynpro_link = 5
      OTHERS                      = 6.

  IF sy-subrc <> 0.
  ENDIF.

  CREATE OBJECT c_alv1
    EXPORTING
      i_parent = go_docking.

*  CREATE OBJECT c_alv1
*    EXPORTING
*      i_parent = cl_gui_container=>screen0.

  DATA lt_f4 TYPE lvc_t_f4.


  lt_f4 = VALUE #(
    ( fieldname = 'STEP_STATO_TECNICO' register = abap_true )
    ( fieldname = 'STEP_STATO_LOGICO'  register = abap_true )
  ).

  c_alv1->register_f4_for_fields( lt_f4 ).

  PERFORM alv_1001_layout.

  PERFORM alv_1001_fieldcat.

  SET HANDLER lcl_handler=>handle_toolbar FOR c_alv1.

  SET HANDLER lcl_handler=>handle_user_command FOR c_alv1.

  SET HANDLER lcl_handler=>handle_hotspot_click FOR c_alv1.

  SET HANDLER lcl_handler=>handle_data_changed FOR c_alv1.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_1001_LAYOUT
*&---------------------------------------------------------------------*
FORM alv_1001_layout .
  DATA: lt_exclude TYPE STANDARD TABLE OF syucomm WITH EMPTY KEY,
        lv_excl    TYPE syucomm.

  lt_exclude = VALUE #(
    ( cl_gui_alv_grid=>mc_fc_subtot )    " Totali / Subtotali
    ( '&LOCAL&PASTE_NEW_ROW' )           " Incolla nuova riga
    ( '&CHECK' )                         " Controllo
    ( '&REFRESH' )                       " Refresh dati
    ( '&&SEP01' )                        " Separatore
    ( '&LOCAL&CUT' )                     " Taglia
    ( '&LOCAL&COPY' )                    " Copia
    ( '&LOCAL&PASTE' )                   " Incolla
    ( '&LOCAL&UNDO' )                    " Annulla
    ( '&&SEP02' )                        " Separatore
    ( '&LOCAL&APPEND' )                  " Aggiungi riga
    ( '&LOCAL&INSERT_ROW' )              " Inserisci riga
    ( '&LOCAL&DELETE_ROW' )              " Cancella riga
    ( '&LOCAL&COPY_ROW' )                " Duplica riga
    ( '&&SEP03' )                        " Separatore
    ( '&&SEP04' )                        " Separatore
    ( '&MB_SUM' )                        " Somma
    ( '&&SEP05' )                        " Separatore
    ( '&PRINT_BACK' )                    " Stampa
    ( '&GRAPH' )                         " Grafico
    ( '&INFO' )                          " Info
  ).

* ---------------------------------------------------------------"
* Aggiunge le esclusioni alla tabella globale gt_exclude
* ---------------------------------------------------------------"
  gt_exclude = lt_exclude.

* ---------------------------------------------------------------"
* Impostazioni layout per la griglia ALV
* ---------------------------------------------------------------"

  ty_lay1-zebra      = 'X'.              " Riga alternata (effetto zebra)
  ty_lay1-info_fname = 'COLOR_LINE'.     " Colore riga intera
  ty_lay1-col_opt = 'X'.
  ty_lay1-cwidth_opt = 'X'.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form ALV_1001_FIELDCAT
*&---------------------------------------------------------------------*
FORM alv_1001_fieldcat .

  CLEAR gt_fcat.

  CALL FUNCTION 'LVC_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name       = 'ZAFC_DASHBOARD'
    CHANGING
      ct_fieldcat            = gt_fcat
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  LOOP AT gt_fcat ASSIGNING FIELD-SYMBOL(<fs_fcat>).

    CASE <fs_fcat>-fieldname.

      WHEN 'STEP_STATO_TECNICO'.
        <fs_fcat>-f4availabl = abap_true.
        <fs_fcat>-ref_table  = 'ZAFC_STEP'.
        <fs_fcat>-ref_field  = 'ZSTATO_TECNICO'.
        <fs_fcat>-edit       = abap_true.

      WHEN 'STEP_STATO_LOGICO'.
        <fs_fcat>-f4availabl = abap_true.
        <fs_fcat>-ref_table  = 'ZAFC_STEP'.
        <fs_fcat>-ref_field  = 'ZSTATO_LOGICO'.
        <fs_fcat>-edit       = abap_true.

      WHEN 'ICON'.
        <fs_fcat>-coltext   = 'Icona stato step'.
        <fs_fcat>-seltext   = 'Icona stato step'.
        <fs_fcat>-icon      = abap_true.

      WHEN 'LOG'.
        <fs_fcat>-coltext   = 'Log'.
        <fs_fcat>-seltext   = 'Log'.
        <fs_fcat>-just = 'C'.
        <fs_fcat>-hotspot   = abap_true.
        <fs_fcat>-icon      = abap_true.

      WHEN 'LOGHANDLE'.
        <fs_fcat>-tech = 'X'.

      WHEN 'ITIMSTAMP'.
        <fs_fcat>-tech = 'X'.

      WHEN 'ZJOBCOUNT'.
        <fs_fcat>-hotspot = 'X'.

      WHEN OTHERS.
    ENDCASE.

  ENDLOOP.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form DETERMINE_ICON
*&---------------------------------------------------------------------*
FORM determine_icon USING uv_notnew CHANGING cs_data TYPE ty_data.

  CASE cs_data-step_stato_tecnico.

    WHEN zcl_afc_db=>cv_tec_new OR zcl_afc_db=>cv_tec_ready.
      IF uv_notnew IS INITIAL.
        cs_data-icon = icon_light_out.
      ELSE.
        cs_data-icon = icon_activity.
      ENDIF.
    WHEN zcl_afc_db=>cv_tec_ip.
      cs_data-icon = icon_activity.
    WHEN zcl_afc_db=>cv_tec_ok.
      CASE cs_data-step_stato_logico.
        WHEN zcl_afc_db=>cv_log_wip.
          cs_data-icon = icon_activity.
        WHEN zcl_afc_db=>cv_log_comp_wrg.
          cs_data-icon = icon_yellow_light.
        WHEN zcl_afc_db=>cv_log_completed.
          cs_data-icon = icon_green_light.
        WHEN zcl_afc_db=>cv_log_comp_err.
          cs_data-icon = icon_red_light.
        WHEN zcl_afc_db=>cv_log_onhold.
          cs_data-icon = icon_alert.
      ENDCASE.
    WHEN zcl_afc_db=>cv_tec_ko OR zcl_afc_db=>cv_tec_onhold.
      cs_data-icon = icon_alert.

  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form DETERMINE_ICONS
*&---------------------------------------------------------------------*
FORM determine_icons.

  IF gt_data IS NOT INITIAL.

    SELECT DISTINCT
    a~zid_transazione,
    a~zid_task,
    a~zid_step,
    a~zstato_tecnico
    FROM zafc_log AS a
    INNER JOIN @gt_data AS b
    ON  a~zid_transazione = b~zid_transazione
    AND a~zid_task        = b~zid_task
    AND a~zid_step        = b~zid_step
    INTO TABLE @DATA(lt_log_keys).

  ENDIF.

  LOOP AT gt_data ASSIGNING FIELD-SYMBOL(<ls_data>).

    READ TABLE lt_log_keys WITH KEY zid_transazione = <ls_data>-zid_transazione
                                    zid_task        = <ls_data>-zid_task
                                    zid_step        = <ls_data>-zid_step
                           TRANSPORTING NO FIELDS.

    IF sy-subrc = 0.
      <ls_data>-log = icon_list.
    ELSE.
      CLEAR <ls_data>-log.
    ENDIF.

    IF line_exists( lt_log_keys[ zid_transazione = <ls_data>-zid_transazione
                                    zid_task        = <ls_data>-zid_task
                                    zid_step        = <ls_data>-zid_step zstato_tecnico = zcl_afc_db=>cv_tec_ready ] ).
      DATA(lv_not_new) = abap_true.

    ENDIF.

    CASE <ls_data>-step_stato_tecnico.

      WHEN zcl_afc_db=>cv_tec_new OR zcl_afc_db=>cv_tec_ready.
        IF lv_not_new IS INITIAL.
          <ls_data>-icon = icon_light_out.
        ELSE.
          <ls_data>-icon = icon_activity.
        ENDIF.
      WHEN zcl_afc_db=>cv_tec_ip.
        <ls_data>-icon = icon_activity.
      WHEN zcl_afc_db=>cv_tec_ok.
        CASE <ls_data>-step_stato_logico.
          WHEN zcl_afc_db=>cv_log_wip.
            <ls_data>-icon = icon_activity.
          WHEN zcl_afc_db=>cv_log_comp_wrg.
            <ls_data>-icon = icon_yellow_light.
          WHEN zcl_afc_db=>cv_log_completed.
            <ls_data>-icon = icon_green_light.
          WHEN zcl_afc_db=>cv_log_comp_err.
            <ls_data>-icon = icon_red_light.
          WHEN zcl_afc_db=>cv_log_onhold.
            <ls_data>-icon = icon_alert.
        ENDCASE.
      WHEN zcl_afc_db=>cv_tec_ko OR zcl_afc_db=>cv_tec_onhold.
        <ls_data>-icon = icon_alert.

    ENDCASE.

    CLEAR lv_not_new.
  ENDLOOP.

ENDFORM.

FORM change_permission USING iv_index.

  READ TABLE gt_data INTO DATA(ls_data) INDEX iv_index.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form DETERMINE_DESCRIPTION
*&---------------------------------------------------------------------*
FORM determine_description USING iv_index.

  DATA:
    lt_values_stato_tecn TYPE TABLE OF dd07v,
    lt_values_stato_log  TYPE TABLE OF dd07v,
    ls_stato_tecn        LIKE LINE OF lt_values_stato_tecn,
    ls_stato_log         LIKE LINE OF lt_values_stato_log.

  CLEAR:
    lt_values_stato_tecn,
    lt_values_stato_log,
    ls_stato_tecn,
    ls_stato_log.

  CALL FUNCTION 'DD_DOMVALUES_GET'
    EXPORTING
      domname   = 'ZAFC_D_STATO_TEC'
      text      = 'X'
      langu     = sy-langu
    TABLES
      dd07v_tab = lt_values_stato_tecn.

  CALL FUNCTION 'DD_DOMVALUES_GET'
    EXPORTING
      domname   = 'ZAFC_D_STATO_LOG'
      text      = 'X'
      langu     = sy-langu
    TABLES
      dd07v_tab = lt_values_stato_log.

  READ TABLE lt_values_stato_tecn INTO ls_stato_tecn WITH KEY domvalue_l = gt_data[ iv_index ]-step_stato_tecnico.

  IF sy-subrc = 0.
    gt_data[ iv_index ]-descr_stat_tecn = ls_stato_tecn-ddtext.
  ENDIF.

  READ TABLE lt_values_stato_log INTO ls_stato_log WITH KEY domvalue_l = gt_data[ iv_index ]-step_stato_logico.

  IF sy-subrc = 0.
    gt_data[ iv_index ]-descr_stat_log = ls_stato_log-ddtext.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form DETERMINE_DESCRIPTIONS
*&---------------------------------------------------------------------*
FORM determine_descriptions.

  DATA lv_tabix TYPE sy-tabix.

  LOOP AT gt_data ASSIGNING FIELD-SYMBOL(<ls_data>).

    lv_tabix = sy-tabix.

    PERFORM determine_description USING lv_tabix.

  ENDLOOP.

ENDFORM.
