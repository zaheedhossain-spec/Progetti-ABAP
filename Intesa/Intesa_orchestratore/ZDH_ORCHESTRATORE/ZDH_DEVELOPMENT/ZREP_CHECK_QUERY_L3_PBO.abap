*----------------------------------------------------------------------*
***INCLUDE ZREP_CHECK_QUERY_L3_PBO.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Module STATUS_0100 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0100 OUTPUT.
  SET PF-STATUS 'Z_GUI_STATUS'.
* SET TITLEBAR 'xxx'.

*  DATA: ls_layout       TYPE lvc_s_layo,
*        lt_toolbar_excl TYPE ui_functions.

  IF gv_last_esec NE abap_true.
    btn_esec = 'Mostra solo ultima esecuzione'.
    PERFORM get_overview_data.
  ENDIF.

  IF cc_100 IS INITIAL.
    CREATE OBJECT cc_100
      EXPORTING
        container_name              = cont_for_dyn_100
        style                       = cl_gui_custom_container=>ws_maximizebox
      EXCEPTIONS
        cntl_error                  = 1
        cntl_system_error           = 2
        create_error                = 3
        lifetime_error              = 4
        lifetime_dynpro_dynpro_link = 5.
*      IF sy-subrc NE 0.
*  *     Add your handling, for example
*      ENDIF.

    CLEAR grid_100.
    CREATE OBJECT grid_100
      EXPORTING
        i_parent = cc_100.

    CLEAR: gs_layout.
    gs_layout-grid_title = 'Schermata di sintesi'.
    gs_layout-cwidth_opt = abap_true.


    IF gt_fieldcat_tab_1 IS INITIAL.
*      CLEAR gt_fieldcat_tab_1.
      PERFORM get_fieldcat_tab USING    'ZTB_QRY_OVERVIEW'
                               CHANGING gt_fieldcat_tab_1.
    ENDIF.

    IF gt_toolbar_excl IS INITIAL.
      PERFORM exclude_from_toolbar CHANGING gt_toolbar_excl.
    ENDIF.


    CLEAR gr_events_d100.
    CREATE OBJECT gr_events_d100.

    SET HANDLER gr_events_d100->on_double_click
                FOR grid_100.

    SET HANDLER gr_events_d100->handle_toolbar
                 FOR grid_100.

    SET HANDLER gr_events_d100->handle_user_command
                 FOR grid_100.

    CALL METHOD grid_100->set_table_for_first_display
      EXPORTING
*       i_buffer_active               =                         " Buffering Active
*       i_bypassing_buffer            =                         " Switch Off Buffer
*       i_consistency_check           =                         " Starting Consistency Check for Interface Error Recognition
*       i_structure_name              =                         " Internal Output Table Structure Name
*       is_variant                    =                         " Layout
*       i_save                        =                         " Save Layout
*       i_default                     = 'X'                     " Default Display Variant
        is_layout                     = gs_layout               " Layout
*       is_print                      =                         " Print Control
*       it_special_groups             =                         " Field Groups
        it_toolbar_excluding          = gt_toolbar_excl         " Excluded Toolbar Standard Functions
*       it_hyperlink                  =                         " Hyperlinks
*       it_alv_graphics               =                         " Table of Structure DTC_S_TC
*       it_except_qinfo               =                         " Table for Exception Tooltip
*       ir_salv_adapter               =                         " Interface ALV Adapter
      CHANGING
        it_outtab                     = gt_overview[]           " Output Table
        it_fieldcatalog               = gt_fieldcat_tab_1       " Field Catalog
*       it_sort                       =                        " Sort Criteria
*       it_filter                     =                        " Filter Criteria
      EXCEPTIONS
        invalid_parameter_combination = 1                       " Wrong Parameter
        program_error                 = 2                       " Program Errors
        too_many_lines                = 3                       " Too many Rows in Ready for Input Grid
        OTHERS                        = 4.
    IF sy-subrc <> 0.
    ENDIF.

  ELSE.
    gt_stable_h-row = 'X'.
    gt_stable_h-col = 'X'.
    CALL METHOD grid_100->refresh_table_display
      EXPORTING
        is_stable = gt_stable_h     " With Stable Rows/Columns
*       i_soft_refresh =                  " Without Sort, Filter, etc.
      EXCEPTIONS
        finished  = 1                " Display was Ended (by Export)
        OTHERS    = 2.
*      IF sy-subrc <> 0.
*  *     message id sy-msgid type sy-msgty number sy-msgno
*  *       with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
*      ENDIF.

  ENDIF.


ENDMODULE.
*&---------------------------------------------------------------------*
*& Form GET_FIELDCAT_TAB
*&---------------------------------------------------------------------*
FORM get_fieldcat_tab  USING    p_tabname   TYPE tabname
                       CHANGING pt_fcat_tab TYPE lvc_t_fcat.

  DATA ls_fieldcat_tab TYPE lvc_s_fcat.
*   DATA lv_colpos TYPE i.

  CALL FUNCTION 'LVC_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name = p_tabname
    CHANGING
      ct_fieldcat      = pt_fcat_tab.

  LOOP AT pt_fcat_tab ASSIGNING FIELD-SYMBOL(<fs_fieldcat>).
    CASE <fs_fieldcat>-fieldname.
      WHEN 'ID_RUN'.
        <fs_fieldcat>-no_out = abap_true.
      WHEN 'ID_CONTROLLO'.
        <fs_fieldcat>-col_pos = 1.
        <fs_fieldcat>-just   = 'C'.
      WHEN 'ENTITY'.
        <fs_fieldcat>-col_pos = 2.
        <fs_fieldcat>-just   = 'C'.
      WHEN 'CALMONTH'.
        <fs_fieldcat>-col_pos = 5.
        <fs_fieldcat>-reptext   = 'Periodo'.
        <fs_fieldcat>-just   = 'C'.
        <fs_fieldcat>-key = abap_false.
      WHEN 'QUERY'.
        <fs_fieldcat>-col_pos = 15.
        <fs_fieldcat>-scrtext_m = 'Query'.
        <fs_fieldcat>-icon = abap_true.
        <fs_fieldcat>-just = 'C'.
      WHEN 'TIMESTAMP'.
        <fs_fieldcat>-no_out = abap_true.
      WHEN 'ZINTERFACCIA'.
        <fs_fieldcat>-col_pos = 4.
        <fs_fieldcat>-just   = 'C'.
      WHEN 'ZPASSO'.
        <fs_fieldcat>-col_pos = 6.
        <fs_fieldcat>-edit_mask = '==ZPASS'.
        <fs_fieldcat>-key = abap_false.
      WHEN 'TIMESTAMP_RUN'.
*          <fs_fieldcat>-no_out = abap_true.
        <fs_fieldcat>-col_pos = 7.
        <fs_fieldcat>-reptext   = 'Data e Ora di Avvio'.
        <fs_fieldcat>-scrtext_l   = 'Data e Ora di Avvio'.
        <fs_fieldcat>-scrtext_m   = 'Data e Ora di Avvio'.
        <fs_fieldcat>-scrtext_s   = 'Data e Ora di Avvio'.
        <fs_fieldcat>-just   = 'C'.
        <fs_fieldcat>-edit_mask = '____/__/__ __:__:__'.
        <fs_fieldcat>-key = abap_false.
*          <fs_fieldcat>-outputlen   = 22.
      WHEN 'TIMESTAMP_RUN_FIN'.
*          <fs_fieldcat>-no_out = abap_true.
        <fs_fieldcat>-col_pos = 8.
        <fs_fieldcat>-reptext   = 'Data e Ora di Fine'.
        <fs_fieldcat>-scrtext_l   = 'Data e Ora di Fine'.
        <fs_fieldcat>-scrtext_m   = 'Data e Ora di Fine'.
        <fs_fieldcat>-scrtext_s   = 'Data e Ora di Fine'.
        <fs_fieldcat>-just   = 'C'.
        <fs_fieldcat>-edit_mask = '____/__/__ __:__:__'.
        <fs_fieldcat>-key = abap_false.
*        <fs_fieldcat>-outputlen   = 22.
      WHEN 'ZESECUZIONE'.
        <fs_fieldcat>-col_pos = 9.
        <fs_fieldcat>-reptext   = 'Numero Esecuzione'.
        <fs_fieldcat>-key = abap_false.
        <fs_fieldcat>-just   = 'C'.
      WHEN 'NOME_CONTROLLO'.
        <fs_fieldcat>-col_pos = 3.
        <fs_fieldcat>-key = abap_true.
        <fs_fieldcat>-reptext   = 'Nome Controllo'.
*          <fs_fieldcat>-just   = 'C'.
      WHEN 'ESITO'.
        <fs_fieldcat>-col_pos = 10.
        <fs_fieldcat>-reptext   = 'Esito'.
        <fs_fieldcat>-just   = 'C'.
*        WHEN 'ZCOUNT'.
*          <fs_fieldcat>-col_pos = 10.
*          <fs_fieldcat>-reptext   = 'Count'.
*          <fs_fieldcat>-just   = 'C'.
      WHEN 'ZSTATO'.
        <fs_fieldcat>-col_pos = 11.
        <fs_fieldcat>-reptext   = 'Stato'.
        <fs_fieldcat>-just   = 'C'.
*      WHEN 'ZESITI_OK'.
*        <fs_fieldcat>-col_pos = 11.
*        <fs_fieldcat>-reptext   = 'Esiti OK'.
*        <fs_fieldcat>-just   = 'C'.
      WHEN 'ZESITI_KO'.
        <fs_fieldcat>-col_pos = 12.
        <fs_fieldcat>-reptext   = 'Esiti KO'.
        <fs_fieldcat>-just   = 'C'.
      WHEN 'ZESITI_WARNING'.
        <fs_fieldcat>-col_pos = 13.
        <fs_fieldcat>-reptext   = 'Esiti WARNING'.
        <fs_fieldcat>-just   = 'C'.
      WHEN 'DESCRIZIONE_CONTROLLO'.
        <fs_fieldcat>-col_pos = 14.
        <fs_fieldcat>-scrtext_m = 'Info'.
        <fs_fieldcat>-icon = abap_true.
        <fs_fieldcat>-just = 'C'.
      WHEN 'Z_CLUSTER'.
        <fs_fieldcat>-no_out = abap_true.
      WHEN OTHERS.
        <fs_fieldcat>-just   = 'C'.
    ENDCASE.
  ENDLOOP.

* Get Index for Button Note
*  CLEAR ls_fieldcat_tab.
*  ls_fieldcat_tab-fieldname = 'DATAORA'.
*  ls_fieldcat_tab-scrtext_m = 'Data e Ora di Avvio'.
*  ls_fieldcat_tab-col_pos = 7.
*  ls_fieldcat_tab-just = 'C'.
*  APPEND ls_fieldcat_tab TO pt_fcat_tab.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form EXCLUDE_FROM_TOOLBAR
*&---------------------------------------------------------------------*
FORM exclude_from_toolbar CHANGING pt_excl_tab TYPE ui_functions.

  APPEND cl_gui_alv_grid=>mc_fc_loc_copy_row TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_insert_row TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_delete_row TO pt_excl_tab. "DEL ROW
  APPEND cl_gui_alv_grid=>mc_fc_loc_move_row TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_copy TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_cut TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_paste TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_paste_new_row TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_undo TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_check TO pt_excl_tab.
*  APPEND cl_gui_alv_grid=>mc_mb_filter TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_mb_subtot TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_mb_sum TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_mb_view TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_print_back TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_find TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_find_more	TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_graph	TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_info TO pt_excl_tab.
*  APPEND cl_gui_alv_grid=>mc_mb_export TO pt_excl_tab.
  APPEND cl_gui_alv_grid=>mc_fc_loc_append_row TO pt_excl_tab. "NEW ROW
ENDFORM.
*&---------------------------------------------------------------------*
*& Module STATUS_0200 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0200 OUTPUT.
* SET PF-STATUS 'xxxxxxxx'.
* SET TITLEBAR 'xxx'.

*  DATA: ls_layout_2       TYPE lvc_s_layo,
*        lt_toolbar_excl_2 TYPE ui_functions.

  SELECT SINGLE campo00, campo01, campo02, campo03, campo04, campo05, campo06, campo07, campo08, campo09, campo10, campo11, campo12,
                campo13, campo14, campo15, campo16, campo17, campo18, campo19, campo20, campo21, campo22, campo23, campo24,
                campo25, campo26, campo27, campo28, campo29, campo30, campo31, campo32, campo33, campo34, campo35
    FROM ztb_qry_anag
      WHERE query EQ @gs_overview_200-query
        AND entity EQ @p_entity
         INTO @DATA(ls_anag).

  SELECT DISTINCT id_record, campo00, campo01, campo02, campo03, campo04, campo05, campo06, campo07, campo08, campo09, campo10, campo11, campo12,
         campo13, campo14, campo15, campo16, campo17, campo18, campo19, campo20, campo21, campo22, campo23, campo24,
         campo25, campo26, campo27, campo28, campo29, campo30, campo31, campo32, campo33, campo34, campo35
    FROM ztb_qry_esiti
     WHERE query EQ @gs_overview_200-query
       AND entity EQ @p_entity
       AND calmonth EQ @p_calmon
       AND zesecuzione EQ @gs_overview_200-zesecuzione
       AND id_controllo EQ @gs_overview_200-id_controllo
        INTO TABLE @DATA(lt_esiti).
  IF sy-subrc EQ 0.

    LOOP AT lt_esiti ASSIGNING FIELD-SYMBOL(<fs_esiti>).
      IF <fs_esiti>-campo00 = '0'.
        <fs_esiti>-campo00 = 'OK'.
      ENDIF.
      IF <fs_esiti>-campo00 = '4'.
        <fs_esiti>-campo00 = 'WARNING'.
      ENDIF.
      IF <fs_esiti>-campo00 = '8'.
        <fs_esiti>-campo00 = 'KO'.
      ENDIF.
      IF <fs_esiti>-campo00 = ''.
        <fs_esiti>-campo00 = 'KO'.
      ENDIF.
    ENDLOOP.

*    IF cc_200 IS INITIAL.
    CREATE OBJECT cc_200
      EXPORTING
        container_name              = cont_for_dyn_200
        style                       = cl_gui_custom_container=>ws_maximizebox
      EXCEPTIONS
        cntl_error                  = 1
        cntl_system_error           = 2
        create_error                = 3
        lifetime_error              = 4
        lifetime_dynpro_dynpro_link = 5.
*      IF sy-subrc NE 0.
*  *     Add your handling, for example
*      ENDIF.

    CLEAR grid_200.
    CREATE OBJECT grid_200
      EXPORTING
        i_parent = cc_200.

    CLEAR: gs_layout.
    gs_layout-grid_title = 'Schermata di Dettaglio'.
    gs_layout-cwidth_opt = abap_true.

*      IF gt_fieldcat_tab_2 IS INITIAL.
    CLEAR gt_fieldcat_tab_2.
    PERFORM get_fieldcat_tab_2 CHANGING gt_fieldcat_tab_2.
*      ENDIF.

    IF gt_toolbar_excl IS INITIAL.
      PERFORM exclude_from_toolbar CHANGING gt_toolbar_excl.
    ENDIF.

    CALL METHOD grid_200->set_table_for_first_display
      EXPORTING
*       i_buffer_active               =                         " Buffering Active
*       i_bypassing_buffer            =                         " Switch Off Buffer
*       i_consistency_check           =                         " Starting Consistency Check for Interface Error Recognition
*       i_structure_name              =                         " Internal Output Table Structure Name
*       is_variant                    =                         " Layout
*       i_save                        =                         " Save Layout
*       i_default                     = 'X'                     " Default Display Variant
        is_layout                     = gs_layout               " Layout
*       is_print                      =                         " Print Control
*       it_special_groups             =                         " Field Groups
        it_toolbar_excluding          = gt_toolbar_excl         " Excluded Toolbar Standard Functions
*       it_hyperlink                  =                         " Hyperlinks
*       it_alv_graphics               =                         " Table of Structure DTC_S_TC
*       it_except_qinfo               =                         " Table for Exception Tooltip
*       ir_salv_adapter               =                         " Interface ALV Adapter
      CHANGING
        it_outtab                     = lt_esiti                " Output Table
        it_fieldcatalog               = gt_fieldcat_tab_2       " Field Catalog
*       it_sort                       =                        " Sort Criteria
*       it_filter                     =                        " Filter Criteria
      EXCEPTIONS
        invalid_parameter_combination = 1                       " Wrong Parameter
        program_error                 = 2                       " Program Errors
        too_many_lines                = 3                       " Too many Rows in Ready for Input Grid
        OTHERS                        = 4.
*      IF sy-subrc <> 0.
*      ENDIF.

*    ELSE.
*      gt_stable_h-row = 'X'.
*      gt_stable_h-col = 'X'.
*      CALL METHOD grid_200->refresh_table_display
*        EXPORTING
*          is_stable      =   gt_stable_h     " With Stable Rows/Columns
**          i_soft_refresh =                  " Without Sort, Filter, etc.
*        EXCEPTIONS
*          finished = 1                " Display was Ended (by Export)
*          OTHERS   = 2.
**      IF sy-subrc <> 0.
**  *     message id sy-msgid type sy-msgty number sy-msgno
**  *       with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
**      ENDIF.
*
*    ENDIF.

  ELSE.
    WRITE |Nessun Dettaglio trovato|.
  ENDIF.

ENDMODULE.
*&---------------------------------------------------------------------*
*& Form GET_FIELDCAT_TAB_2
*&---------------------------------------------------------------------*
FORM get_fieldcat_tab_2 CHANGING pt_fcat_tab TYPE lvc_t_fcat.

  DATA ls_fieldcat TYPE lvc_s_fcat.
  DATA fieldname TYPE lvc_fname.
  DATA indice TYPE c LENGTH 2.
  DATA campo(40).
  DATA lv_colpos TYPE i.
  FIELD-SYMBOLS <fs_dynamic> TYPE any.

*  id_record
  ADD 1 TO lv_colpos.
  ls_fieldcat-col_pos = lv_colpos.
  ls_fieldcat-fieldname = 'ID_RECORD'.
  ls_fieldcat-scrtext_m = 'ID_RECORD'.
  ls_fieldcat-just = 'C'.
  ls_fieldcat-key = abap_true.
  APPEND ls_fieldcat TO pt_fcat_tab.

  DO 36 TIMES.
*     ADD 1 TO lv_colpos.
*     ADD 1 TO indice.
    indice = |{ indice ALPHA = IN }|.
    fieldname = 'CAMPO' && indice.
    campo = 'ls_anag-' && fieldname.
    ASSIGN (campo) TO <fs_dynamic>.
    CLEAR ls_fieldcat.
    IF <fs_dynamic> IS ASSIGNED AND <fs_dynamic> NE ''.
      ls_fieldcat-col_pos = lv_colpos.
      ls_fieldcat-fieldname = ( fieldname ).
      ls_fieldcat-scrtext_m = <fs_dynamic>.
*       ls_fieldcat-outputlen = 5.
      ls_fieldcat-just = 'C'.
      APPEND ls_fieldcat TO pt_fcat_tab.
    ENDIF.
    ADD 1 TO lv_colpos.
    ADD 1 TO indice.
  ENDDO.

  ADD 1 TO lv_colpos.
  ls_fieldcat-col_pos = lv_colpos.
  ls_fieldcat-fieldname = 'CAMPO00'.
  ls_fieldcat-scrtext_m = 'ESITO'.
  ls_fieldcat-just = 'C'.
  ls_fieldcat-key = abap_false.
  APPEND ls_fieldcat TO pt_fcat_tab.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_OVERVIEW_DATA
*&---------------------------------------------------------------------*
FORM get_overview_data .

  CALL FUNCTION 'CONVERSION_EXIT_ZPASS_INPUT'
    EXPORTING
      input  = p_passo
    IMPORTING
      output = p_passo.

  LOOP AT so_clust.

    IF so_clust-low IS NOT INITIAL.

      CALL FUNCTION 'CONVERSION_EXIT_ZCLUSTER_INPUT'
        EXPORTING
          input  = so_clust-low
        IMPORTING
          output = so_clust-low.

      MODIFY so_clust.

    ENDIF.

    IF so_clust-high IS NOT INITIAL.

      CALL FUNCTION 'CONVERSION_EXIT_ZCLUSTER_INPUT'
        EXPORTING
          input  = so_clust-high
        IMPORTING
          output = so_clust-high.

      MODIFY so_clust.

    ENDIF.

  ENDLOOP.

  SELECT id_controllo, entity, query, calmonth, zinterfaccia, zpasso, timestamp_run, timestamp_run_fin, zesecuzione, nome_controllo, concat( concat( '@0S\Q', descrizione_controllo ), '@' ) AS descrizione_controllo,
         esito, zstato, zesiti_ko, zesiti_warning, z_cluster "zesiti_ok "zcount,
    FROM ztb_qry_overview
        WHERE entity EQ @p_entity
          AND calmonth EQ @p_calmon
          AND zpasso EQ @p_passo
          AND id_controllo IN @so_cntrl[]
          AND zinterfaccia IN @so_inter[]
          AND z_cluster IN @so_clust[]
*          AND query IN @so_query[]
    ORDER BY id_controllo, timestamp_run ASCENDING
          INTO CORRESPONDING FIELDS OF TABLE @gt_overview[].

  CALL FUNCTION 'CONVERSION_EXIT_ZPASS_OUTPUT'
    EXPORTING
      input  = p_passo
    IMPORTING
      output = p_passo.
*   IF sy-subrc EQ 0.
*
*     LOOP AT gt_overview[] ASSIGNING FIELD-SYMBOL(<lfs_overview>).
*       <lfs_overview>-dataora = <lfs_overview>-timestamp_run.
*     ENDLOOP.

*    SORT gt_overview[] BY dataora  DESCENDING.
  SORT gt_overview[] BY timestamp_run DESCENDING
                        zesecuzione  DESCENDING.


ENDFORM.
*&---------------------------------------------------------------------*
*& Module STATUS_0300 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_0300 OUTPUT.
  TYPES:

    BEGIN OF ty_query,
      query TYPE string,
    END OF ty_query.

  DATA: gt_result     TYPE TABLE OF ztb_qry_anag,
        lt_sql_table  TYPE TABLE OF ty_query,
*        lv_line       TYPE string,
        lv_offset     TYPE i VALUE 0,
        lv_length     TYPE i VALUE 70,
        lv_substring  TYPE string.
*        lt_temp_table TYPE TABLE OF string.

  SELECT *
    FROM ztb_qry_anag
    INTO CORRESPONDING FIELDS OF TABLE @gt_result
    WHERE query = @gs_overview_300-query.

  LOOP AT gt_result INTO DATA(gs_result).
    CLEAR: gv_subrc, gv_sql_string, gv_timestamp, gv_zesecuzione.
*    Estrazione dal file della query
    PERFORM read_text_file_query  USING gs_result
                                    p_calmon
                                    p_passo
                                    p_entity
                              CHANGING gv_subrc
                                       gv_sql_string.
  ENDLOOP.

  IF gv_sql_string IS NOT INITIAL.

*    SPLIT gv_sql_string AT cl_abap_char_utilities=>cr_lf INTO TABLE lt_temp_table.
*
*    LOOP AT lt_temp_table INTO lv_line.
*      APPEND VALUE #( query = lv_line ) TO lt_sql_table.
*    ENDLOOP.

    WHILE lv_offset < strlen( gv_sql_string ).
      IF lv_offset + lv_length > strlen( gv_sql_string ).
        lv_length = strlen( gv_sql_string ) - lv_offset.
      ENDIF.
      lv_substring = gv_sql_string+lv_offset(lv_length).
      APPEND VALUE #( query = lv_substring ) TO lt_sql_table.
      lv_offset = lv_offset + lv_length.
      lv_length = 70.
    ENDWHILE.

    CREATE OBJECT cc_300
      EXPORTING
        container_name              = cont_for_dyn_300
        style                       = cl_gui_custom_container=>ws_maximizebox
      EXCEPTIONS
        cntl_error                  = 1
        cntl_system_error           = 2
        create_error                = 3
        lifetime_error              = 4
        lifetime_dynpro_dynpro_link = 5.
*      IF sy-subrc NE 0.
*  *     Add your handling, for example
*      ENDIF.

    CLEAR grid_300.
    CREATE OBJECT grid_300
      EXPORTING
        i_parent = cc_300.

    CLEAR: gs_layout.
    gs_layout-grid_title = 'Schermata di query dettaglio'.
    gs_layout-cwidth_opt = abap_true.

    CLEAR gt_fieldcat_tab_3.
    PERFORM get_fieldcat_tab_3 CHANGING gt_fieldcat_tab_3.

    IF gt_toolbar_excl IS INITIAL.
      PERFORM exclude_from_toolbar CHANGING gt_toolbar_excl.
    ENDIF.

    CALL METHOD grid_300->set_table_for_first_display
      EXPORTING
*       i_buffer_active               =                         " Buffering Active
*       i_bypassing_buffer            =                         " Switch Off Buffer
*       i_consistency_check           =                         " Starting Consistency Check for Interface Error Recognition
*       i_structure_name              =                         " Internal Output Table Structure Name
*       is_variant                    =                         " Layout
*       i_save                        =                         " Save Layout
*       i_default                     = 'X'                     " Default Display Variant
        is_layout                     = gs_layout               " Layout
*       is_print                      =                         " Print Control
*       it_special_groups             =                         " Field Groups
        it_toolbar_excluding          = gt_toolbar_excl         " Excluded Toolbar Standard Functions
*       it_hyperlink                  =                         " Hyperlinks
*       it_alv_graphics               =                         " Table of Structure DTC_S_TC
*       it_except_qinfo               =                         " Table for Exception Tooltip
*       ir_salv_adapter               =                         " Interface ALV Adapter
      CHANGING
        it_outtab                     = lt_sql_table            " Output Table
        it_fieldcatalog               = gt_fieldcat_tab_3       " Field Catalog
*       it_sort                       =                        " Sort Criteria
*       it_filter                     =                        " Filter Criteria
      EXCEPTIONS
        invalid_parameter_combination = 1                       " Wrong Parameter
        program_error                 = 2                       " Program Errors
        too_many_lines                = 3                       " Too many Rows in Ready for Input Grid
        OTHERS                        = 4.
*      IF sy-subrc <> 0.
*      ENDIF.

  ELSE.
    WRITE |Nessun Dato trovato|.
  ENDIF.
ENDMODULE.
*&---------------------------------------------------------------------*
*& Form READ_TEXT_FILE_QUERY
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> GS_RESULT
*&      --> P_CALMON
*&      --> P_PASSO
*&      --> P_ENTITY
*&      <-- GV_SUBRC
*&      <-- GV_SQL_STRING
*&---------------------------------------------------------------------*
FORM read_text_file_query  USING ls_result TYPE ztb_qry_anag
                                 lv_calmonth
                                 lv_passo
                                 lv_entity
                          CHANGING p_subrc
                                 p_sql_string TYPE string.

  DATA: lv_file         TYPE string,
        lv_file_row     TYPE string,
        lt_file_content TYPE TABLE OF string,
        lv_sql_string   TYPE string,
        lv_replace_string TYPE string,
        lv_current_year  TYPE string.

  FIELD-SYMBOLS <hex_container> TYPE x.

  lv_file = ls_result-path && '/' && ls_result-nome_file.

  OPEN DATASET lv_file FOR INPUT IN TEXT MODE ENCODING DEFAULT WITH WINDOWS LINEFEED.

  IF sy-subrc NE 0.
    WRITE |Dataset: { lv_file } non esiste|.
    EXIT.
  ELSE.
    CLEAR p_sql_string.

    DO.
      READ DATASET lv_file INTO lv_file_row .
      IF sy-subrc EQ 0.
        APPEND lv_file_row TO lt_file_content.
        p_sql_string = p_sql_string && | | && lv_file_row.
      ELSE.
        EXIT.
      ENDIF.
      CLEAR lv_file_row.
    ENDDO.

    CLOSE DATASET lv_file.

    lv_current_year = lv_calmonth(4).

    IF p_sql_string CS '%%CALMONTH01%%'.
      CONCATENATE lv_current_year '01' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH01%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH02%%'.
      CONCATENATE lv_current_year '02' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH02%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH03%%'.
      CONCATENATE lv_current_year '03' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH03%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH04%%'.
      CONCATENATE lv_current_year '04' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH04%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH05%%'.
      CONCATENATE lv_current_year '05' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH05%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH06%%'.
      CONCATENATE lv_current_year '06' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH06%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH07%%'.
      CONCATENATE lv_current_year '07' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH07%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH08%%'.
      CONCATENATE lv_current_year '08' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH08%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH09%%'.
      CONCATENATE lv_current_year '09' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH09%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH10%%'.
      CONCATENATE lv_current_year '10' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH10%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH11%%'.
      CONCATENATE lv_current_year '11' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH11%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    IF p_sql_string CS '%%CALMONTH12%%'.
      CONCATENATE lv_current_year '12' INTO lv_replace_string.
      REPLACE ALL OCCURRENCES OF '%%CALMONTH12%%' IN p_sql_string WITH lv_replace_string.
    ENDIF.
    REPLACE ALL OCCURRENCES OF '%%CALMONTH%%' IN p_sql_string WITH lv_calmonth.
    REPLACE ALL OCCURRENCES OF '%%INTERFACE%%' IN p_sql_string WITH ls_result-zinterfaccia.
    REPLACE ALL OCCURRENCES OF '%%STEP%%' IN p_sql_string WITH lv_passo.
    REPLACE ALL OCCURRENCES OF '%%LEGAL_ENTITY%%' IN p_sql_string WITH lv_entity.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_FIELDCAT_TAB_3
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- GT_FIELDCAT_TAB_3
*&---------------------------------------------------------------------*
FORM get_fieldcat_tab_3 CHANGING pt_fcat_tab_3 TYPE lvc_t_fcat.

  DATA ls_fieldcat_tab_3 TYPE lvc_s_fcat.
  DATA fieldname TYPE lvc_fname.
  DATA indice TYPE c LENGTH 2.
  DATA campo(1).
  DATA lv_colpos TYPE i.
  FIELD-SYMBOLS <fs_dynamic> TYPE any.

  ADD 1 TO lv_colpos.
  ls_fieldcat_tab_3-col_pos = lv_colpos.
  ls_fieldcat_tab_3-fieldname = 'QUERY'.
  ls_fieldcat_tab_3-scrtext_m = 'QUERY'.
  ls_fieldcat_tab_3-just = 'C'.
  ls_fieldcat_tab_3-key = abap_false.
  APPEND ls_fieldcat_tab_3 TO pt_fcat_tab_3.

ENDFORM.