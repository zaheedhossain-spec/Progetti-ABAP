*&---------------------------------------------------------------------*
*& Report ZCO_PLNPRICE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zco_plnprice_opt.

INCLUDE zco_plnprice_opt_top.
*---------------------------------------------------------------------
* MAIN PARAMETER: execution mode
*---------------------------------------------------------------------
PARAMETERS: p_mode TYPE char1 AS LISTBOX VISIBLE LENGTH 30 OBLIGATORY
            USER-COMMAND uc DEFAULT 'K'.

SELECTION-SCREEN COMMENT /1(60) TEXT-blk MODIF ID sel.
SELECTION-SCREEN COMMENT /1(60) TEXT-blk MODIF ID sel.
*---------------------------------------------------------------------
* BLOCK 1: STANDARD SELECTION (main filters)
*---------------------------------------------------------------------
SELECTION-SCREEN BEGIN OF BLOCK bl1 WITH FRAME TITLE TEXT-s01.
  SELECT-OPTIONS:
    so_bukrs FOR  t001k-bukrs MODIF ID sel NO INTERVALS,
    so_werks FOR  t001w-werks MODIF ID sel NO INTERVALS,
    so_gjahr FOR  ztmd_cond_vend-fsh_season_year MODIF ID sel NO INTERVALS,
    so_seas  FOR  ztmd_cond_vend-fsh_season MODIF ID sel NO INTERVALS,
    so_matnr FOR  mara-matnr MODIF ID sel NO INTERVALS.
  PARAMETERS pa_svr TYPE rzllitab-applserver MATCHCODE OBJECT zsh_server_group MODIF ID sel.

SELECTION-SCREEN END OF BLOCK bl1.

*---------------------------------------------------------------------
* BLOCK 2: LOG SELECTION (date and status)
*---------------------------------------------------------------------
SELECTION-SCREEN BEGIN OF BLOCK bl2 WITH FRAME TITLE TEXT-s02.
  SELECT-OPTIONS:
     so_date FOR sy-datum MODIF ID log,
     so_buk FOR t001k-bukrs MODIF ID log,
     so_plnt FOR t001w-werks MODIF ID log.
  PARAMETERS:
    p_status TYPE ztco_plnpricelog-status MODIF ID log.
SELECTION-SCREEN END OF BLOCK bl2.

*---------------------------------------------------------------------
* BLOCK 2: std price null
*---------------------------------------------------------------------
SELECTION-SCREEN BEGIN OF BLOCK bl6 WITH FRAME TITLE TEXT-s05.
  SELECT-OPTIONS:
   so_soc FOR  t001k-bukrs MODIF ID lg2 NO INTERVALS,
   so_plant FOR  t001w-werks MODIF ID lg2 NO INTERVALS,
   so_mat FOR  mara-matnr MODIF ID lg2 NO INTERVALS,
   so_datum FOR  sy-datum MODIF ID lg2 NO INTERVALS.

SELECTION-SCREEN END OF BLOCK bl6.

*---------------------------------------------------------------------
* BLOCK 3: UPLOAD EXCEL
*---------------------------------------------------------------------
SELECTION-SCREEN BEGIN OF BLOCK bl3 WITH FRAME TITLE TEXT-s03.
  PARAMETERS: p_fileup TYPE rlgrap-filename MODIF ID up.
SELECTION-SCREEN END OF BLOCK bl3.

SELECTION-SCREEN SKIP.
PARAMETERS: pa_test AS CHECKBOX MODIF ID tst DEFAULT 'X'.
SELECTION-SCREEN SKIP.

SELECTION-SCREEN BEGIN OF BLOCK bl4 WITH FRAME TITLE TEXT-s04.
  PARAMETERS: rb_day   RADIOBUTTON GROUP grp1 DEFAULT 'X' MODIF ID mod,
              rb_month RADIOBUTTON GROUP grp1 MODIF ID mod,
              rb_all   RADIOBUTTON GROUP grp1 MODIF ID mod.
SELECTION-SCREEN END OF BLOCK bl4.
SELECTION-SCREEN COMMENT /1(60) TEXT-blk MODIF ID mod.

SELECTION-SCREEN BEGIN OF BLOCK bl5 WITH FRAME TITLE TEXT-s04.
  PARAMETERS: rb_upd RADIOBUTTON GROUP grp2 DEFAULT 'X' MODIF ID csv USER-COMMAND l,
              rb_exc RADIOBUTTON GROUP grp2 MODIF ID csv.
SELECTION-SCREEN END OF BLOCK bl5.

*---------------------------------------------------------------------
* BLOCK 6: LOG deletion (date and status)
*---------------------------------------------------------------------
SELECTION-SCREEN BEGIN OF BLOCK bl7 WITH FRAME TITLE TEXT-s02.
  SELECT-OPTIONS:
     so_dt FOR sy-datum MODIF ID del,
     so_tm FOR sy-timlo MODIF ID del,
     so_tmstp FOR ztfi_intrastat-timestamp MODIF ID del.
SELECTION-SCREEN END OF BLOCK bl7.

INITIALIZATION.

*---------------------------------------------------------------------
* DYNAMIC SCREEN CONTROL: hide/show blocks based on mode
*---------------------------------------------------------------------
AT SELECTION-SCREEN OUTPUT.

  " Define dropdown entries
  DATA: lt_values TYPE vrm_values,
        ls_value  TYPE vrm_value.

  CLEAR lt_values.

*  ls_value-key  = 'S'.
*  ls_value-text = 'Upload Planned Price IC List'.
*  APPEND ls_value TO lt_values.


  ls_value-key  = 'K'.
  ls_value-text = 'Upload Planned Price by Generic'.
  APPEND ls_value TO lt_values.

  ls_value-key  = 'P'.
  ls_value-text = 'Preview Planned Price (Sample)'.
  APPEND ls_value TO lt_values.

  ls_value-key  = 'T'.
  ls_value-text = 'Upload CSV'.
  APPEND ls_value TO lt_values.

  ls_value-key  = 'L'.
  ls_value-text = 'Log Display'.
  APPEND ls_value TO lt_values.

  ls_value-key  = 'E'.
  ls_value-text = 'Display std price null'.
  APPEND ls_value TO lt_values.

  ls_value-key  = 'D'.
  ls_value-text = 'Delete Log'.
  APPEND ls_value TO lt_values.

  CALL FUNCTION 'VRM_SET_VALUES'
    EXPORTING
      id     = 'P_MODE'
      values = lt_values.

  DATA lt_inactive TYPE STANDARD TABLE OF screen-group1.

*---------------------------------------------------------------------*
* Determine screen groups to deactivate depending on mode
*---------------------------------------------------------------------*
  CASE p_mode.

    WHEN 'S' OR 'K' OR 'P'. "Standard Execution
      lt_inactive = VALUE #( ( 'LOG' ) ( 'LG2' ) ( 'UP' ) ( 'CSV' ) ( 'DEL' ) ).

    WHEN 'T'. "Upload CSV
      lt_inactive = VALUE #( ( 'LOG' ) ( 'LG2' ) ( 'SEL' ) ( 'MOD' ) ( 'DEL' ) ).

      IF rb_exc = abap_true.
        APPEND 'UP' TO lt_inactive.
      ENDIF.

    WHEN 'L'. "Log Display
      lt_inactive = VALUE #( ( 'SEL' ) ( 'UP' ) ( 'TST' ) ( 'CSV' ) ( 'LG2' ) ( 'MOD' ) ( 'DEL' ) ).

    WHEN 'E'. "Display std price null
      lt_inactive = VALUE #( ( 'SEL' ) ( 'LOG' ) ( 'UP' ) ( 'TST' ) ( 'MOD' ) ( 'CSV' ) ( 'DEL' ) ).

    WHEN 'D'.
      lt_inactive = VALUE #( ( 'SEL' ) ( 'LG2' ) ( 'LOG' ) ( 'UP' ) ( 'TST' ) ( 'MOD' ) ( 'CSV' ) ).
    WHEN OTHERS.
      lt_inactive = VALUE #( ( 'LOG' ) ( 'LG2' ) ( 'UP' ) ( 'DEL' ) ).

  ENDCASE.

*---------------------------------------------------------------------*
* Update screen fields
*---------------------------------------------------------------------*
  LOOP AT SCREEN.

    IF line_exists( lt_inactive[ table_line = screen-group1 ] ).
      screen-active = 0.
    ENDIF.

    MODIFY SCREEN.

  ENDLOOP.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_fileup.
  CALL FUNCTION 'F4_FILENAME'
    EXPORTING
      field_name = 'p_fileup'
    IMPORTING
      file_name  = p_fileup.


*======================================================================*
* Event class declaration                                               *
*======================================================================*
CLASS lcl_handle_events DEFINITION.
  PUBLIC SECTION.
    METHODS:
      on_user_command FOR EVENT added_function OF cl_salv_events
        IMPORTING e_salv_function.
ENDCLASS.

CLASS lcl_handle_events IMPLEMENTATION.
  METHOD on_user_command.
    DATA: lo_selections TYPE REF TO cl_salv_selections,
          lt_sel_rows   TYPE tty_plnprice,
          lt_out_sku    TYPE tty_output,
          lt_log        TYPE tty_logtable.

    CASE e_salv_function.
      WHEN  '&MOD'.
        PERFORM get_sel USING go_print_alv
                        CHANGING lt_sel_rows.

        PERFORM exec_bapi_parallel_grp USING lt_sel_rows
                                             gt_sku
                                        CHANGING lt_log.
      WHEN '&SKU'.
        IF gt_sku IS NOT INITIAL.
          lt_out_sku = VALUE #( FOR ls_in IN gt_sku
                       ( CORRESPONDING #( ls_in ) )
                        ).
        ENDIF.


    ENDCASE.

  ENDMETHOD.
ENDCLASS.

*======================================================================*
* START OF SELECTION                                                   *
*======================================================================*
START-OF-SELECTION.

  DATA: lt_log TYPE tty_logtable,
        lv_msg TYPE string.

*---------------------------------------------------------------------*
* Authorization check for selected company codes (BUKRS)
*---------------------------------------------------------------------*
  SORT so_bukrs[] BY low.

  LOOP AT so_bukrs[] ASSIGNING FIELD-SYMBOL(<fs_bukrs>).

    DATA lv_bukrs TYPE bukrs.

    IF <fs_bukrs>-low NE lv_bukrs.

      lv_bukrs = <fs_bukrs>-low.

      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'ACTVT' FIELD '03'
        ID 'BUKRS' FIELD lv_bukrs.

      IF sy-subrc <> 0.
        MESSAGE 'Non sei autorizzato a visualizzare questo BUKRS'
        TYPE 'S' DISPLAY LIKE 'E'.
        LEAVE LIST-PROCESSING.
      ENDIF.

    ENDIF.

    CLEAR lv_bukrs.

  ENDLOOP.
*---------------------------------------------------------------------*
* Mandatory input checks
*---------------------------------------------------------------------*
  PERFORM mandatory.

*---------------------------------------------------------------------*
* Resolve SKU to generic material
*---------------------------------------------------------------------*
  IF so_matnr IS NOT INITIAL.
    PERFORM resolve_matnr_to_generic.
  ENDIF.

*---------------------------------------------------------------------*
* Execution flow depending on selected mode
*---------------------------------------------------------------------*
  CASE p_mode.
    WHEN 'S'.
*---------------------------------------------------------------------*
* S - Standard execution
*---------------------------------------------------------------------*
*      "Extract data
*      PERFORM data_extraction CHANGING gt_salv_tab.
*
*
*      "Check standard price if monthly mode not selected
*      IF rb_month IS INITIAL.
*        PERFORM check_null_prc CHANGING gt_salv_tab.
*      ENDIF.
*
*      IF gt_salv_tab IS NOT INITIAL.
*
*        "Remove duplicate materials
*        DELETE ADJACENT DUPLICATES FROM gt_salv_tab
*                        COMPARING matnr bwkey bukrs.
*
*        DELETE ADJACENT DUPLICATES FROM gt_sku
*                    COMPARING matnr bwkey bukrs.
*
*        "Prepare output structure
*        gt_out = VALUE #( FOR ls_in IN gt_salv_tab
*                       ( CORRESPONDING #( ls_in ) )
*                        ).
*        "Remove entries with zero planned price
*        IF rb_all = abap_false.
*          DELETE gt_out[] WHERE zplnprc = 0.
*        ENDIF.
*
*
*        "Background vs dialog execution
*        IF sy-batch IS NOT INITIAL.
*
*          PERFORM exec_bapi_parallel_grp USING gt_salv_tab
*                                               gt_sku
*                                         CHANGING lt_log.
*
*        ELSE.
*
*          PERFORM print_data USING gt_out
*                                   'ZSTATUS'.
*
*        ENDIF.
*      ENDIF.

    WHEN 'L'.
*---------------------------------------------------------------------*
* L - Log display
*---------------------------------------------------------------------*
      PERFORM log_extraction CHANGING lt_log.

      IF lt_log IS INITIAL.

        MESSAGE TEXT-e02 TYPE 'S' DISPLAY LIKE 'E'.
        EXIT.

      ELSE.

        PERFORM print_data USING lt_log
                                 'ZSTATUS_LOG'.

      ENDIF.

    WHEN 'T'.
*---------------------------------------------------------------------*
* T - CSV upload / execution
*---------------------------------------------------------------------*

      "Upload mode
      IF rb_upd = abap_true.

        "Upload not allowed in background
        IF sy-batch IS NOT INITIAL.
          MESSAGE TEXT-e03 TYPE 'E'.
        ENDIF.

        PERFORM excel_upload CHANGING gt_csv_tab.

        IF gt_csv_tab IS NOT INITIAL.
          PERFORM print_data USING gt_csv_tab
                                   ''.
        ENDIF.

      ELSE.

        "Execute CSV processing
        PERFORM csv_exec CHANGING gt_salv_tab.

        IF gt_salv_tab IS NOT INITIAL.
          IF sy-batch = abap_false AND lines( gt_salv_tab ) > cs_lim_foreground. "Limite record
            CLEAR lv_msg.
            lv_msg = TEXT-w03.
            DATA(lv_num) = CONV str( cs_lim_foreground ).
            CONDENSE lv_num.
            REPLACE ALL OCCURRENCES OF '&1' IN lv_msg WITH lv_num.
            MESSAGE lv_msg TYPE 'S' DISPLAY LIKE 'E'.
            LEAVE LIST-PROCESSING.
          ENDIF.
          PERFORM exec_bapi_parallel_grp USING gt_salv_tab
                                               gt_sku
                                          CHANGING lt_log.
          DELETE FROM ztco_csv_plnprc.
        ENDIF.
      ENDIF.

    WHEN 'E'.
*---------------------------------------------------------------------*
* E - Display materials with standard price = 0
*---------------------------------------------------------------------*
      PERFORM print_std_0 CHANGING gt_std_out.
    WHEN 'D'.
      PERFORM delete_log.
    WHEN 'K'.
      PERFORM get_generic CHANGING gt_generic.
      PERFORM exec_by_generic CHANGING gt_generic
                                       lt_log.
    WHEN 'P'.
*---------------------------------------------------------------------*
* P - Preview: sample display of planned price calculation
*---------------------------------------------------------------------*
      PERFORM get_generic CHANGING gt_generic.
      PERFORM preview_plnprice USING gt_generic
                               CHANGING gt_out.
      IF gt_out IS NOT INITIAL.
        PERFORM print_data USING gt_out
                                 ''.
      ELSE.
        MESSAGE TEXT-e02 TYPE 'S' DISPLAY LIKE 'E'.
      ENDIF.
  ENDCASE.

END-OF-SELECTION.


*&---------------------------------------------------------------------*
*& Form print_data
*&---------------------------------------------------------------------*
FORM print_data USING pt_tab TYPE STANDARD TABLE
                      pv_status.
  DATA: lr_events     TYPE REF TO cl_salv_events_table,
        go_events     TYPE REF TO lcl_handle_events,
        lo_columns    TYPE REF TO cl_salv_columns,
        lo_column     TYPE REF TO cl_salv_column_table,
        lo_selections TYPE REF TO cl_salv_selections,
        lo_functions  TYPE REF TO cl_salv_functions_list.

  IF pt_tab[] IS NOT INITIAL.

    " Creazione SALV
    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = go_print_alv
          CHANGING
            t_table      = pt_tab ).
      CATCH cx_salv_msg.                                "#EC NO_HANDLER
    ENDTRY.
    IF pv_status IS NOT INITIAL.
      go_print_alv->set_screen_status(
            pfstatus      =  pv_status
            report        =  sy-repid
            set_functions =  go_print_alv->c_functions_all ).
    ENDIF.


    lo_columns = go_print_alv->get_columns( ).
    lo_columns->set_optimize( abap_true ).
    PERFORM set_technical_columns USING lo_columns.
    lr_events = go_print_alv->get_event( ).

    CREATE OBJECT go_events.

    SET HANDLER go_events->on_user_command FOR lr_events.
    " Abilita la selezione multipla
    lo_selections = go_print_alv->get_selections( ).
    lo_selections->set_selection_mode( cl_salv_selections=>cell ).
    lo_functions = go_print_alv->get_functions( ).
    lo_functions->set_all( abap_true ).
    go_print_alv->display( ).

  ENDIF.
ENDFORM.


FORM set_technical_columns USING ir_columns TYPE REF TO cl_salv_columns.

  DATA lr_column TYPE REF TO cl_salv_column.
*
  TRY.
      lr_column = ir_columns->get_column( 'MANDT' ).
      lr_column->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.                            "#EC NO_HANDLER
  ENDTRY.

ENDFORM.

FORM data_extraction CHANGING gt_salv_tab TYPE tty_plnprice.

  DATA: lv_next_month TYPE sy-datum.
  DATA(lv_current_date) = sy-datum.
  lv_current_date+6(2) = '01'.
  CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
    EXPORTING
      date      = lv_current_date
      days      = '00'
      months    = '01'
      signum    = '+'
      years     = '00'
    IMPORTING
      calc_date = lv_next_month.

  IF rb_day IS NOT INITIAL.
    SELECT cds~*
      FROM zco_cds_plnd_mode AS cds
        WHERE bukrs  IN  @so_bukrs
          AND season IN @so_seas
          AND gjahr  IN @so_gjahr
          AND matnr  IN @so_matnr
          AND bwkey  IN @so_werks
          AND stprs  EQ 0
*          AND datab > cds~laepr
    INTO CORRESPONDING FIELDS OF TABLE @gt_salv_tab.
  ELSEIF rb_month IS NOT INITIAL.
    SELECT cds~*
      FROM zco_cds_plnd_mode AS cds
        WHERE bukrs  IN  @so_bukrs
          AND season IN @so_seas
          AND gjahr  IN @so_gjahr
          AND matnr  IN @so_matnr
          AND bwkey  IN @so_werks
          AND stprs  NE 0
          AND datab > cds~laepr
    INTO CORRESPONDING FIELDS OF TABLE @gt_salv_tab.
  ELSEIF rb_all IS NOT INITIAL.

  ENDIF.

  LOOP AT gt_salv_tab ASSIGNING FIELD-SYMBOL(<lfs_tab>).
    <lfs_tab>-zcurconv = COND #( WHEN <lfs_tab>-konwa = <lfs_tab>-zzcurcc THEN 1 ELSE <lfs_tab>-zcurconv ).

    IF <lfs_tab>-kpein <> 0.
      <lfs_tab>-zplnprc = ( <lfs_tab>-zlotccst / <lfs_tab>-kpein ) * <lfs_tab>-kbetr * <lfs_tab>-zcurconv.
      IF <lfs_tab>-zzcurcc = 'TWD'. "taiwan.
        <lfs_tab>-zplnprc *= 100.
      ENDIF.
    ENDIF.
    IF rb_day IS NOT INITIAL OR rb_all IS NOT INITIAL.
      <lfs_tab>-zpld1 = sy-datum.
    ELSEIF rb_month IS NOT INITIAL.
      <lfs_tab>-zpld1 = lv_next_month.
    ENDIF.

  ENDLOOP.

  IF sy-subrc <> 0 OR gt_salv_tab IS INITIAL.
    MESSAGE TEXT-e02 TYPE 'S' DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

ENDFORM.

*---------------------------------------------------------------------
* FORM: Mandatory field check based on mode
*---------------------------------------------------------------------
FORM mandatory.
  DATA: lv_field TYPE string,
        lv_msg   TYPE string.

  CASE p_mode.

    WHEN 'S'. " Standard mode
      IF so_bukrs[] IS INITIAL.
        lv_field = 'Company Code'. " field name to replace
        lv_msg   = TEXT-e01.
        REPLACE ALL OCCURRENCES OF '&' IN lv_msg WITH lv_field.
        MESSAGE lv_msg TYPE 'S' DISPLAY LIKE 'E'.
        LEAVE LIST-PROCESSING.
      ENDIF.
*      IF so_werks[] IS INITIAL.
*        lv_field = 'Plant'. " field name to replace
*        lv_msg   = TEXT-e01.
*        REPLACE ALL OCCURRENCES OF '&' IN lv_msg WITH lv_field.
*        MESSAGE lv_msg TYPE 'S' DISPLAY LIKE 'E'.
*        LEAVE LIST-PROCESSING.
*      ENDIF.

*      IF so_seas[] IS INITIAL.
*        lv_field = 'Season'. " field name to replace
*        lv_msg   = TEXT-e01.
*        REPLACE ALL OCCURRENCES OF '&' IN lv_msg WITH lv_field.
*        MESSAGE lv_msg TYPE 'S' DISPLAY LIKE 'E'.
*        LEAVE LIST-PROCESSING.
*      ENDIF.
*
*      IF so_gjahr[] IS INITIAL.
*        lv_field = 'Season Year'. " field name to replace
*        lv_msg   = TEXT-e01.
*        REPLACE ALL OCCURRENCES OF '&' IN lv_msg WITH lv_field.
*        MESSAGE lv_msg TYPE 'S' DISPLAY LIKE 'E'.
*        LEAVE LIST-PROCESSING.
*      ENDIF.

    WHEN 'L'. " Log mode
*      IF p_date_from IS INITIAL.
*        lv_msg = 'Start Date'.
*        MESSAGE text-e01 WITH lv_msg TYPE 'E'.
*      ENDIF.
*      IF p_date_to IS INITIAL.
*        lv_msg = 'End Date'.
*        MESSAGE text-e01 WITH lv_msg TYPE 'E'.
*      ENDIF.
*      IF p_status IS INITIAL.
*        lv_msg = 'Status (p_status)'.
*        MESSAGE text-e01 WITH lv_msg TYPE 'E'.
*      ENDIF.

    WHEN 'T'.
    WHEN 'E'.
    WHEN 'D'.
    WHEN 'K'.
    WHEN 'P'.
    WHEN OTHERS.
      MESSAGE 'Invalid mode.' TYPE 'E'.

  ENDCASE.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form log_extraction
*&      <-- LT_LOG
*&---------------------------------------------------------------------*
FORM log_extraction  CHANGING pt_log TYPE tty_logtable.
  SELECT *
    FROM ztco_plnpricelog
      WHERE zpld1 IN @so_date
        AND bukrs IN @so_buk
        AND werks IN @so_plnt
        AND ( status = @p_status OR @p_status IS INITIAL )
  INTO TABLE @pt_log.

ENDFORM.


*---------------------------------------------------------------------*
*      FORM  update_planned_price_with_return
*---------------------------------------------------------------------*
*  Update Planned Price and Planned Price Date via
*  BAPI_MATERIAL_MAINTAINDATA_RT
*---------------------------------------------------------------------*
*  USING:
*    p_bwkey       - Valuation area (plant)
*    p_matnr       - Material number
*    p_plndprice1  - Planned price
*    p_plndprdate1 - Planned price date
*---------------------------------------------------------------------*
*  CHANGING:
*    cs_return - structure with update results
*---------------------------------------------------------------------*
FORM update_plnprice
  USING    p_bwkey       TYPE bwkey
           p_matnr       TYPE matnr
           p_plndprice1  TYPE dzplp1
           p_plndprdate1 TYPE sy-datum
  CHANGING cs_return TYPE ztco_plnpricelog. "your structure type

  DATA: ls_headdata       TYPE bapie1mathead,
        li_valuationdata  TYPE STANDARD TABLE OF bapie1mbewrt,
        li_valuationdatax TYPE STANDARD TABLE OF bapie1mbewrtx,
        ls_plantdata      TYPE bapie1marcrt,
        lt_plantdata      TYPE TABLE OF bapie1marcrt,
        ls_plantdatax     TYPE bapie1marcrtx,
        lt_plantdatax     TYPE TABLE OF bapie1marcrtx,
        ls_bapi_return    TYPE bapireturn1.

  CLEAR: ls_headdata, ls_bapi_return.
  REFRESH: li_valuationdata, li_valuationdatax.


  " Fill valuation data
  APPEND VALUE #( function      = '004'
                  val_area      = p_bwkey
                  val_type      = ''
                  material_long = p_matnr
                  plndprice1    = p_plndprice1
                  plndprdate1   = p_plndprdate1 ) TO li_valuationdata.

  " Fill valuation data X (fields to update)
  APPEND VALUE #( function      = '004'
                  val_area      = p_bwkey
                  val_type      = ''
                  material_long = p_matnr
                  plndprice1    = abap_true
                  plndprdate1   = abap_true ) TO li_valuationdatax.

  " Fill header data
  ls_headdata-function      = '004'.
  ls_headdata-material_long = p_matnr.
  ls_headdata-logst_view    = abap_true.
  ls_headdata-no_change_doc = abap_true.
  ls_headdata-no_appl_log   = abap_true.



  ls_plantdata-plant = p_bwkey.
  ls_plantdata-material_long = p_matnr.
  ls_plantdata-pur_status = COND #( WHEN rb_day = abap_true THEN 'Z1' ELSE 'Z2' ). "Z01 DAILY Z02 MONTHLY
  ls_plantdatax-plant = p_bwkey.
  ls_plantdatax-material_long = p_matnr.
  ls_plantdatax-pur_status = 'X'.
  APPEND ls_plantdata TO lt_plantdata.
  APPEND ls_plantdatax TO lt_plantdatax.



  " Call BAPI
  CALL FUNCTION 'BAPI_MATERIAL_MAINTAINDATA_RT'
    EXPORTING
      headdata       = ls_headdata
    IMPORTING
      return         = ls_bapi_return
    TABLES
      plantdata      = lt_plantdata
      plantdatax     = lt_plantdatax
      valuationdata  = li_valuationdata
      valuationdatax = li_valuationdatax.

  " Fill custom return structure
  cs_return-werks   = p_bwkey.       " plant same as valuation area
  cs_return-matnr   = p_matnr.
  cs_return-zpld1   = p_plndprdate1.
  cs_return-timemod = sy-uzeit.
  cs_return-plp1    = p_plndprice1.
  cs_return-status  = ls_bapi_return-type.
  cs_return-message = ls_bapi_return-message.

  " If error, rollback
  IF ls_bapi_return-type CA 'AEX'.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    MESSAGE |Error updating planned price for material { p_matnr }: { ls_bapi_return-message }| TYPE 'E'.
  ELSE.
    " Commit if no error
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
      EXPORTING
        wait = abap_true.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form get_sel
*&---------------------------------------------------------------------*
FORM get_sel  USING    go_print_alv TYPE REF TO cl_salv_table
              CHANGING pt_sel_rows TYPE tty_plnprice.

  DATA: lo_selections TYPE REF TO cl_salv_selections,
        lt_index      TYPE salv_t_row.

  DATA: ls_sel_rows TYPE ty_plnprice.

*   Recupero indice record selezionati in alv
  lo_selections = go_print_alv->get_selections( ).
  lt_index      = lo_selections->get_selected_rows( ).

  REFRESH: pt_sel_rows.
  LOOP AT lt_index INTO DATA(ls_ind).
    READ TABLE gt_salv_tab[] INDEX ls_ind INTO DATA(ls_data).
*    READ TABLE gt_out[] INDEX ls_ind INTO DATA(ls_data).
    IF sy-subrc = 0.
      MOVE-CORRESPONDING ls_data TO ls_sel_rows.
      APPEND ls_data TO pt_sel_rows[].
*      APPEND ls_sel_rows TO pt_sel_rows[].
    ENDIF.
  ENDLOOP.
  IF pt_sel_rows[] IS INITIAL.
    MESSAGE TEXT-e02 TYPE 'S' DISPLAY LIKE 'E'.
    EXIT.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form exec_bapi
*&---------------------------------------------------------------------*
FORM exec_bapi  USING    pt_sel_rows TYPE tty_plnprice
                CHANGING pt_log TYPE tty_logtable.

  DATA: lv_zpld1 TYPE dats.



  LOOP AT pt_sel_rows INTO DATA(ls_rows).
    APPEND INITIAL LINE TO pt_log ASSIGNING FIELD-SYMBOL(<lfs_log>).

    IF ls_rows-zpld1 IS NOT INITIAL.
      lv_zpld1 = ls_rows-zpld1.
    ELSE.
      lv_zpld1 = sy-datum.
    ENDIF.

    PERFORM update_plnprice USING ls_rows-bwkey
                                  ls_rows-matnr
                                  ls_rows-zplnprc
                                  sy-datum
                             CHANGING <lfs_log>.
    " Fill custom return structure
    <lfs_log>-mandt   = sy-mandt.
    <lfs_log>-bukrs   = ls_rows-bukrs.
    IF pa_test IS NOT INITIAL.
      <lfs_log>-test    = abap_true.
    ENDIF.
  ENDLOOP.

  MODIFY ztco_plnpricelog FROM TABLE pt_log.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form excel_upload
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- GT_SALV_TAB
*&---------------------------------------------------------------------*
FORM csv_exec  CHANGING gt_salv_tab.

  DATA: lt_file   TYPE TABLE OF string,
        lv_file   TYPE string,
        lv_line   TYPE string,
        lt_fields TYPE STANDARD TABLE OF string,
        lt_upload TYPE tty_plnprice,
        ls_upload TYPE ty_plnprice.

  MOVE p_fileup TO lv_file.
  SELECT *
    FROM ztco_csv_plnprc
  INTO CORRESPONDING FIELDS OF TABLE lt_upload.

  LOOP AT lt_upload ASSIGNING FIELD-SYMBOL(<fs_row>).
    SPLIT <fs_row>-matnr AT '_' INTO TABLE DATA(lt_parts).
    <fs_row>-zzmodel    = VALUE #( lt_parts[ 1 ] OPTIONAL ).
    <fs_row>-zzparte    = VALUE #( lt_parts[ 2 ] OPTIONAL ).
    <fs_row>-zzcodcolor = VALUE #( lt_parts[ 3 ] OPTIONAL ).
  ENDLOOP.
  gt_salv_tab = lt_upload.
ENDFORM.

FORM excel_upload  CHANGING gt_salv_tab.

  DATA: lt_file   TYPE TABLE OF string,
        lv_file   TYPE string,
        lv_line   TYPE string,
        lt_fields TYPE STANDARD TABLE OF string,
        lt_upload TYPE TABLE OF  ztco_csv_plnprc,
        ls_upload TYPE ztco_csv_plnprc.

  MOVE p_fileup TO lv_file.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename = lv_file
      filetype = 'ASC'
    TABLES
      data_tab = lt_file
    EXCEPTIONS
      OTHERS   = 1.

  DELETE lt_file INDEX 1.

  CLEAR: lt_upload.

  LOOP AT lt_file INTO lv_line.
    SPLIT lv_line AT ';' INTO TABLE lt_fields.

    DATA(lv_index) = 1.
    LOOP AT lt_fields INTO DATA(lv_value).
      CASE lv_index.
        WHEN 1.
          ls_upload-matnr = lv_value.
        WHEN 2.
          ls_upload-bwkey = lv_value.
        WHEN 3.
          REPLACE ALL OCCURRENCES OF ',' IN lv_value WITH '.'.

          TRY.
              ls_upload-zplnprc = CONV #( lv_value ).
            CATCH cx_sy_conversion_no_number
                  cx_sy_conversion_overflow
                  cx_sy_move_cast_error INTO DATA(lx_conv).

              " Mostra il valore che ha causato l'errore e il testo dell'eccezione
              DATA(lv_err) = lx_conv->get_text( ).
              MESSAGE |Invalid numeric value '{ lv_value }' during conversion: { lv_err }| TYPE 'E'.
          ENDTRY.
        WHEN 4.
          CONCATENATE lv_value+6(4) lv_value+3(2) lv_value(2) INTO ls_upload-zpld1.
        WHEN OTHERS.
      ENDCASE.

      lv_index = lv_index + 1.
    ENDLOOP.
    APPEND ls_upload TO lt_upload[].
    CLEAR ls_upload.
  ENDLOOP.
  gt_csv_tab = lt_upload.
  MODIFY ztco_csv_plnprc FROM TABLE lt_upload.
  IF sy-subrc <> 0.
    "aggiungere errore
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form check_null_prc
FORM check_null_prc  CHANGING gt_salv_tab TYPE tty_plnprice.
  DATA: lt_null_prc    TYPE tty_null,
        lt_std_price_0 TYPE TABLE OF ztco_std_price_0.

  lt_null_prc = VALUE #( FOR ls_val IN gt_salv_tab WHERE ( zplnprc = 0 )   ( CORRESPONDING #( ls_val ) )  ).
  IF lt_null_prc IS NOT INITIAL.

    DELETE FROM ztco_std_price_0 WHERE ryear <> sy-datum(4) AND poper <> sy-datum+4(2).

    lt_std_price_0 = VALUE #( FOR ls_null IN lt_null_prc ( ryear       = ls_null-zpld1(4)
                                                           poper       = ls_null-zpld1+4(2)
                                                           bukrs       = ls_null-bukrs
                                                           werks       = ls_null-bwkey
                                                           matnr       = ls_null-matnr
                                                           season      = ls_null-season
                                                           season_year = ls_null-gjahr
                                                           zpld1       = ls_null-zpld1
                                                           timemod     = sy-timlo
                                                          )
                            ).
    MODIFY ztco_std_price_0 FROM TABLE lt_std_price_0.
    IF sy-subrc EQ 0.
      COMMIT WORK.
    ENDIF.
    DATA: lv_answer TYPE c,
          ic_1      TYPE iconname,
          ic_2      TYPE iconname.
    ic_1 = icon_display.
    ic_2 = icon_okay.

    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        titlebar              = TEXT-wrn
        text_question         = TEXT-w01
        text_button_1         = TEXT-shw
        icon_button_1         = ic_1
        text_button_2         = TEXT-cnt
        icon_button_2         = ic_2
        default_button        = '1'
        display_cancel_button = 'X'
        popup_type            = 'ICON_MESSAGE_WARNING'
      IMPORTING
        answer                = lv_answer
      EXCEPTIONS
        text_not_found        = 1
        OTHERS                = 2.

    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CASE lv_answer.
      WHEN '1'.
        " Visualizza
        PERFORM popup_salv USING     TEXT-w01
                                     lt_null_prc.
      WHEN '2'.
        EXIT.
      WHEN 'A'.
        " Annulla
        LEAVE LIST-PROCESSING.
      WHEN OTHERS.
        " Annulla
        LEAVE LIST-PROCESSING.
    ENDCASE.
  ENDIF.
ENDFORM.

FORM popup_salv USING pv_title
                      pt_table TYPE ANY TABLE.

  DATA: lo_salv TYPE REF TO cl_salv_table,
        ls_key  TYPE        salv_s_layout_key.

  ls_key-report = sy-repid.
  TRY.

      " Crea un'istanza di ALV per visualizzare i dati
      cl_salv_table=>factory( IMPORTING r_salv_table = lo_salv
                              CHANGING  t_table      = pt_table[] ).

      lo_salv->set_screen_popup(
        start_column = 5
        end_column   = 160
        start_line   = 3
        end_line     = 35
      ).
      " Modifica/ visualizzazione layout salv
      lo_salv->get_display_settings( )->set_list_header( pv_title ).
      lo_salv->get_layout( )->set_save_restriction( if_salv_c_layout=>restrict_none ).
      lo_salv->get_layout( )->set_key( ls_key ).
      "Ottimizzazione spazio colonne
      lo_salv->get_columns( )->set_optimize( abap_true ).

    CATCH cx_salv_msg INTO DATA(lo_error).

      MESSAGE lo_error->get_text( ) TYPE 'E'.

  ENDTRY.
  " Visualizza la tabella
  lo_salv->display( ).

ENDFORM.

*&---------------------------------------------------------------------*
*& Form exec_bapi_parallel_grp
*&---------------------------------------------------------------------*
FORM exec_bapi_parallel_grp
  USING    pt_sel_rows TYPE tty_plnprice
           pt_sku      TYPE tty_plnprice
  CHANGING pt_log      TYPE tty_logtable.

  DATA lv_dest_server TYPE rzllitab-applserver.
  "==============================
  " Parametri
  "==============================
  SELECT *
    FROM ztco_param_proc
    WHERE sysid = @sy-sysid
    INTO TABLE @DATA(lt_param).

  DATA(lv_group_name) = VALUE rzlli_apcl( lt_param[ parametro = 'GROUP_NAME' ]-valore OPTIONAL ).
  DATA(lv_lowerbound) = VALUE int4( lt_param[ parametro = 'LOWERBOUND' ]-valore OPTIONAL ).
  DATA(lv_upperbound) = VALUE int4( lt_param[ parametro = 'UPPERBOUND' ]-valore OPTIONAL ).
  DATA(lv_tolerance)  = VALUE decfloat16( lt_param[ parametro = 'TOLERANCE' ]-valore OPTIONAL ).
  DATA(lv_chunk_size) = VALUE i( lt_param[ parametro = 'ARTICOLI_PROCESSO' ]-valore OPTIONAL ).

  IF lv_group_name IS INITIAL OR
     lv_lowerbound IS INITIAL OR
     lv_upperbound IS INITIAL OR
     lv_tolerance  IS INITIAL.

    MESSAGE TEXT-e03 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.


  PERFORM get_app_server USING pa_svr
                               lv_group_name
                         CHANGING lv_dest_server.
  "==============================
  " Parallel config
  "==============================
  zcl_md_utilities=>get_parallel_conf(
    EXPORTING
      iv_group_name = lv_group_name
      iv_lowerbound = lv_lowerbound
      iv_upperbound = lv_upperbound
      iv_tolerance  = lv_tolerance
    IMPORTING
      es_return     = DATA(ls_return)
      ev_parallel   = DATA(lv_parallel)
  ).

  IF ls_return-type = 'E'.
    MESSAGE ls_return-message TYPE 'E'.
  ENDIF.

  gv_free_tasks = lv_parallel.
  DATA(lv_total_tasks) = lv_parallel.

  "==============================
  " Pre-processing
  "==============================

  DELETE pt_sel_rows WHERE zplnprc = 0.
  SORT pt_sel_rows BY zzmodel zzparte zzcodcolor.

  DATA(lv_lines) = lines( pt_sel_rows ).
  WRITE: / |Numero righe: { lv_lines }|.

  "==============================
  " Variabili
  "==============================
  DATA: lt_chunk       TYPE ztco_plnprice,
        lv_batch_nr    TYPE i,
        lv_chunk_count TYPE i,
        lv_group_count TYPE i,
        lv_mat_count   TYPE i,
        lv_timestamp   TYPE timestamp,
        ls_chunk       TYPE zsco_plnprice.

  GET TIME STAMP FIELD lv_timestamp.

  "==============================
  " LOOP principale
  "==============================
  LOOP AT pt_sel_rows INTO DATA(ls_row)
    GROUP BY ( zzmodel    = ls_row-zzmodel
               zzparte    = ls_row-zzparte
               zzcodcolor = ls_row-zzcodcolor ) INTO DATA(ls_group).
    lv_group_count += 1.
    LOOP AT GROUP ls_group INTO DATA(ls_item).

      CLEAR ls_chunk.
      MOVE-CORRESPONDING ls_item TO ls_chunk.
      ls_chunk-idrun = lv_timestamp.
      APPEND ls_chunk TO lt_chunk.


      lv_mat_count += 1.
      lv_chunk_count += 1.
    ENDLOOP.

    IF lv_chunk_count >= lv_chunk_size.
      PERFORM start_task USING lt_chunk
                               lv_timestamp
                               lv_dest_server
                         CHANGING pt_log
                                  lv_batch_nr
                                  lv_chunk_count.
      CLEAR lt_chunk.
    ENDIF.

  ENDLOOP.

  IF lt_chunk IS NOT INITIAL.
    PERFORM start_task USING lt_chunk
                             lv_timestamp
                             lv_dest_server
                       CHANGING pt_log
                                lv_batch_nr
                                lv_chunk_count.
  ENDIF.


  WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_free_tasks = lv_total_tasks.

  "==============================
  " Log finale
  "==============================
  IF sy-batch = abap_true.
    WRITE: / |Fine parallelizzazione - Tasks: { gv_free_tasks }/{ lv_total_tasks }|.
    WRITE: / |Generici: { lv_group_count } - Materiali: { lv_mat_count }|.


  ELSE.

    DATA(lv_msg) = CONV string( TEXT-w02 ).
    DATA(lv_tsk) = |{ gv_free_tasks }/{ lv_total_tasks }|.
    DATA(lv_trecord) = CONV str( lines( pt_sel_rows ) ).
    CONDENSE lv_trecord.
    REPLACE ALL OCCURRENCES OF '&1' IN lv_msg WITH lv_tsk.
    lv_msg = |{ lv_msg }{ cl_abap_char_utilities=>newline }|.
    REPLACE ALL OCCURRENCES OF '&2' IN lv_msg WITH lv_trecord.
    PERFORM popup_message USING TEXT-t01
                                lv_msg.
  ENDIF.

*  PERFORM log_dump_bapi USING       pt_sel_rows
*                                    lv_timestamp.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form log_dump_bapi
*&---------------------------------------------------------------------*
*FORM log_dump_bapi USING pt_sel_rows TYPE tty_plnprice
*                         iv_timestamp TYPE timestamp.
*  DATA: lt_log TYPE TABLE OF ztco_plnpricelog.
*  SELECT pt~*
*    FROM @pt_sel_rows AS pt
*    LEFT OUTER JOIN ztco_plnpricelog AS z
*      ON  z~matnr = pt~matnr
*      AND z~werks = pt~bwkey
*      AND z~bukrs = pt~bukrs
*      AND z~idrun = @iv_timestamp
*    WHERE z~matnr IS NULL
*    INTO TABLE @DATA(lt_material_err).
*
*  IF lt_material_err IS INITIAL.
*    RETURN.
*  ENDIF.
*
*
*
*  LOOP AT lt_material_err INTO DATA(ls_err).
*
*    WRITE: / ls_err-matnr.
*
*    APPEND VALUE ztco_plnpricelog(
*      matnr   = ls_err-matnr
*      werks   = ls_err-bwkey
*      bukrs   = ls_err-bukrs
*      plp1    = ls_err-zplnprc
*      idrun   = iv_timestamp
*      status  = 'E'
*      message = 'Generic error in BAPI_MATERIAL_MAINTAINDATA_RT'
*    ) TO lt_log.
*
*  ENDLOOP.
*
*  "==============================
*  " Persistenza
*  "==============================
*  MODIFY ztco_plnpricelog FROM TABLE lt_log.
*  COMMIT WORK AND WAIT.
*
*ENDFORM.

*&---------------------------------------------------------------------*
*& Form start_task
*&---------------------------------------------------------------------*
FORM start_task
  USING    it_chunk       TYPE ztco_plnprice
           iv_timestamp   TYPE timestamp
           pv_app_server  TYPE rzllitab-applserver
  CHANGING ct_log         TYPE tty_logtable
           cv_batch_nr    TYPE i
           cv_chunk_count TYPE i.

  DATA(lv_taskname) = |TASK_{ cv_batch_nr + 1 }|.
  DATA(lv_daily) = COND #( WHEN rb_all = abap_true THEN 'A' ELSE COND #( WHEN rb_day = abap_true THEN 'D' ELSE 'M') ).
  APPEND INITIAL LINE TO ct_log ASSIGNING FIELD-SYMBOL(<lfs_log>).

  cv_batch_nr += 1.

  WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_free_tasks > 0.
  gv_free_tasks -= 1.

  <lfs_log>-taskname = lv_taskname.

  CALL FUNCTION 'ZFMCO_PLNPRICE_OPT'
    STARTING NEW TASK lv_taskname
    DESTINATION IN GROUP pv_app_server
    PERFORMING end_of_task_opt ON END OF TASK
    EXPORTING
      iv_test       = pa_test
      iv_daily      = lv_daily
      iv_free_tasks = gv_free_tasks
      iv_mode       = p_mode
    TABLES
      t_rows        = it_chunk.

  cv_chunk_count = 0.

ENDFORM.
*
*FORM start_task_sku
*  USING    it_chunk       TYPE ztco_plnprice
*           iv_timestamp   TYPE timestamp
*           pv_app_server  TYPE rzllitab-applserver
*  CHANGING ct_log         TYPE tty_logtable
*           cv_batch_nr    TYPE i
*           cv_chunk_count TYPE i.
*
*  DATA(lv_taskname) = |TASK_{ cv_batch_nr + 1 }|.
*  DATA(lv_daily) = COND #( WHEN rb_all = abap_true THEN 'A' ELSE COND #( WHEN rb_day = abap_true THEN 'D' ELSE 'M') ).
*  APPEND INITIAL LINE TO ct_log ASSIGNING FIELD-SYMBOL(<lfs_log>).
*
*  cv_batch_nr += 1.
*
*  WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_free_tasks > 0.
*  gv_free_tasks -= 1.
*
*  <lfs_log>-taskname = lv_taskname.
*
*  CALL FUNCTION 'ZFMCO_PLNPRICE_SKU'
*    STARTING NEW TASK lv_taskname
*    DESTINATION IN GROUP pv_app_server
*    PERFORMING end_of_task ON END OF TASK
*    EXPORTING
*      iv_test       = pa_test
*      iv_daily      = lv_daily
*      iv_free_tasks = gv_free_tasks
*      iv_mode       = p_mode
*    TABLES
*      t_rows        = it_chunk.
*
*  cv_chunk_count = 0.
*
*ENDFORM.

*&---------------------------------------------------------------------*
*& Form end_of_task
*&---------------------------------------------------------------------*
FORM end_of_task CHANGING pt_task.

  DATA: ls_return TYPE ztco_plnpricelog,
        lt_rows   TYPE ztco_plnprice.
  RECEIVE RESULTS FROM FUNCTION 'ZFMCO_PLNPRICE_SKU'
      TABLES
        t_rows = lt_rows
      EXCEPTIONS
         communication_failure = 1
         system_failure        = 2
         resource_failure      = 3.

  gv_free_tasks += 1.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form end_of_task
*&---------------------------------------------------------------------*
FORM end_of_task_opt CHANGING pt_task.

  DATA: ls_return TYPE ztco_plnpricelog,
        lt_rows   TYPE ztco_plnprice.
  RECEIVE RESULTS FROM FUNCTION 'ZFMCO_PLNPRICE_OPT'
      TABLES
        t_rows = lt_rows
      EXCEPTIONS
         communication_failure = 1
         system_failure        = 2
         resource_failure      = 3.

  gv_free_tasks += 1.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form print_std_0
*&---------------------------------------------------------------------*
FORM print_std_0  CHANGING p_gt_std_out.

  SELECT *
    FROM ztco_std_price_0
      WHERE bukrs IN @so_soc
        AND werks IN @so_plant
        AND matnr IN @so_matnr
        AND zpld1 IN @so_datum
  INTO CORRESPONDING FIELDS OF TABLE @gt_std_out.
  IF sy-subrc = 0.
    PERFORM print_data USING gt_std_out
                             ''.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form popup_message
*&---------------------------------------------------------------------*
FORM popup_message
  USING iv_title   TYPE string
        iv_message TYPE string.

  DATA: lv_answer TYPE c LENGTH 1,
        lv_title  TYPE string,
        lv_line1  TYPE string.

  lv_title = iv_title.
  lv_line1 = iv_message.

  CALL FUNCTION 'POPUP_TO_INFORM'
    EXPORTING
      titel = lv_title
      txt1  = lv_line1
      txt2  = ''.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form delete_log
*&---------------------------------------------------------------------*
FORM delete_log.

  IF so_tm IS INITIAL AND so_dt IS INITIAL AND so_tmstp IS INITIAL .
    MESSAGE TEXT-e04 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
    EXIT.
  ELSE.
    DELETE FROM ztco_plnpricelog
      WHERE timemod IN so_tm
        AND idrun   IN so_tmstp
        AND execdatum IN so_dt.
    COMMIT WORK AND WAIT.

    MESSAGE TEXT-s06 TYPE 'S'.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form data_prepare
*&---------------------------------------------------------------------*
FORM data_prepare  CHANGING pt_tab TYPE tty_plnprice.
  DATA: lv_next_month TYPE sy-datum.
  DATA(lv_current_date) = sy-datum.
  lv_current_date+6(2) = '01'.
  CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
    EXPORTING
      date      = lv_current_date
      days      = '00'
      months    = '01'
      signum    = '+'
      years     = '00'
    IMPORTING
      calc_date = lv_next_month.


  LOOP AT pt_tab ASSIGNING FIELD-SYMBOL(<lfs_tab>).
    <lfs_tab>-zcurconv = COND #( WHEN <lfs_tab>-konwa = <lfs_tab>-zzcurcc THEN 1 ELSE <lfs_tab>-zcurconv ).

    IF <lfs_tab>-kpein <> 0.
      <lfs_tab>-zplnprc = ( <lfs_tab>-zlotccst / <lfs_tab>-kpein ) * <lfs_tab>-kbetr * <lfs_tab>-zcurconv.
      IF <lfs_tab>-zzcurcc = 'TWD'. "taiwan.
        <lfs_tab>-zplnprc *= 100.
      ENDIF.
    ENDIF.
    IF rb_day IS NOT INITIAL OR rb_all IS NOT INITIAL.
      <lfs_tab>-zpld1 = sy-datum.
    ELSEIF rb_month IS NOT INITIAL.
      <lfs_tab>-zpld1 = lv_next_month.
    ENDIF.

  ENDLOOP.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form get_generic
FORM get_generic  CHANGING gt_generic TYPE tty_generic.

  CASE abap_true.
    WHEN rb_all OR rb_month.
      SELECT DISTINCT satnr
    FROM zco_cds_generic
      WHERE satnr IN @so_matnr
        AND bukrs  IN @so_bukrs
        AND bwkey  IN @so_werks
        AND fsh_season_year  IN @so_gjahr
        AND season  IN @so_seas
      INTO CORRESPONDING FIELDS OF TABLE @gt_generic.

    WHEN rb_day.
      SELECT DISTINCT cds~*
        FROM zco_cds_generic AS cds
        INNER JOIN zco_cds_pln_mara AS mara ON mara~satnr = cds~satnr
                                           AND mara~stprs = 0
          WHERE cds~bukrs             IN  @so_bukrs
            AND cds~season            IN @so_seas
            AND cds~fsh_season_year   IN @so_gjahr
            AND cds~satnr             IN @so_matnr
            AND cds~bwkey             IN @so_werks
            AND mara~stprs  EQ 0
*          AND datab > cds~laepr
            INTO CORRESPONDING FIELDS OF TABLE @gt_generic.
*    WHEN rb_month.
*      SELECT cds~*
*        FROM zco_cds_generic AS cds
*          INNER JOIN zco_cds_pln_mara AS mara ON mara~satnr = cds~satnr
*                                             AND mara~stprs = 0
*       WHERE cds~bukrs                IN  @so_bukrs
*            AND cds~season            IN @so_seas
*            AND cds~fsh_season_year   IN @so_gjahr
*            AND cds~satnr             IN @so_matnr
*            AND cds~bwkey             IN @so_werks
*            INTO CORRESPONDING FIELDS OF TABLE @gt_generic.
*    WHEN OTHERS.
  ENDCASE.





* ----------------------------------------------------------------------------------

* TBD - Start

* ----------------------------------------------------------------------------------

* Secondo me questa select rischia di essere troppo grossa.
* Forse la cambierei con la seguente

*  SELECT DISTINCT satnr
*  FROM zco_cds_generic
*    WHERE satnr IN @so_matnr
*      AND bukrs  IN @so_bukrs
*      AND bwkey  IN @so_werks
*      AND fsh_season_year  IN @so_gjahr
*      AND season IN @so_seas
*    INTO CORRESPONDING FIELDS OF TABLE @gt_generic.

* In questo modo estraiamo sostanzialmente solo la lista dei generici che soddisfano i filtri
* Poi, nel processo per singolo generico andremo a differenziare per
* società, plant, season, season_year per
* per calcolare il planned price


* ----------------------------------------------------------------------------------

* TBD - End

* ----------------------------------------------------------------------------------



ENDFORM.
*&---------------------------------------------------------------------*
*& Form exec_by_generic
*&---------------------------------------------------------------------*

FORM exec_by_generic  CHANGING gt_generic  TYPE tty_generic
                               pt_log      TYPE tty_logtable.

  DATA lv_dest_server TYPE rzlli_asvr.
  "==============================
  " Parametri
  "==============================
  SELECT *
    FROM ztco_param_proc
    WHERE sysid = @sy-sysid
    INTO TABLE @DATA(lt_param).

  DATA(lv_group_name) = VALUE rzlli_apcl( lt_param[ parametro = 'GROUP_NAME' ]-valore OPTIONAL ).
  DATA(lv_lowerbound) = VALUE int4( lt_param[ parametro = 'LOWERBOUND' ]-valore OPTIONAL ).
  DATA(lv_upperbound) = VALUE int4( lt_param[ parametro = 'UPPERBOUND' ]-valore OPTIONAL ).
  DATA(lv_tolerance)  = VALUE decfloat16( lt_param[ parametro = 'TOLERANCE' ]-valore OPTIONAL ).
  DATA(lv_chunk_size) = VALUE i( lt_param[ parametro = 'ARTICOLI_PROCESSO' ]-valore OPTIONAL ).

  IF lv_group_name IS INITIAL OR
     lv_lowerbound IS INITIAL OR
     lv_upperbound IS INITIAL OR
     lv_tolerance  IS INITIAL.

    MESSAGE TEXT-e03 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

  PERFORM get_app_server USING pa_svr
                               lv_group_name
                         CHANGING lv_dest_server.

  "==============================
  " Parallel config
  "==============================
  zcl_md_utilities=>get_parallel_conf(
    EXPORTING
      iv_group_name = lv_group_name
      iv_lowerbound = lv_lowerbound
      iv_upperbound = lv_upperbound
      iv_tolerance  = lv_tolerance
    IMPORTING
      es_return     = DATA(ls_return)
      ev_parallel   = DATA(lv_parallel)
  ).

  IF ls_return-type = 'E'.
    MESSAGE ls_return-message TYPE 'E'.
  ENDIF.

  gv_free_tasks = lv_parallel.
  DATA(lv_total_tasks) = lv_parallel.

  "==============================
  " Pre-processing
  "==============================

  SORT gt_generic BY satnr.
  delete ADJACENT DUPLICATES FROM gt_generic COMPARING satnr.

  DATA(lv_lines) = lines( gt_generic ).
  WRITE: / |Numero generici: { lv_lines }|.

  "==============================
  " Variabili
  "==============================
  DATA: lt_chunk       TYPE tty_generic,
        lv_timestamp   TYPE timestamp,
        lv_chunk_count TYPE i,
        ls_chunk       TYPE tty_generic,
        lv_batch_nr    TYPE i.

  GET TIME STAMP FIELD lv_timestamp.

  lv_chunk_count = 1.
  LOOP AT gt_generic INTO DATA(ls_generic).




    IF lv_chunk_count >= lv_chunk_size.
      PERFORM start_task_gen USING lt_chunk
                                   lv_dest_server
                             CHANGING lt_log
                                      lv_batch_nr.
      CLEAR lt_chunk.
      lv_chunk_count = 1.
    ENDIF.


    lv_chunk_count += 1.
    APPEND ls_generic TO lt_chunk.

  ENDLOOP.

  IF lt_chunk IS NOT INITIAL.
    lv_batch_nr += 1.
    PERFORM start_task_gen USING lt_chunk
                                 lv_dest_server
                        CHANGING lt_log
                                 lv_batch_nr.
  ENDIF.


  WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_free_tasks = lv_total_tasks.

  "==============================
  " Log finale
  "==============================
  IF sy-batch = abap_true.
    WRITE: / |Fine parallelizzazione - Tasks: { gv_free_tasks }/{ lv_total_tasks }|.
    WRITE: / |Gruppi: { lv_chunk_count }|.


  ELSE.

*    DATA(lv_msg) = CONV string( TEXT-w02 ).
*    DATA(lv_tsk) = |{ gv_free_tasks }/{ lv_total_tasks }|.
*    DATA(lv_trecord) = CONV str( lines( pt_ge ) ).
*    CONDENSE lv_trecord.
*    REPLACE ALL OCCURRENCES OF '&1' IN lv_msg WITH lv_tsk.
*    lv_msg = |{ lv_msg }{ cl_abap_char_utilities=>newline }|.
*    REPLACE ALL OCCURRENCES OF '&2' IN lv_msg WITH lv_trecord.
*    PERFORM popup_message USING TEXT-t01
*                                lv_msg.
  ENDIF.

*  PERFORM log_dump_bapi USING       pt_sel_rows
*                                    lv_timestamp.
*



ENDFORM.

FORM start_task_gen
  USING    it_chunk       TYPE tty_generic
           pv_app_server  TYPE rzlli_asvr
  CHANGING ct_log         TYPE tty_logtable
           cv_batch_nr    TYPE i.

  cv_batch_nr += 1.
  DATA(lv_taskname) = |TASK_{ cv_batch_nr + 1 }|.
  DATA(lv_daily) = COND #( WHEN rb_all = abap_true THEN 'A' ELSE COND #( WHEN rb_day = abap_true THEN 'D' ELSE 'M') ).
  APPEND INITIAL LINE TO ct_log ASSIGNING FIELD-SYMBOL(<lfs_log>).



  WAIT FOR ASYNCHRONOUS TASKS UNTIL gv_free_tasks > 0.
  gv_free_tasks -= 1.

  <lfs_log>-taskname = lv_taskname.

  CALL FUNCTION 'ZFMCO_PLNPRICE_BY_GENERIC'
    STARTING NEW TASK lv_taskname
    DESTINATION IN GROUP pv_app_server
    PERFORMING end_of_task_gen ON END OF TASK
    EXPORTING
      iv_test        = pa_test
      iv_daily       = lv_daily
      iv_free_tasks  = gv_free_tasks
      iv_mode        = p_mode
    TABLES
      t_rows         = it_chunk
      ct_return      = ct_log
      so_bukrs       = so_bukrs
      so_bwkey       = so_werks
      so_season      = so_seas
      so_season_year = so_gjahr.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form end_of_task
*&---------------------------------------------------------------------*
FORM end_of_task_gen CHANGING pt_task.

  RECEIVE RESULTS FROM FUNCTION 'ZFMCO_PLNPRICE_BY_GENERIC'
      EXCEPTIONS
         communication_failure = 1
         system_failure        = 2
         resource_failure      = 3.

  gv_free_tasks += 1.

ENDFORM.

FORM get_app_server
  USING    pa_svr        TYPE rzllitab-applserver
           lv_group_name TYPE rzllitab-applserver
  CHANGING lv_dest_server TYPE rzllitab-applserver.

  DATA: lv_svr TYPE rzllitab.

  IF pa_svr IS INITIAL.
    lv_dest_server = lv_group_name.
    IF lv_dest_server IS INITIAL.
      PERFORM error_message.
    ENDIF.
  ELSE.
    SELECT SINGLE *
      FROM rzllitab
      WHERE classname = @pa_svr
      INTO @lv_svr.

    IF sy-subrc <> 0.
      PERFORM error_message.
    ELSE.
      lv_dest_server = pa_svr.
    ENDIF.
  ENDIF.

ENDFORM.


FORM error_message.
  WRITE: / 'app. server not found'.
  MESSAGE 'App. server not found' TYPE 'E'.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form resolve_matnr_to_generic
*&---------------------------------------------------------------------*
*& Checks if so_matnr contains SKU materials (model_part_color_size).
*& If so, resolves the generic material (model_part_color) from MARA-SATNR.
*& If already generic (3 segments), leaves it unchanged.
*&---------------------------------------------------------------------*
FORM resolve_matnr_to_generic.

  DATA: lt_parts TYPE STANDARD TABLE OF string,
        lv_satnr TYPE mara-satnr.

  LOOP AT so_matnr ASSIGNING FIELD-SYMBOL(<fs_matnr>).

    SPLIT <fs_matnr>-low AT '_' INTO TABLE lt_parts.

    IF lines( lt_parts ) = 4.
      " SKU format (modello_parte_colore_taglia) -> resolve generic from MARA
      SELECT SINGLE satnr
        FROM mara
        WHERE matnr = @<fs_matnr>-low
        INTO @lv_satnr.

      IF sy-subrc = 0 AND lv_satnr IS NOT INITIAL.
        <fs_matnr>-low = lv_satnr.
      ENDIF.

      CLEAR lv_satnr.
    ENDIF.

    " If 3 segments (generic) or other -> leave unchanged

  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form preview_plnprice
*&---------------------------------------------------------------------*
*& Extracts planned prices following the same logic as
*& ZFMCO_PLNPRICE_BY_GENERIC but limits output to cs_preview_limit
*& records for visual check in SALV.
*&---------------------------------------------------------------------*
FORM preview_plnprice USING    pt_generic TYPE tty_generic
                      CHANGING pt_out     TYPE tty_output.

  DATA: lv_plnprc TYPE dzplp1,
        lv_date   TYPE sy-datum,
        lv_count  TYPE i,
        ls_out    TYPE ty_output.

  CLEAR pt_out.

*--- Determine date based on radio button ---*
  IF rb_day IS NOT INITIAL OR rb_all IS NOT INITIAL.
    lv_date = sy-datum.
  ELSEIF rb_month IS NOT INITIAL.
    DATA: lv_next_month TYPE sy-datum.
    DATA(lv_current_date) = sy-datum.
    lv_current_date+6(2) = '01'.
    CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
      EXPORTING
        date      = lv_current_date
        days      = '00'
        months    = '01'
        signum    = '+'
        years     = '00'
      IMPORTING
        calc_date = lv_next_month.
    lv_date = lv_next_month.
  ENDIF.

*--- Extract SKU materials for the given generics ---*
  IF rb_day IS NOT INITIAL.
    SELECT mara~*
      FROM zco_cds_pln_mara AS mara
      INNER JOIN @pt_generic AS gen ON gen~satnr = mara~satnr
        WHERE mara~bukrs IN @so_bukrs
          AND mara~season IN @so_seas
          AND mara~gjahr IN @so_gjahr
          AND mara~bwkey IN @so_werks
          AND mara~stprs = 0
      INTO TABLE @DATA(lt_sku).
  ELSE.
    SELECT mara~*
      FROM zco_cds_pln_mara AS mara
      INNER JOIN @pt_generic AS gen ON gen~satnr = mara~satnr
        WHERE mara~bukrs IN @so_bukrs
          AND mara~season IN @so_seas
          AND mara~gjahr IN @so_gjahr
          AND mara~bwkey IN @so_werks
      INTO TABLE @lt_sku.
  ENDIF.

  IF lt_sku IS INITIAL.
    RETURN.
  ENDIF.

*--- Extract details ---*
  SELECT det~*
    FROM zco_cds_pln_details AS det
    INNER JOIN @pt_generic AS gen ON det~satnr = gen~satnr
      WHERE det~bwkey IN @so_werks
        AND det~season IN @so_seas
        AND det~gjahr  IN @so_gjahr
    INTO TABLE @DATA(lt_details).

*--- Extract pricing conditions ---*
  SELECT a920~*, curr~*, tcurr~*
    FROM zco_cds_a920_a921_plnpr AS a920
     INNER JOIN @lt_details AS list ON list~zzmodel  = a920~zz1_model_pci
                                   AND list~zzparte  = a920~zz1_parte_pci
                                   AND list~season   = a920~fsh_season
                                   AND list~gjahr    = a920~fsh_season_year
                                   AND list~pltyp    = a920~pltyp
     LEFT OUTER JOIN tcurf AS curr ON curr~kurst = 'EURX'
                                  AND curr~fcurr = a920~konwa
                                  AND curr~tcurr = list~zzcurcc
     LEFT OUTER JOIN zcds_maxcurr AS tcurr ON tcurr~kurst = 'EURX'
                                          AND tcurr~fcurr = a920~konwa
                                          AND tcurr~tcurr = list~zzcurcc
    INTO TABLE @DATA(lt_list).

*--- Extract currency decimals ---*
  SELECT curr~*
    FROM tcurx AS curr
    INNER JOIN @lt_details AS det ON curr~currkey = det~zzcurcc
    INTO TABLE @DATA(lt_curr).

*--- Calculate planned prices (limited to sample) ---*
  LOOP AT lt_sku INTO DATA(ls_sku_group) GROUP BY ( matnr = ls_sku_group-matnr ).

    LOOP AT GROUP ls_sku_group INTO DATA(ls_row).

      IF lv_count >= cs_preview_limit.
        EXIT.
      ENDIF.

      CLEAR lv_plnprc.

      READ TABLE lt_details WITH KEY matnr  = ls_row-matnr
                                     bwkey  = ls_row-bwkey
                                     season = ls_row-season
                                     gjahr  = ls_row-fsh_season_year
                            INTO DATA(ls_details).

      IF sy-subrc = 0.

        READ TABLE lt_list WITH KEY a920-zz1_model_pci  = ls_details-zzmodel
                                    a920-zz1_parte_pci  = ls_details-zzparte
                                    a920-zz1_color_pci  = ls_details-zzcodcolor
                                    a920-fsh_season     = ls_details-season
                                    a920-fsh_season_year = ls_details-gjahr
                                    a920-zz1_fpr_pci    = ls_details-zzfpr
                                    a920-pltyp          = ls_details-pltyp
                           INTO DATA(ls_a920).

        IF sy-subrc <> 0.
          CLEAR ls_a920.
          READ TABLE lt_list WITH KEY a920-zz1_model_pci  = ls_details-zzmodel
                                      a920-zz1_parte_pci  = ls_details-zzparte
                                      a920-zz1_color_pci  = 'DUMMY'
                                      a920-fsh_season     = ls_details-season
                                      a920-fsh_season_year = ls_details-gjahr
                                      a920-zz1_fpr_pci    = ls_details-zzfpr
                                      a920-pltyp          = ls_details-pltyp
                             INTO ls_a920.
        ENDIF.

        IF ls_a920 IS NOT INITIAL.

          IF rb_month IS NOT INITIAL AND ls_a920-a920-datab <= ls_row-laepr.
            CONTINUE.
          ENDIF.

          IF ls_details-zzcurcc <> ls_a920-a920-konwa AND ls_a920-curr-tfact <> 0.
            DATA(lv_curconv) = COND ukurs_curr(
              WHEN ls_a920-a920-konwa = ls_details-zzcurcc THEN 1
              ELSE ( ls_a920-tcurr-ukurs * -1 ) ).
            lv_plnprc = ( ls_a920-curr-ffact / ls_a920-curr-tfact ) * ls_a920-a920-kbetr * lv_curconv.
          ELSE.
            lv_plnprc = ( ls_details-peinh / ls_a920-a920-kpein ) * ls_a920-a920-kbetr.
          ENDIF.

          READ TABLE lt_curr WITH KEY currkey = ls_details-zzcurcc INTO DATA(ls_curx).
          IF sy-subrc = 0 AND ls_curx-currdec = 0.
            lv_plnprc *= 100.
          ENDIF.

          ls_out-bukrs   = ls_row-bukrs.
          ls_out-bwkey   = ls_row-bwkey.
          ls_out-matnr   = ls_row-matnr.
          ls_out-zzfpr   = ls_details-zzfpr.
          ls_out-zplnprc = lv_plnprc.
          ls_out-konwa   = ls_a920-a920-konwa.
          ls_out-zpld1   = lv_date.
          ls_out-stprs   = ls_row-stprs.
          ls_out-laepr   = ls_row-laepr.

          APPEND ls_out TO pt_out.
          lv_count += 1.
          CLEAR ls_out.
        ENDIF.
      ENDIF.

    ENDLOOP.

    IF lv_count >= cs_preview_limit.
      EXIT.
    ENDIF.

  ENDLOOP.

ENDFORM.
