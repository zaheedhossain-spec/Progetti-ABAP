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
  ENDCASE.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Form FETCH_DATA
*&---------------------------------------------------------------------*
FORM fetch_data .

  SELECT
      task~zid_transazione,
      task~zlentity,
      task~zperiodo,
      task~zid_task,
      task~zstato_logico     AS task_stato_logico,
      task~loghandle,
      task~timstmp,
      step~zid_step,
      step~zjobname,
      step~zjobcount,
      step~zchain_logid,
      step~zdata,
      step~zora,
      step~zstato_tecnico    AS step_stato_tecnico,
      step~zstato_logico     AS step_stato_logico
    FROM zafc_task AS task
    INNER JOIN zafc_step AS step
      ON  step~zid_transazione = task~zid_transazione
      AND step~zlentity        = task~zlentity
      AND step~zid_task        = task~zid_task
    WHERE task~zid_transazione IN @so_trans
      AND task~zlentity        IN @so_bukrs
      AND task~zperiodo        IN @so_perio
      AND task~zid_task        IN @so_task
      AND ( @p_tstat IS INITIAL OR task~zstato_tecnico = @p_tstat )
      AND ( @p_lstat IS INITIAL OR task~zstato_logico  = @p_lstat )
    ORDER BY   task~zid_transazione, task~zlentity, task~zperiodo, task~zid_task, step~zid_step
    INTO TABLE @gt_data.

  PERFORM determine_icons.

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

*  SET HANDLER lcl_handler=>handle_on_f4 FOR c_alv1.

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

*  IF sy-subrc <> 0.
*    MESSAGE 'Errore nella generazione del field catalog' TYPE 'E'.
*  ENDIF.




  READ TABLE gt_fcat ASSIGNING FIELD-SYMBOL(<fs_fcat>)
    WITH KEY fieldname = 'TASK_STATO_LOGICO'.

  IF sy-subrc = 0.
    <fs_fcat>-f4availabl = abap_true.
    <fs_fcat>-ref_table  = 'ZAFC_TASK'.
    <fs_fcat>-ref_field  = 'ZSTATO_LOGICO'.
  ENDIF.

  READ TABLE gt_fcat ASSIGNING <fs_fcat>
    WITH KEY fieldname = 'STEP_STATO_TECNICO'.

  IF sy-subrc = 0.
    <fs_fcat>-f4availabl = abap_true.
    <fs_fcat>-ref_table  = 'ZAFC_STEP'.
    <fs_fcat>-ref_field  = 'ZSTATO_TECNICO'.
    <fs_fcat>-edit       = abap_true.
  ENDIF.

  READ TABLE gt_fcat ASSIGNING <fs_fcat>
    WITH KEY fieldname = 'STEP_STATO_LOGICO'.

  IF sy-subrc = 0.
    <fs_fcat>-f4availabl = abap_true.
    <fs_fcat>-ref_table  = 'ZAFC_STEP'.
    <fs_fcat>-ref_field  = 'ZSTATO_LOGICO'.
    <fs_fcat>-edit       = abap_true.
  ENDIF.

  READ TABLE gt_fcat ASSIGNING <fs_fcat>
    WITH KEY fieldname = 'ICON'.

  IF sy-subrc = 0.
    <fs_fcat>-coltext   = 'Icona stato tecnico step'.
    <fs_fcat>-seltext   = 'Icona stato tecnico step'.
    <fs_fcat>-icon      = abap_true.
  ENDIF.

  READ TABLE gt_fcat ASSIGNING <fs_fcat>
    WITH KEY fieldname = 'LOG'.

  IF sy-subrc = 0.
    <fs_fcat>-coltext   = 'Log'.
    <fs_fcat>-seltext   = 'Log'.
    <fs_fcat>-just = 'C'.
    <fs_fcat>-hotspot   = abap_true.
    <fs_fcat>-icon      = abap_true.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Descrizione:
*& Gestisce l'help F4 per il campo stato, leggendo i valori dal dominio
*& ZAFC_D_STATO_TEC ( che è lo stesso sia per stato logico sia tecnico
*& e permettendo la selezione tramite popup.
*&---------------------------------------------------------------------*
FORM f4_stat CHANGING var.
  DATA: lt_domvalues TYPE TABLE OF dd07v,
        lt_return    TYPE TABLE OF ddshretval.

  " Leggo dominio
  CALL FUNCTION 'DD_DOMVALUES_GET'
    EXPORTING
      domname   = 'ZAFC_D_STATO_TEC'
      text      = 'X'
      langu     = sy-langu
    TABLES
      dd07v_tab = lt_domvalues.

  " Mostro F4
  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield   = 'DOMVALUE_L'
      value_org  = 'S'
    TABLES
      value_tab  = lt_domvalues
      return_tab = lt_return.

  " Assegno valore scelto
  READ TABLE lt_return INTO DATA(ls_return) INDEX 1.
  IF sy-subrc = 0.
    var = ls_return-fieldval.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form DETERMINE_ICON
*&---------------------------------------------------------------------*
FORM determine_icon USING iv_index.

  CASE gt_data[ iv_index ]-step_stato_tecnico.

    WHEN 0. " NEW
      gt_data[ iv_index ]-icon = icon_light_out.

    WHEN 1. " Ready To Start  da capire
      gt_data[ iv_index ]-icon = icon_light_out.

    WHEN 2. " In progress  da capire
      gt_data[ iv_index ]-icon = icon_activity.

    WHEN 3. " Technical OK
      gt_data[ iv_index ]-icon = icon_green_light.

    WHEN 4. " Technical KO
      gt_data[ iv_index ]-icon = icon_red_light.

    WHEN 5. " Techinical on-Hold
      gt_data[ iv_index ]-icon = icon_yellow_light.

    WHEN OTHERS.
      CLEAR gt_data[ iv_index ]-icon.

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
    a~zid_step
    FROM zafc_log AS a
    INNER JOIN @gt_data AS b
    ON  a~zid_transazione = b~zid_transazione
    AND a~zid_task        = b~zid_task
    AND a~zid_step        = b~zid_step
    INTO TABLE @DATA(gt_log_keys).

  ENDIF.

  LOOP AT gt_data ASSIGNING FIELD-SYMBOL(<ls_data>).

    PERFORM determine_icon USING sy-tabix.

    READ TABLE gt_log_keys WITH KEY zid_transazione = <ls_data>-zid_transazione
                                    zid_task        = <ls_data>-zid_task
                                    zid_step        = <ls_data>-zid_step
                           TRANSPORTING NO FIELDS.

    IF sy-subrc = 0.
      <ls_data>-log = icon_list.
    ELSE.
      CLEAR <ls_data>-log.
    ENDIF.

  ENDLOOP.

ENDFORM.

FORM change_permission USING iv_index.

  "Mi serve la riga corrente originale, e i 3 nuovi valori cambiati
  READ TABLE gt_data INTO DATA(ls_data) INDEX iv_index.

ENDFORM.
