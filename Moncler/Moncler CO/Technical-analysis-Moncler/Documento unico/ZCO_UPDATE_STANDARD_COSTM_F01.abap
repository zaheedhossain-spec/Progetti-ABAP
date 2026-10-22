*&---------------------------------------------------------------------*
*& Include          ZFI_STDCOSTCHANGE_F01
*&---------------------------------------------------------------------*
FORM f_refresh_clear .

  FREE gt_output.
ENDFORM.
FORM f_selections.

  DATA: li_num_generics TYPE i.

  DATA: lt_out LIKE gt_output.



  SELECT mara~satnr,
         mbew~matnr,
         mbew~bwkey,
         mbew~stprs,
         mbew~bwprs,
         mbew~bwprh,
         mara~zzmodel,
         mara~zzparte,
         mara~color,
         mara~size1,
         mara~saiso,
         mara~saisj,
         mara~meins,
         mara~mtart,
         mara~matkl,
         mbew~peinh,
         mbew~bwpei " --- FMANCOSU - Insert 11.10.2022 16:57:03
    FROM mbew
   INNER JOIN mara
      ON mbew~matnr = mara~matnr
   WHERE mbew~bwkey IN @s_bwkey
     AND mara~mtart IN @s_mtart
     AND mbew~matnr IN @s_matnr
     AND mara~matkl IN @s_matkl
     AND mbew~bklas IN @s_bklas
     AND mara~lvorm EQ @space
    INTO TABLE @gi_mara.
* PACKAGE SIZE @gv_zfi_fin002_packagesize. " --- FMANCOSU - Insert 03.01.2023 17:16:11.
  IF NOT sy-subrc IS INITIAL.

    MESSAGE s208(00) WITH TEXT-e01
      DISPLAY LIKE 'E'.
    STOP.

  ENDIF.

  SELECT *
    FROM ztfi_r1stdcost
*   INNER JOIN @li_mara AS li_mara ##ITAB_KEY_IN_SELECT
*      ON li_mara~zzmodel = ztfi_r1stdcost~model
*     AND li_mara~zzparte = ztfi_r1stdcost~parte
    FOR ALL ENTRIES IN @gi_mara
   WHERE ztfi_r1stdcost~zvers = @gv_zvers " --- FMANCOSU - Insert 29.12.2022 17:29:45
     AND ztfi_r1stdcost~zctyp = @gv_zctyp " --- FMANCOSU - Insert 29.12.2022 17:29:46
     AND ztfi_r1stdcost~datbi = '99991231'
     AND ztfi_r1stdcost~bwkey IN @gr_bwkey2 " --- FMANCOSU - Insert 29.12.2022 18:49:29
     AND ztfi_r1stdcost~loekz = @space
     AND ztfi_r1stdcost~model = @gi_mara-zzmodel
     AND ztfi_r1stdcost~parte = @gi_mara-zzparte
     AND ztfi_r1stdcost~fsh_season IN @s_seas1
     AND ztfi_r1stdcost~fsh_season_year IN @s_year1
    INTO TABLE @gi_r1stdcost.

  SELECT *
    FROM ztfi_r1stdcost
*   INNER JOIN @li_mara AS li_mara ##ITAB_KEY_IN_SELECT
*       ON li_mara~zzparte = ztfi_r1stdcost~parte
   FOR ALL ENTRIES IN @gi_mara
   WHERE ztfi_r1stdcost~zvers = @gv_zvers
     AND ztfi_r1stdcost~zctyp = @gv_zctyp
     AND ztfi_r1stdcost~datbi = '99991231'
     AND ztfi_r1stdcost~bwkey IN @gr_bwkey2 " --- FMANCOSU - Insert 29.12.2022 18:49:49
     AND ztfi_r1stdcost~loekz = @space
     AND ztfi_r1stdcost~model = @space
     AND ztfi_r1stdcost~parte = @gi_mara-zzparte
     AND ztfi_r1stdcost~fsh_season IN @s_seas1
     AND ztfi_r1stdcost~fsh_season_year IN @s_year1
    APPENDING TABLE @gi_r1stdcost.





ENDFORM.
FORM f_get_alv.

  CONSTANTS lc_container TYPE char9 VALUE 'CONTAINER'.

  IF NOT go_alv IS BOUND.

    CREATE OBJECT go_custom_container
      EXPORTING
        container_name              = lc_container
      EXCEPTIONS
        cntl_error                  = 1
        cntl_system_error           = 2
        create_error                = 3
        lifetime_error              = 4
        lifetime_dynpro_dynpro_link = 5
        OTHERS                      = 6.
    CHECK sy-subrc IS INITIAL.

    CREATE OBJECT go_alv
      EXPORTING
        i_parent          = go_custom_container
*       i_appl_events     =
      EXCEPTIONS
        error_cntl_create = 1
        error_cntl_init   = 2
        error_cntl_link   = 3
        error_dp_create   = 4
        OTHERS            = 5.
    CHECK sy-subrc IS INITIAL.

    PERFORM f_get_fieldcat USING gt_output
                           CHANGING gt_fieldcat.

    IF NOT gt_fieldcat IS INITIAL.

      go_alv->set_table_for_first_display( EXPORTING
*                                            it_toolbar_excluding           = VALUE ui_functions( ( cl_gui_alv_grid=>mc_fg_edit ) )
                                            is_layout                      = VALUE lvc_s_layo( zebra = abap_on
                                                                                               sel_mode = 'A' )
                                            i_bypassing_buffer = abap_on
                                            is_variant                    = VALUE disvariant( report = sy-repid )
                                            i_save  = 'A'
                                           CHANGING
                                             it_outtab                     = gt_output
                                             it_fieldcatalog               = gt_fieldcat
                                           EXCEPTIONS
                                             invalid_parameter_combination = 1
                                             program_error                 = 2
                                             too_many_lines                = 3
                                             OTHERS                        = 4 ).
    ENDIF.
  ELSE.

    PERFORM f_refresh_alv CHANGING go_alv.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_get_fieldcat
*&---------------------------------------------------------------------*
FORM f_get_fieldcat  USING pi_tab TYPE ANY TABLE
                     CHANGING pi_fcat TYPE lvc_t_fcat.

  DATA: lv_tabdescr TYPE REF TO cl_abap_structdescr,
        lv_data     TYPE REF TO data,
        li_dfies    TYPE ddfields,
        ls_dfies    TYPE dfies,
        ls_fieldcat TYPE LINE OF lvc_t_fcat.

  FREE pi_fcat.

  CREATE DATA lv_data LIKE LINE OF pi_tab.

  lv_tabdescr ?= cl_abap_structdescr=>describe_by_data_ref( lv_data ).
  li_dfies = cl_salv_data_descr=>read_structdescr( lv_tabdescr ).

  LOOP AT li_dfies
    INTO ls_dfies.

    MOVE-CORRESPONDING ls_dfies TO ls_fieldcat.
    APPEND ls_fieldcat TO pi_fcat.
    CLEAR ls_fieldcat.
  ENDLOOP.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_get_tvarvc
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_get_tvarvc .

  DATA(lo_tvarvc) = NEW ztl_bck005l_tvarv( ip_name = 'ZFI-FIN002' ).

  IF lo_tvarvc IS BOUND.

*    lo_tvarvc->get_const_single(
*      EXPORTING
*        ip_name  = 'BUKRS'
*      CHANGING
*        cp_value = gv_zfi_fin002_bukrs ).

    lo_tvarvc->get_const_single(
      EXPORTING
        ip_name  = 'BWKEY'
      CHANGING
        cp_value = gv_zfi_fin002_bwkey ).

    lo_tvarvc->get_const_single(
      EXPORTING
        ip_name  = 'MTART'
      CHANGING
        cp_value = gv_zfi_fin002_mtart ).

    lo_tvarvc->get_const_single(
         EXPORTING
           ip_name  = 'PACKAGESIZE'
         CHANGING
           cp_value = gv_zfi_fin002_packagesize ).

    lo_tvarvc->get_const_single(
        EXPORTING
          ip_name  = 'PATH'
        CHANGING
          cp_value = gv_zfi_fin002_path ).

*    p_bukrs = gv_zfi_fin002_bukrs.
*    p_bwkey = gv_zfi_fin002_bwkey.

    APPEND VALUE #( sign = 'I'
                    option = 'EQ'
                    low = gv_zfi_fin002_mtart ) TO s_mtart.

*    CALL METHOD lo_tvarvc->get_const_range
*      EXPORTING
*        ip_name  = 'MAIL'
*      IMPORTING
*        tp_range = gr_mail.

    lo_tvarvc->get_const_single(
        EXPORTING
          ip_name  = 'OBJECT'
        CHANGING
          cp_value = gv_object ).

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form F_REFRESH_ALV
*&---------------------------------------------------------------------*
FORM f_refresh_alv CHANGING p_alv LIKE go_alv.

  p_alv->refresh_table_display( EXPORTING is_stable      = CONV lvc_s_stbl( 'XX' )
                                          i_soft_refresh =  'X' ).
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_user_command
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_user_command .

  DATA(lv_ucomm) = sy-ucomm.
  CLEAR sy-ucomm.

  CASE lv_ucomm.
    WHEN '&F03'.

      LEAVE TO SCREEN 0.
    WHEN '&F15'.

      LEAVE PROGRAM.
    WHEN '&F12'.

      LEAVE PROGRAM.
    WHEN '&SAVE'.

      PERFORM f_bapi.
  ENDCASE.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_mand_check
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_mand_check .

  REFRESH: gi_mara, gi_fsh_seasons_mat, gi_r1stdcost.
  FREE: gi_mara, gi_fsh_seasons_mat, gi_r1stdcost.

  IF
*    p_bukrs IS INITIAL OR
     s_bwkey IS INITIAL OR
     p_vertyp IS INITIAL OR
     p_budat IS INITIAL.

    MESSAGE s055(00)
    DISPLAY LIKE 'E'.

    STOP.

  ELSE.

    SELECT SINGLE *
      FROM ztfi_fin002zctyp
     WHERE zctyp1 = @p_vertyp
       AND spras = @sy-langu
      INTO @DATA(ls_fin002zctyp).
    IF NOT sy-subrc IS INITIAL.

      MESSAGE s208(00)
        WITH TEXT-e05
        DISPLAY LIKE 'E'.

      STOP.
    ENDIF.

    gv_zctyp = ls_fin002zctyp-zctyp.
    gv_zvers = ls_fin002zctyp-zvers.

  ENDIF.

  IF p_budat < sy-datum.

    MESSAGE s208(00)
      WITH TEXT-e00
      DISPLAY LIKE 'E'.

    STOP.
  ENDIF.

  IF s_datab IS INITIAL AND rb_delta IS NOT INITIAL.
    MESSAGE s055(00) DISPLAY LIKE 'E'.

    STOP.
  ENDIF.

  IF s_year1 IS NOT INITIAL OR s_seas1 IS NOT INITIAL.

    IF s_year1 IS INITIAL OR s_seas1 IS INITIAL.
      MESSAGE s208(00) DISPLAY LIKE 'E' WITH 'Validate the Season and Year Season fields'(011).
      STOP.
    ENDIF.

  ENDIF.

*Inizio modifiche DDEBATTISTA 10/06/2026
*  LOOP AT s_bwkey
*    ASSIGNING FIELD-SYMBOL(<lfs_bwkey2>).
*
*    APPEND VALUE #( sign = 'I'
*                    option = 'EQ'
*                    low = <lfs_bwkey2>-low+2(2) ) TO gr_bwkey2.
*  ENDLOOP.
  SELECT plant, bwkey
    FROM ztco_stdcst_bwk
    WHERE plant IN @s_bwkey
    INTO TABLE @DATA(lt_bwkey).
  IF sy-subrc = 0.
    LOOP AT s_bwkey
      ASSIGNING FIELD-SYMBOL(<fs_bwkey2>).
      READ TABLE lt_bwkey INTO DATA(ls_bwkey)
        WITH KEY plant = <fs_bwkey2>-low.
      IF sy-subrc = 0.
        APPEND VALUE #( sign   = 'I'
                        option = 'EQ'
                        low    = ls_bwkey-bwkey ) TO gr_bwkey2.
      ENDIF.
    ENDLOOP.
  ENDIF.
*Fine modifiche DDEBATTISTA 10/06/2026

  REFRESH: gt_output_fin, gt_output.
* Inizio modifiche pwc - 12/06/2026
* Originale r1
*  IF gv_zctyp = '90' AND
*      gv_zvers = '90'.
*
*    gv_mod = 'COST'.
*  ELSE.
*    gv_mod = 'MAT'.
*  ENDIF.
  IF  gv_zvers = '90'.

    gv_mod = 'COST'.
  ELSE.
    gv_mod = 'MAT'.
  ENDIF.
* fine modifiche pwc - 12/06/2026
  IF rb_full IS NOT INITIAL.
    rb_csv = abap_true.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_sel_gfx
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_sel_gfx .

  LOOP AT SCREEN.

    IF
*       screen-name = 'P_BUKRS' OR
       screen-name = 'S_BWKEY-LOW' OR
       screen-name = 'P_VERTYP' OR
       screen-name = 'P_BUDAT'.

      screen-required = 2.
      MODIFY SCREEN.
    ENDIF.


    IF screen-group1 = 'DTA'.
      IF screen-name CS 'S_DATAB' OR screen-name CS 'S_ERDAT'.
        CASE abap_true.
          WHEN rb_full OR rb_nsku OR rb_repr.
            screen-active = '0'.
          WHEN rb_delta.
*            IF screen-name CS 'S_DATAB'.
*              screen-required = 2.
*            ENDIF.
            screen-active = '1'.
        ENDCASE.
      ELSEIF rb_delta IS NOT INITIAL.
        screen-required = 2.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.

    IF screen-name CS 'RB_CSV' OR screen-name CS 'RB_SPOOL'.
      IF rb_full IS NOT INITIAL.
        screen-active = '0'.
      ELSE.
        screen-active = '1'.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.

  ENDLOOP.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_bapi
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_bapi .

  DATA: li_return         TYPE STANDARD TABLE OF bapiret2,
        ls_pricedate      TYPE bapi_matval_pricedate,
        li_prices         TYPE STANDARD TABLE OF bapi_matval_prices,
        ls_headdata       TYPE bapie1mathead,
        li_valuationdata  TYPE STANDARD TABLE OF bapie1mbewrt,
        li_valuationdatax TYPE STANDARD TABLE OF bapie1mbewrtx,
        ls_return1        TYPE bapireturn1.

  CONSTANTS: lc_zfng TYPE mtart VALUE 'ZFNG',
             lc_zraw TYPE mtart VALUE 'ZRAW'.

  go_alv->get_selected_rows( IMPORTING et_index_rows = DATA(li_index_rows)
                                       et_row_no     = DATA(li_row_no) ).

  IF lines( li_row_no ) <> 0 .

    LOOP AT li_row_no
      INTO DATA(ls_check_process).

      READ TABLE gt_output
        ASSIGNING FIELD-SYMBOL(<lfs_alv_sel>)
        INDEX ls_check_process-row_id.
      IF sy-subrc IS INITIAL.

        " --- FMANCOSU - Begin 04.01.2023 10:27:36


* Originale r1
*          IF gv_zvers = '90' AND
*           gv_zctyp = '90'.
*          PERFORM f_matvalpricechange CHANGING <lfs_alv_sel>
*                                               <lfs_alv_sel>-bwkey. " --- FMANCOSU - Insert 30.01.2023 18:35:46
*
*        ELSEIF gv_zvers = '91' AND
*               gv_zctyp = '91'.
*
*          PERFORM f_mterialmaintaindatart CHANGING <lfs_alv_sel>
*                                                   <lfs_alv_sel>-bwkey. " --- FMANCOSU - Insert 30.01.2023 18:35:48

        IF gv_zvers = '90'.

          PERFORM f_matvalpricechange CHANGING <lfs_alv_sel>
                                               <lfs_alv_sel>-bwkey. " --- FMANCOSU - Insert 30.01.2023 18:35:46

        ELSEIF gv_zvers = '91' AND
               gv_zctyp = '91'.

          PERFORM f_mterialmaintaindatart CHANGING <lfs_alv_sel>
                                                   <lfs_alv_sel>-bwkey. " --- FMANCOSU - Insert 30.01.2023 18:35:48

*        ELSEIF gv_zvers = 'CME' AND
*               gv_zctyp = 'CME'.
*
*          ls_headdata-function = '004'.
*          ls_headdata-material_long = <lfs_alv_sel>-matnr.
*          ls_headdata-basic_view = abap_on.
*          ls_headdata-no_change_doc = abap_on.
*
*          APPEND VALUE #( function = '004'
**                          val_area = p_bwkey duplicare chiamata bapi o mapping
*                          material_long = <lfs_alv_sel>-matnr
*                          tax_cml_un = 1000
*                          taxprice_1 = <lfs_alv_sel>-stdcostl ) TO li_valuationdata.
*
*          APPEND VALUE #( function = '004'
**                          val_area = p_bwkey
*                          material_long = <lfs_alv_sel>-matnr
*                          tax_cml_un = abap_on
*                          taxprice_1 = abap_on ) TO li_valuationdatax.
*
*          CALL FUNCTION 'BAPI_MATERIAL_MAINTAINDATA_RT'
*            EXPORTING
*              headdata       = ls_headdata
*            IMPORTING
*              return         = ls_return1
*            TABLES
*              valuationdata  = li_valuationdata
*              valuationdatax = li_valuationdatax.
*
*          <lfs_alv_sel>-result = ls_return1-message.
*
*          CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*            EXPORTING
*              wait = 'X'.
*
*          FREE: li_valuationdata,
*                li_valuationdatax.
*
*          CLEAR: ls_return1,
*                 ls_headdata.
        ENDIF.
        " --- FMANCOSU - End 04.01.2023 10:27:36
      ENDIF.
    ENDLOOP.

    " --- FMANCOSU - Begin 30.01.2023 10:34:19
    IF gv_error IS INITIAL.

      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        EXPORTING
          wait = 'X'.
    ELSE.

      CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    ENDIF.
    " --- FMANCOSU - End 30.01.2023 10:34:19
  ELSE.

    MESSAGE s208(00)
      WITH TEXT-e04
      DISPLAY LIKE 'E'.

    LEAVE SCREEN.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_f4_vertyp
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_f4_vertyp .

  DATA li_return_tab TYPE STANDARD TABLE OF ddshretval.

  IF p_vertyp IS INITIAL.

    SELECT zctyp1,
           zvers,
           zctyp,
           txt50_zctyp
    FROM ztfi_fin002zctyp
   WHERE spras = @sy-langu
    INTO TABLE @DATA(li_ztfi_fin002zctyp).
  ELSE.

    SELECT zctyp1,
           zvers,
           zctyp,
           txt50_zctyp
      FROM ztfi_fin002zctyp
     WHERE zctyp1 = @p_vertyp
       AND spras = @sy-langu
      INTO TABLE @li_ztfi_fin002zctyp.
  ENDIF.

  SORT li_ztfi_fin002zctyp BY zctyp1.

  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield        = 'ZCTYP1'
      dynpprog        = sy-repid
      dynpnr          = sy-dynnr
      value_org       = 'S'
    TABLES
      value_tab       = li_ztfi_fin002zctyp
      return_tab      = li_return_tab
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.
  IF sy-subrc IS INITIAL.

    READ TABLE li_return_tab
      ASSIGNING FIELD-SYMBOL(<lfs_return_tab>)
      INDEX 1.
    IF sy-subrc IS INITIAL.

      p_vertyp = <lfs_return_tab>-fieldval.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_creazione_excel
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_creazione_excel .

  DATA lv_xls_file TYPE string.
  FIELD-SYMBOLS: <fs_data> TYPE ANY TABLE.

  DATA: lv_time   TYPE timestamp,
        lv_time_c TYPE c LENGTH 14.

  DATA: lc_cx_salv_msg      TYPE REF TO cx_salv_msg.

**** FILE CSV
  DATA: i_tab_sap_data TYPE truxs_t_text_data,
        ls_sap_data    TYPE LINE OF truxs_t_text_data.

  DATA: lv_char   TYPE c LENGTH 15,
        lv_char2  TYPE c LENGTH 15,
        lv_char3  TYPE c LENGTH 15,
        lv_char4  TYPE c LENGTH 15,
        lv_char5  TYPE c LENGTH 15,
        lv_char6  TYPE c LENGTH 15,
        lv_char7  TYPE c LENGTH 15,
        lv_char8  TYPE c LENGTH 20,
        lv_char9  TYPE c LENGTH 20,
        lv_char10 TYPE c LENGTH 20,
        lv_meins  TYPE c LENGTH 2,
        lv_meins2 TYPE c LENGTH 2.


  REFRESH gt_output.
  FREE gt_output.

  DELETE gt_output_fin WHERE zresult IS INITIAL.
  CHECK gt_output_fin[] IS NOT INITIAL.

  CHECK rb_csv IS NOT INITIAL.

  IF    p_file IS INITIAL.

    GET TIME STAMP FIELD lv_time.
    lv_time_c = lv_time.

    CONCATENATE gv_zfi_fin002_path
                  lv_time_c
*                lv_count
*                <fs_mara_gen>-matkl
                  '.CSV'
                  INTO p_file
                  SEPARATED BY '_'.
  ENDIF.

*  REFRESH i_tab_sap_data.
*  CALL FUNCTION 'SAP_CONVERT_TO_CSV_FORMAT'
*    EXPORTING
*      i_field_seperator    = ';'
*      i_line_header        = 'X'
**     I_FILENAME           =
**     I_APPL_KEEP          = ' '
*    TABLES
*      i_tab_sap_data       = gt_output_fin
*    CHANGING
*      i_tab_converted_data = i_tab_sap_data
*    EXCEPTIONS
*      conversion_failed    = 1
*      OTHERS               = 2.
*  IF sy-subrc <> 0.
** Implement suitable error handling here
*  ENDIF.
  GET REFERENCE OF gt_output_fin INTO DATA(lo_data_ref).
  ASSIGN lo_data_ref->* TO <fs_data>.

  TRY.
      cl_salv_table=>factory(
        IMPORTING r_salv_table = DATA(lo_table)
        CHANGING  t_table      = <fs_data> ).

      DATA(lt_fcat) =
        cl_salv_controller_metadata=>get_lvc_fieldcatalog(
          r_columns      = lo_table->get_columns( )
          r_aggregations = lo_table->get_aggregations( ) ).
    CATCH cx_salv_msg INTO lc_cx_salv_msg.
  ENDTRY.

  CLEAR ls_sap_data.
  LOOP AT lt_fcat ASSIGNING FIELD-SYMBOL(<fs_fcat>).

    AT FIRST.
      ls_sap_data = <fs_fcat>-reptext.
      CONTINUE.
    ENDAT.

    AT LAST.
      CONCATENATE ls_sap_data ';' <fs_fcat>-reptext ';' INTO ls_sap_data.
      CONTINUE.
    ENDAT.
    CONCATENATE ls_sap_data <fs_fcat>-reptext INTO ls_sap_data SEPARATED BY ';'.
  ENDLOOP.


  lv_xls_file = p_file.

  OPEN DATASET lv_xls_file FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.

  IF sy-subrc IS INITIAL.
    TRANSFER ls_sap_data TO lv_xls_file.
    CLEAR ls_sap_data.
    LOOP AT gt_output_fin INTO DATA(ls_out).

      lv_char  = ls_out-stprs.
      lv_char2 = ls_out-bwprs.
      lv_char3 = ls_out-bwprh.
      lv_char4 = ls_out-peinh.
      lv_char5 = ls_out-bwpei.
      lv_char6 = ls_out-stdcostl.
      lv_char7 = ls_out-stcdost_peinh.
      lv_char8 = ls_out-stprs_perc.
      lv_char9 = ls_out-bwprs_perc.
      lv_char10 = ls_out-bwprh_perc.

      CLEAR lv_meins.
      CALL FUNCTION 'CONVERSION_EXIT_CUNIT_OUTPUT'
        EXPORTING
          input          = ls_out-meins
*         LANGUAGE       = SY-LANGU
        IMPORTING
*         LONG_TEXT      =
          output         = lv_meins
*         SHORT_TEXT     =
        EXCEPTIONS
          unit_not_found = 1
          OTHERS         = 2.
      IF sy-subrc <> 0.
* Implement suitable error handling here
      ENDIF.

      CLEAR lv_meins2.
      CALL FUNCTION 'CONVERSION_EXIT_CUNIT_OUTPUT'
        EXPORTING
          input          = ls_out-stcdost_meins
*         LANGUAGE       = SY-LANGU
        IMPORTING
*         LONG_TEXT      =
          output         = lv_meins2
*         SHORT_TEXT     =
        EXCEPTIONS
          unit_not_found = 1
          OTHERS         = 2.
      IF sy-subrc <> 0.
* Implement suitable error handling here
      ENDIF.

      CONCATENATE ls_out-satnr
                  ls_out-bwkey
                  ls_out-mtart
                  ls_out-matkl
                  ls_out-matnr
                  ls_out-zzmodel
                  ls_out-zzparte
                  ls_out-color
                  ls_out-size1
                  ls_out-fsh_sesaon
                  ls_out-fsh_sesaon_year
                  lv_char            "ls_out-stprs
                  lv_char2           "ls_out-bwprs
                  lv_char3           "ls_out-bwprh
                  lv_char4           "ls_out-peinh
                  lv_char5           "ls_out-bwpei
                  lv_meins           "ls_out-meins
                  ls_out-stcdost_bwkey
                  ls_out-zvers
                  ls_out-zctyp
                  ls_out-ztfi_model
                  ls_out-ztfi_parte
                  ls_out-ztfi_color
                  ls_out-ztfi_size1
                  ls_out-ztfi_size2
                  ls_out-ztfi_saiso
                  ls_out-ztfi_saisj
                  lv_char6           "ls_out-stdcostl
                  lv_char7           "ls_out-stcdost_peinh
                  lv_meins2           "ls_out-stcdost_meins
                  lv_char8            "ls_out-stprs_perc
                  lv_char9            "ls_out-bwprs_perc
                  lv_char10           "ls_out-bwprh_perc
                  ls_out-zresult
      INTO  ls_sap_data SEPARATED BY ';'.
      CONDENSE ls_sap_data.

      TRANSFER ls_sap_data TO lv_xls_file.
      CLEAR ls_sap_data.
    ENDLOOP.
*    LOOP AT i_tab_sap_data INTO DATA(ls_itab).
*      TRANSFER ls_itab TO lv_xls_file.
*    ENDLOOP.
    CLOSE DATASET lv_xls_file.
  ENDIF.

*  GET REFERENCE OF gt_output_fin INTO DATA(lo_data_ref).


*  ASSIGN lo_data_ref->* TO <fs_data>.

*  TRY.
*      cl_salv_table=>factory(
*        IMPORTING r_salv_table = DATA(lo_table)
*        CHANGING  t_table      = <fs_data> ).
*
*      DATA(lt_fcat) =
*        cl_salv_controller_metadata=>get_lvc_fieldcatalog(
*          r_columns      = lo_table->get_columns( )
*          r_aggregations = lo_table->get_aggregations( ) ).
*
*      DATA(lo_result) =
*        cl_salv_ex_util=>factory_result_data_table(
*          r_data         = lo_data_ref
*          t_fieldcatalog = lt_fcat ).

*      cl_salv_bs_tt_util=>if_salv_bs_tt_util~transform(
*        EXPORTING
*          xml_type      = if_salv_bs_xml=>c_type_xlsx
*          xml_version   = cl_salv_bs_a_xml_base=>get_version( )
*          r_result_data = lo_result
*          xml_flavour   = if_salv_bs_c_tt=>c_tt_xml_flavour_export
*          gui_type      = if_salv_bs_xml=>c_gui_type_gui
*        IMPORTING
*          xml           = DATA(lv_xstring) ).
*    CATCH cx_root.

*      CLEAR lv_xstring.
*  ENDTRY.




*  CONCATENATE gv_zfi_fin002_path
*              sy-datum
*              '_'
*              sy-uzeit
*              '.xlsx'
*              INTO lv_xls_file.
*  lv_xls_file = p_file.
*
*  OPEN DATASET lv_xls_file FOR OUTPUT IN BINARY MODE.
*
*  IF sy-subrc IS INITIAL.
*    TRANSFER lv_xstring TO lv_xls_file.
*
*    CLOSE DATASET lv_xls_file.
*  ENDIF.

  WRITE: 'file: ',  lv_xls_file.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_matvalpricechange
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- <LFS_ALV_SEL>
*&---------------------------------------------------------------------*
FORM f_matvalpricechange  CHANGING p_data LIKE gs_output
                                   p_bwkey TYPE bapi_matval_key-val_area.

  DATA: li_return    TYPE STANDARD TABLE OF bapiret2,
        ls_pricedate TYPE bapi_matval_pricedate,
        li_prices    TYPE STANDARD TABLE OF bapi_matval_prices,
        ls_headdata  TYPE bapie1mathead.

  ls_pricedate-fisc_year = p_budat+0(4).
  ls_pricedate-fisc_period = p_budat+4(2).
  ls_pricedate-price_date = p_budat.

  APPEND VALUE #( curr_type = '30'
                  price = p_data-stdcostl
                  currency = 'EUR'
                  price_unit = 1000 ) TO li_prices.
*                  price_unit = p_data-peinh ) TO li_prices."pwc - 2026

  APPEND VALUE #( curr_type = '10'
                  price = p_data-stdcostl
                  currency = 'EUR'
                  price_unit = 1000 ) TO li_prices.
*                  price_unit = p_data-peinh ) TO li_prices."pwc - 2026


  CALL FUNCTION 'BAPI_MATVAL_PRICE_CHANGE'
    EXPORTING
      valuationarea = p_bwkey
      valuationtype = ''
      pricedate     = ls_pricedate
      material_long = p_data-matnr
    TABLES
      prices        = li_prices
      return        = li_return.

  LOOP AT li_return
    INTO DATA(ls_return)
    WHERE type CA 'AEX'.                                 "#EC CI_STDSEQ

    EXIT.
  ENDLOOP.
  IF sy-subrc IS INITIAL .

    p_data-zresult = ls_return-message.

*    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'. " --- FMANCOSU - Insert 30.01.2023 10:27:44

    gv_error = abap_on. " --- FMANCOSU - Insert 30.01.2023 10:28:23
  ELSE.

    READ TABLE li_return                                 "#EC CI_STDSEQ
      WITH KEY type = 'S'
      INTO ls_return.
    IF sy-subrc IS INITIAL.

      p_data-zresult = ls_return-message.
    ELSE.

      p_data-zresult = 'Ok'.
    ENDIF.

    " --- FMANCOSU - Begin 30.01.2023 10:27:51
*    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*      EXPORTING
*        wait = 'X'.
    " --- FMANCOSU - End 30.01.2023 10:27:51
  ENDIF.

  FREE: li_return,
        li_prices.
  CLEAR ls_pricedate.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_mterialmaintaindatart
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      <-- <LFS_ALV_SEL>
*&      <-- <LFS_BWKEY>_LOW
*&---------------------------------------------------------------------*
FORM f_mterialmaintaindatart  CHANGING p_data LIKE gs_output
                                       p_bwkey TYPE bapie1mbewrt-val_area.

  DATA: ls_headdata       TYPE bapie1mathead,
        li_valuationdata  TYPE STANDARD TABLE OF bapie1mbewrt,
        li_valuationdatax TYPE STANDARD TABLE OF bapie1mbewrtx,
        ls_return1        TYPE bapireturn1.

  ls_headdata-function = '004'.
  ls_headdata-material_long = p_data-matnr.
  ls_headdata-basic_view = abap_on.
  ls_headdata-no_change_doc = abap_on.
  ls_headdata-no_appl_log = abap_on. " --- FMANCOSU - Insert 30.01.2023 10:50:28

  APPEND VALUE #( function = '004'
                  val_area = p_bwkey
                  material_long = p_data-matnr
                  tax_cml_un = 1000
                  commprice1 = p_data-stdcostl ) TO li_valuationdata.

  APPEND VALUE #( function = '004'
                  val_area = p_bwkey
                  material_long = p_data-matnr
                  tax_cml_un = abap_on
                  commprice1 = abap_on ) TO li_valuationdatax.

  CALL FUNCTION 'BAPI_MATERIAL_MAINTAINDATA_RT'
    EXPORTING
      headdata       = ls_headdata
    IMPORTING
      return         = ls_return1
    TABLES
      valuationdata  = li_valuationdata
      valuationdatax = li_valuationdatax.

  p_data-zresult = ls_return1-message.

  " --- FMANCOSU - Begin 30.01.2023 10:32:05
*  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*    EXPORTING
*      wait = 'X'.

  IF ls_return1-type CA 'AEX'.

    gv_error = abap_on.
  ENDIF.
  " --- FMANCOSU - End 30.01.2023 10:32:05

  FREE: li_valuationdata,
        li_valuationdatax.

  CLEAR: ls_return1,
         ls_headdata.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_select_job
*&---------------------------------------------------------------------*
FORM f_select_job .

  DATA: lv_count  TYPE n LENGTH 5,
        lv_time   TYPE timestamp,
        lv_time_c TYPE c LENGTH 14.

  DATA: lv_name          TYPE tbtcjob-jobname,
        lv_jobcount      TYPE tbtcjob-jobcount,
        lv_status        TYPE tbtcjob-status,
        lv_pred_jobcount LIKE  tbtcjob-jobcount,
        lv_pred_jobname  LIKE  tbtcjob-jobname,
        lv_event_id      LIKE  tbtcjob-eventid,
        lv_strtimmed     LIKE  btch0000-char1.

  DATA: lr_matkl TYPE RANGE OF mara-matkl,
        ls_matkl LIKE LINE OF lr_matkl.

  DATA: lv_xls_file TYPE string,
        lv_xstring  TYPE string.

  DATA: lv_debug  TYPE c.
  DATA: lv_countf TYPE p.

**** FILE CSV
  DATA: i_tab_sap_data TYPE truxs_t_text_data,
        ls_sap_data    TYPE LINE OF truxs_t_text_data.

  DATA: BEGIN OF ls_job,
          name     TYPE tbtcjob-jobname,
          jobcount TYPE tbtcjob-jobcount,
          status   TYPE tbtcjob-status,
          file     TYPE fileextern,
        END OF ls_job.
  DATA: lt_job LIKE STANDARD TABLE OF ls_job.





  GET TIME STAMP FIELD lv_time.
  lv_time_c = lv_time.


  SELECT mara~satnr,
         mara~matnr,
         mara~mtart,
         mara~matkl,
         mara~attyp,
         fsh_seasons_mat~fsh_season,
         fsh_seasons_mat~fsh_season_year
    FROM mara
       LEFT JOIN fsh_seasons_mat
      ON fsh_seasons_mat~matnr = mara~satnr
   INNER JOIN mbew
      ON mbew~matnr = mara~matnr
    WHERE mara~matnr IN @s_matnr
      AND mara~mtart IN @s_mtart
      AND mara~matkl IN @s_matkl
*      AND mara~attyp NE @gc_02
      AND mara~lvorm EQ @space
      AND fsh_seasons_mat~fsh_season IN @s_seas
      AND fsh_seasons_mat~fsh_season_year IN @s_year
      AND mbew~bwkey IN @s_bwkey
      AND mbew~bklas IN @s_bklas
     INTO TABLE @DATA(lt_mara_gen).
  IF sy-subrc IS INITIAL.
    SORT lt_mara_gen BY matkl.
    DELETE ADJACENT DUPLICATES FROM lt_mara_gen COMPARING matkl.

    LOOP AT lt_mara_gen ASSIGNING FIELD-SYMBOL(<fs_mara_gen>).
      IF <fs_mara_gen>-satnr IS INITIAL.
        <fs_mara_gen>-satnr = <fs_mara_gen>-matnr.
      ENDIF.

    ENDLOOP.



  ELSE.
    MESSAGE s208(00) DISPLAY LIKE 'E' WITH 'Nessun data estratto'(001).
    STOP.
  ENDIF.

  MESSAGE s208(00) WITH 'Fine Estrazione dati'(003).

  CLEAR: lv_count.
  REFRESH lt_job.
  LOOP AT lt_mara_gen ASSIGNING <fs_mara_gen>.

    REFRESH lr_matkl.
    ls_matkl-sign = 'I'.
    ls_matkl-option = 'EQ'.
    ls_matkl-low = <fs_mara_gen>-matkl.
    APPEND ls_matkl TO lr_matkl.

    ADD 1 TO lv_count.

    CONCATENATE gv_zfi_fin002_path
                lv_time_c
                lv_count
                <fs_mara_gen>-matkl
                '.CSV'
                INTO p_file
                SEPARATED BY '_'.

    CONCATENATE 'ZFIN002' lv_time_c lv_count <fs_mara_gen>-matkl
    INTO lv_name SEPARATED BY '_'.

    IF lv_debug IS NOT INITIAL.

      SUBMIT zco_update_standard_cost_mass
              WITH p_budat EQ p_budat
              WITH p_file EQ  p_file
              WITH p_mail EQ p_mail
              WITH p_maxart EQ p_maxart
              WITH p_maxt EQ p_maxt
              WITH p_paral EQ abap_true
              WITH p_svgrp EQ p_svgrp
              WITH p_test EQ p_test
              WITH p_tmatgr EQ p_tmatgr
              WITH p_vertyp EQ p_vertyp
              WITH rb_csv EQ rb_csv
              WITH rb_delta EQ rb_delta
              WITH rb_full EQ rb_full
              WITH rb_nsku EQ rb_nsku
              WITH rb_repr EQ rb_repr
              WITH rb_spool EQ rb_spool
              WITH s_bklas IN s_bklas
              WITH s_bwkey IN s_bwkey
              WITH s_datab IN s_datab
              WITH s_matkl IN lr_matkl
              WITH s_matnr IN s_matnr
              WITH s_mtart IN s_mtart
              WITH s_seas IN s_seas
              WITH s_seas1 IN s_seas1
              WITH s_year IN s_year
              WITH s_year1 IN s_year1.


    ELSE.


      CALL FUNCTION 'JOB_OPEN'
        EXPORTING
          jobname          = lv_name
        IMPORTING
          jobcount         = lv_jobcount
        EXCEPTIONS
          cant_create_job  = 1
          invalid_job_data = 2
          jobname_missing  = 3
          OTHERS           = 4.
      IF sy-subrc = 0.

        ls_job-file = p_file.
        ls_job-jobcount = lv_jobcount.
        ls_job-name = lv_name.

        SUBMIT zco_update_standard_cost_mass
              WITH p_budat EQ p_budat
              WITH p_file EQ  p_file
              WITH p_mail EQ p_mail
              WITH p_maxart EQ p_maxart
              WITH p_maxt EQ p_maxt
              WITH p_paral EQ abap_true
              WITH p_svgrp EQ p_svgrp
              WITH p_test EQ p_test
              WITH p_tmatgr EQ p_tmatgr
              WITH p_vertyp EQ p_vertyp
              WITH rb_csv EQ rb_csv
              WITH rb_delta EQ rb_delta
              WITH rb_full EQ rb_full
              WITH rb_nsku EQ rb_nsku
              WITH rb_repr EQ rb_repr
              WITH rb_spool EQ rb_spool
              WITH s_bklas IN s_bklas
              WITH s_bwkey IN s_bwkey
              WITH s_datab IN s_datab
              WITH s_matkl IN lr_matkl
              WITH s_matnr IN s_matnr
              WITH s_mtart IN s_mtart
              WITH s_seas IN s_seas
              WITH s_seas1 IN s_seas1
              WITH s_year IN s_year
              WITH s_year1 IN s_year1
        VIA JOB lv_name NUMBER lv_jobcount
       AND RETURN.



        IF lv_count <= p_tmatgr.

          CLEAR: lv_pred_jobcount, lv_pred_jobname, lv_event_id.
          lv_strtimmed = abap_true.

        ELSE.

          DATA(lv_cout_tmp) =  lv_count - p_tmatgr.
          READ TABLE lt_job INTO DATA(ls_job_tmp) INDEX lv_cout_tmp.
          IF sy-subrc IS INITIAL.
            lv_pred_jobcount = ls_job_tmp-jobcount.
            lv_pred_jobname = ls_job_tmp-name.
*            lv_event_id = 'SAP_END_OF_JOB'.
            CLEAR lv_strtimmed.
          ENDIF.

        ENDIF.
        CALL FUNCTION 'JOB_CLOSE'
          EXPORTING
            jobcount             = lv_jobcount
            jobname              = lv_name
*           event_id             = lv_event_id
            strtimmed            = lv_strtimmed
*           predjob_checkstat    = 'X'
            pred_jobcount        = lv_pred_jobcount
            pred_jobname         = lv_pred_jobname
          EXCEPTIONS
            cant_start_immediate = 1
            invalid_startdate    = 2
            jobname_missing      = 3
            job_close_failed     = 4
            job_nosteps          = 5
            job_notex            = 6
            lock_failed          = 7
            OTHERS               = 8.
        IF sy-subrc IS INITIAL.

          APPEND ls_job TO lt_job.
          CLEAR ls_job.

        ENDIF.
      ENDIF.
    ENDIF.

  ENDLOOP.

  MESSAGE s398(00) WITH 'JOB creati:'(007) lv_count.

  MESSAGE s208(00) WITH 'Attesa JOB'(004).

  REFRESH lt_mara_gen.
  FREE lt_mara_gen.
  LOOP AT lt_job ASSIGNING FIELD-SYMBOL(<fs_job>).

    DO.
      CALL FUNCTION 'BP_JOB_STATUS_GET'
        EXPORTING
          jobcount                   = <fs_job>-jobcount
          jobname                    = <fs_job>-name
        IMPORTING
          status                     = lv_status
        EXCEPTIONS
          job_doesnt_exist           = 1
          unknown_error              = 2
          parent_child_inconsistency = 3
          OTHERS                     = 4.
      IF sy-subrc <> 0.
      ENDIF.

* exit from ACRT elaboration
      IF lv_status = 'A' OR lv_status = 'F' OR lv_status = 'Z' OR lv_status = 'X'.
        <fs_job>-status = lv_status.
        EXIT.
      ELSE.
        WAIT UP TO 1 SECONDS.
      ENDIF.
    ENDDO.

  ENDLOOP.



  CONCATENATE gv_zfi_fin002_path
              sy-datum
              '_'
              sy-uzeit
              '.CSV'
              INTO lv_xls_file.

  IF rb_csv IS NOT INITIAL.
    MESSAGE s208(00) WITH 'Scrittura File'(005).
    OPEN DATASET lv_xls_file FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.

    IF sy-subrc IS INITIAL.

      LOOP AT lt_job ASSIGNING <fs_job>.
        DATA(lv_first) = sy-tabix.
        CLEAR lv_countf.

        OPEN DATASET <fs_job>-file FOR INPUT IN TEXT MODE ENCODING DEFAULT .
        IF sy-subrc IS INITIAL.
          DO.
            CLEAR lv_xstring.
            READ DATASET <fs_job>-file INTO lv_xstring.
            IF sy-subrc IS INITIAL.
              ADD 1 TO lv_countf.
              IF lv_first = lv_countf.
                TRANSFER lv_xstring TO lv_xls_file.
              ELSEIF lv_countf > 1.
                TRANSFER lv_xstring TO lv_xls_file.
              ENDIF.
            ELSE.
              EXIT.
            ENDIF.
          ENDDO.
          CLOSE DATASET <fs_job>-file.
        ENDIF.
      ENDLOOP.
      CLOSE DATASET lv_xls_file.

    ENDIF.

    WRITE: 'file: ',  lv_xls_file.
  ELSE.
*    MESSAGE s208(00) WITH 'Scrittura spool'(006).
*    REFRESH: gt_output_fin, i_tab_sap_data.
*    LOOP AT lt_job ASSIGNING <fs_job>.
*
*      CLEAR lv_countf.
*
*      OPEN DATASET <fs_job>-file FOR INPUT IN TEXT MODE ENCODING DEFAULT .
*      IF sy-subrc IS INITIAL.
*        DO.
*          CLEAR lv_xstring.
*          READ DATASET <fs_job>-file INTO lv_xstring.
*          IF sy-subrc IS INITIAL.
*            ADD 1 TO lv_countf.
*            IF lv_countf > 1.
*              MOVE lv_xstring TO ls_sap_data.
*              APPEND ls_sap_data TO i_tab_sap_data .
*            ENDIF.
*          ELSE.
*            EXIT.
*          ENDIF.
*        ENDDO.
*        CLOSE DATASET <fs_job>-file.
*      ENDIF.
*    ENDLOOP.
*
*    IF i_tab_sap_data[] IS NOT INITIAL.
*
*      CALL FUNCTION 'TEXT_CONVERT_CSV_TO_SAP'
*        EXPORTING
*          i_field_seperator    = ';'
**         i_line_header        = 'X'
*          i_tab_raw_data       = i_tab_sap_data
**         I_FILENAME           =
*        TABLES
*          i_tab_converted_data = gt_output_fin
*        EXCEPTIONS
*          conversion_failed    = 1
*          OTHERS               = 2.
*      IF sy-subrc <> 0.
** Implement suitable error handling here
*      ENDIF.
*
*
*
*    ENDIF.

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_parallel
*&---------------------------------------------------------------------*
FORM f_parallel .

  DATA: li_num_generics TYPE i.
  DATA: lt_out LIKE gt_output.
  DATA: lv_mess(255)    TYPE c.


  SORT gt_output BY satnr.
  LOOP AT gt_output ASSIGNING FIELD-SYMBOL(<fs_output>).

    APPEND <fs_output> TO lt_out.

    AT END OF satnr.
      ADD 1 TO li_num_generics.

      IF li_num_generics = p_maxart.

        WAIT UNTIL gv_run_tasks < p_maxt.
        ADD 1 TO gv_nam_task.

        DO.

          CALL FUNCTION 'ZCO_FIN002_UPDATE_STANDARD_COS'
            STARTING NEW TASK gv_nam_task
            DESTINATION IN GROUP p_svgrp
            PERFORMING process_return_other ON END OF TASK
            EXPORTING
              i_mod                 = gv_mod
              i_budat               = p_budat
              i_test                = p_test
            TABLES
              i_output              = lt_out
            EXCEPTIONS
              resource_failure      = 1
              communication_failure = 2 MESSAGE lv_mess
              system_failure        = 3 MESSAGE lv_mess
              not_found             = 4
              OTHERS                = 99.
          CASE sy-subrc.

            WHEN 0 .
              gv_run_tasks = gv_run_tasks + 1.
              MESSAGE s745(wm) WITH gv_nam_task li_num_generics.
              CLEAR lv_mess.
              EXIT.

            WHEN 1.
              WAIT UP TO 1 SECONDS.
            WHEN 2 OR 3.
              MESSAGE s743(wm) WITH gv_nam_task li_num_generics.
            WHEN OTHERS.
          ENDCASE.
        ENDDO.
        REFRESH lt_out.
        CLEAR li_num_generics.
      ENDIF.

    ENDAT.
  ENDLOOP.

  IF lt_out[] IS NOT INITIAL.

    WAIT UNTIL gv_run_tasks < p_maxt.
    ADD 1 TO gv_nam_task.

    DO.

      CALL FUNCTION 'ZCO_FIN002_UPDATE_STANDARD_COS'
        STARTING NEW TASK gv_nam_task
        DESTINATION IN GROUP p_svgrp
        PERFORMING process_return_other ON END OF TASK
        EXPORTING
          i_mod                 = gv_mod
          i_budat               = p_budat
          i_test                = p_test
        TABLES
          i_output              = lt_out
        EXCEPTIONS
          resource_failure      = 1
          communication_failure = 2 MESSAGE lv_mess
          system_failure        = 3 MESSAGE lv_mess
          not_found             = 4
          OTHERS                = 99.
      CASE sy-subrc.

        WHEN 0 .
          gv_run_tasks = gv_run_tasks + 1.
          MESSAGE s745(wm) WITH gv_nam_task li_num_generics.
          CLEAR lv_mess.
          EXIT.

        WHEN 1.
          WAIT UP TO 1 SECONDS.
        WHEN 2 OR 3.
          MESSAGE s743(wm) WITH gv_nam_task li_num_generics.
        WHEN OTHERS.
      ENDCASE.
    ENDDO.
    REFRESH lt_out.

  ENDIF.

  WAIT UNTIL gv_run_tasks IS INITIAL.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_file
*&---------------------------------------------------------------------*
FORM f_file .

  IF NOT gt_output_fin[] IS INITIAL.
    PERFORM f_creazione_excel.
  ELSE.

    MESSAGE s208(00) WITH TEXT-e01
    DISPLAY LIKE 'E'.
    STOP.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form process_return_other
*&---------------------------------------------------------------------*
FORM process_return_other  USING taskname TYPE  clike.

  DATA: lt_out LIKE gt_output.

  gv_run_tasks = gv_run_tasks - 1.

  RECEIVE RESULTS FROM FUNCTION  'ZCO_FIN002_UPDATE_STANDARD_COS'
        TABLES
          i_output              = lt_out
 EXCEPTIONS
    resource_failure      = 1
    communication_failure = 2
    system_failure        = 3
    not_found             = 4.

  APPEND LINES OF lt_out TO gt_output_fin.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_select_nsku
*&---------------------------------------------------------------------*
FORM f_select_nsku .

  IF gv_mod = 'COST'.  "90/90

    SELECT mara~satnr,
           mbew~matnr,
           mbew~bwkey,
           mbew~stprs,
           mbew~bwprs,
           mbew~bwprh,
           mara~zzmodel,
           mara~zzparte,
           mara~color,
           mara~size1,
           mara~saiso,
           mara~saisj,
           mara~meins,
           mara~mtart,
           mara~matkl,
           mbew~peinh,
           mbew~bwpei
      FROM mbew
     INNER JOIN mara
        ON mbew~matnr = mara~matnr
     WHERE mbew~bwkey IN @s_bwkey
       AND mara~mtart IN @s_mtart
       AND mbew~matnr IN @s_matnr
       AND mara~matkl IN @s_matkl
       AND mbew~bklas IN @s_bklas
       AND mara~lvorm EQ @space
       AND mbew~stprs EQ @space
      INTO TABLE @gi_mara.


  ELSE.   "91/91

    SELECT mara~satnr,
           mbew~matnr,
           mbew~bwkey,
           mbew~stprs,
           mbew~bwprs,
           mbew~bwprh,
           mara~zzmodel,
           mara~zzparte,
           mara~color,
           mara~size1,
           mara~saiso,
           mara~saisj,
           mara~meins,
           mara~mtart,
           mara~matkl,
           mbew~peinh,
           mbew~bwpei
      FROM mbew
     INNER JOIN mara
        ON mbew~matnr = mara~matnr
     WHERE mbew~bwkey IN @s_bwkey
       AND mara~mtart IN @s_mtart
       AND mbew~matnr IN @s_matnr
       AND mara~matkl IN @s_matkl
       AND mbew~bklas IN @s_bklas
       AND mara~lvorm EQ @space
       AND mbew~bwprh EQ @space
      INTO TABLE @gi_mara.

  ENDIF.
  IF gi_mara[] IS INITIAL.

    MESSAGE s208(00) WITH TEXT-e01
      DISPLAY LIKE 'E'.
    STOP.

  ENDIF.

  SELECT *
  FROM ztfi_r1stdcost
  FOR ALL ENTRIES IN @gi_mara
 WHERE ztfi_r1stdcost~zvers = @gv_zvers
   AND ztfi_r1stdcost~zctyp = @gv_zctyp
   AND ztfi_r1stdcost~datbi = '99991231'
   AND ztfi_r1stdcost~bwkey IN @gr_bwkey2
   AND ztfi_r1stdcost~loekz = @space
   AND ztfi_r1stdcost~model = @gi_mara-zzmodel
   AND ztfi_r1stdcost~parte = @gi_mara-zzparte
   AND ztfi_r1stdcost~fsh_season IN @s_seas1
   AND ztfi_r1stdcost~fsh_season_year IN @s_year1
  INTO TABLE @gi_r1stdcost.

  SELECT *
    FROM ztfi_r1stdcost
   FOR ALL ENTRIES IN @gi_mara
   WHERE ztfi_r1stdcost~zvers = @gv_zvers
     AND ztfi_r1stdcost~zctyp = @gv_zctyp
     AND ztfi_r1stdcost~datbi = '99991231'
     AND ztfi_r1stdcost~bwkey IN @gr_bwkey2
     AND ztfi_r1stdcost~loekz = @space
     AND ztfi_r1stdcost~model = @space
     AND ztfi_r1stdcost~parte = @gi_mara-zzparte
     AND ztfi_r1stdcost~fsh_season IN @s_seas1
     AND ztfi_r1stdcost~fsh_season_year IN @s_year1
    APPENDING TABLE @gi_r1stdcost.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_elaborate
*&---------------------------------------------------------------------*
FORM f_elaborate .

  CONSTANTS: lc_zfng TYPE mtart VALUE 'ZFNG',
             lc_zraw TYPE mtart VALUE 'ZRAW',
             lc_znsh TYPE mtart VALUE 'ZNSH'. " PWC-DDB 29.06.2026 11:44:05

  SORT gi_r1stdcost BY bwkey
                      zvers
                      zctyp
                      model
                      parte
                      color
                      size1
                      size2
                      variant
                      fsh_season_year
                      fsh_season
                      waers
                      datab
                      datbi.

  DELETE ADJACENT DUPLICATES FROM gi_r1stdcost
    COMPARING bwkey
                      zvers
                      zctyp
                      model
                      parte
                      color
                      size1
                      size2
                      variant
                      fsh_season_year
                      fsh_season
                      waers
                      datab
                      datbi.

  SORT gi_r1stdcost BY model
                       parte
                       color
                       size1
                       size2
                       fsh_season
                       fsh_season_year.

  DATA(gi_r1stdcost_raw) =  gi_r1stdcost[].
  SORT gi_r1stdcost_raw BY model
                     parte
                     color
                     size1
                     size2
                     fsh_season        DESCENDING
                     fsh_season_year   DESCENDING.

  LOOP AT gi_mara
    INTO DATA(ls_mara).

    READ TABLE gi_fsh_seasons_mat
      INTO DATA(ls_fsh_sesason_mat)
      WITH KEY matnr = ls_mara-satnr "lv_matnr_read
               BINARY SEARCH.
    IF sy-subrc IS INITIAL.

      gs_output-fsh_sesaon = ls_fsh_sesason_mat-fsh_season.
      gs_output-fsh_sesaon_year = ls_fsh_sesason_mat-fsh_season_year.
    ELSE.
*      CONTINUE.
      CLEAR ls_fsh_sesason_mat.
    ENDIF.

    " --- ricerca del record corretto partendo dal più dettagliato dispobibile in base al tipo materiale ZRAW o ZFNG
     IF ls_mara-mtart = lc_zfng OR ls_mara-mtart = lc_znsh. " PWC-DDB 29.06.2026 11:44:56 aggiunto znsh

      READ TABLE gi_r1stdcost
        INTO DATA(ls_r1stdcost)
        WITH KEY model = ls_mara-zzmodel
                 parte = ls_mara-zzparte
                 color = ls_mara-color
                 size1 = ls_mara-size1
                 fsh_season = ls_fsh_sesason_mat-fsh_season
                 fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                 BINARY SEARCH.
      IF NOT sy-subrc IS INITIAL.

        READ TABLE gi_r1stdcost
          INTO ls_r1stdcost
          WITH KEY model = ls_mara-zzmodel
                   parte = ls_mara-zzparte
                   color = ls_mara-color
                   size1 = ls_mara-size1
                   fsh_season = space
                   fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                   BINARY SEARCH.
        IF NOT sy-subrc IS INITIAL.

          READ TABLE gi_r1stdcost
            INTO ls_r1stdcost
            WITH KEY model = ls_mara-zzmodel
                     parte = ls_mara-zzparte
                     color = ls_mara-color
                     size1 = ls_mara-size1
                     fsh_season = space
                     fsh_season_year = space
                     BINARY SEARCH.
          IF NOT sy-subrc IS INITIAL.

            READ TABLE gi_r1stdcost
              INTO ls_r1stdcost
              WITH KEY model = ls_mara-zzmodel
                       parte = ls_mara-zzparte
                       color = space
                       size1 = ls_mara-size1
                       fsh_season = ls_fsh_sesason_mat-fsh_season
                       fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                       BINARY SEARCH.
            IF NOT sy-subrc IS INITIAL.

              READ TABLE gi_r1stdcost
                INTO ls_r1stdcost
                WITH KEY model = ls_mara-zzmodel
                         parte = ls_mara-zzparte
                         color = space
                         size1 = ls_mara-size1
                         fsh_season = space
                         fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                         BINARY SEARCH.
              IF NOT sy-subrc IS INITIAL.

                READ TABLE gi_r1stdcost
                  INTO ls_r1stdcost
                  WITH KEY model = ls_mara-zzmodel
                           parte = ls_mara-zzparte
                           color = space
                           size1 = ls_mara-size1
                           fsh_season = space
                           fsh_season_year = space
                           BINARY SEARCH.
                IF NOT sy-subrc IS INITIAL.

                  READ TABLE gi_r1stdcost
                    INTO ls_r1stdcost
                    WITH KEY model = ls_mara-zzmodel
                             parte = ls_mara-zzparte
                             color = ls_mara-color
                             size1 = space
                             fsh_season = ls_fsh_sesason_mat-fsh_season
                             fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                             BINARY SEARCH.
                  IF NOT sy-subrc IS INITIAL.

                    READ TABLE gi_r1stdcost
                      INTO ls_r1stdcost
                      WITH KEY model = ls_mara-zzmodel
                               parte = ls_mara-zzparte
                               color = ls_mara-color
                               size1 = space
                               fsh_season = space
                               fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                               BINARY SEARCH.
                    IF NOT sy-subrc IS INITIAL.

                      READ TABLE gi_r1stdcost
                        INTO ls_r1stdcost
                        WITH KEY model = ls_mara-zzmodel
                                 parte = ls_mara-zzparte
                                 color = ls_mara-color
                                 size1 = space
                                 fsh_season = space
                                 fsh_season_year = space
                                 BINARY SEARCH.
                      IF NOT sy-subrc IS INITIAL.

                        READ TABLE gi_r1stdcost
                          INTO ls_r1stdcost
                          WITH KEY model = ls_mara-zzmodel
                                   parte = ls_mara-zzparte
                                   color = space
                                   size1 = space
                                   fsh_season = ls_fsh_sesason_mat-fsh_season
                                   fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                   BINARY SEARCH.
                        IF NOT sy-subrc IS INITIAL.

                          READ TABLE gi_r1stdcost
                            INTO ls_r1stdcost
                            WITH KEY model = ls_mara-zzmodel
                                     parte = ls_mara-zzparte
                                     color = space
                                     size1 = space
                                     fsh_season = space
                                     fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                     BINARY SEARCH.
                          IF NOT sy-subrc IS INITIAL.

                            READ TABLE gi_r1stdcost
                              INTO ls_r1stdcost
                              WITH KEY model = ls_mara-zzmodel
                                       parte = ls_mara-zzparte
                                       color = space
                                       size1 = space
                                       fsh_season = space
                                       fsh_season_year = space
                                       BINARY SEARCH.
                            IF NOT sy-subrc IS INITIAL.

                              READ TABLE gi_r1stdcost
                                INTO ls_r1stdcost
                                WITH KEY model = ls_mara-zzmodel
                                         parte = space
                                         color = ls_mara-color
                                         size1 = ls_mara-size1
                                         fsh_season = ls_fsh_sesason_mat-fsh_season
                                         fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                         BINARY SEARCH.
                              IF NOT sy-subrc IS INITIAL.

                                READ TABLE gi_r1stdcost
                                  INTO ls_r1stdcost
                                  WITH KEY model = ls_mara-zzmodel
                                           parte = space
                                           color = ls_mara-color
                                           size1 = ls_mara-size1
                                           fsh_season = space
                                           fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                           BINARY SEARCH.
                                IF NOT sy-subrc IS INITIAL.

                                  READ TABLE gi_r1stdcost
                                    INTO ls_r1stdcost
                                    WITH KEY model = ls_mara-zzmodel
                                             parte = space
                                             color = ls_mara-color
                                             size1 = ls_mara-size1
                                             fsh_season = space
                                             fsh_season_year = space
                                             BINARY SEARCH.
                                  IF NOT sy-subrc IS INITIAL.

                                    READ TABLE gi_r1stdcost
                                      INTO ls_r1stdcost
                                      WITH KEY model = ls_mara-zzmodel
                                               parte = space
                                               color = space
                                               size1 = ls_mara-size1
                                               fsh_season = ls_fsh_sesason_mat-fsh_season
                                               fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                               BINARY SEARCH.
                                    IF NOT sy-subrc IS INITIAL.

                                      READ TABLE gi_r1stdcost
                                        INTO ls_r1stdcost
                                        WITH KEY model = ls_mara-zzmodel
                                                 parte = space
                                                 color = space
                                                 size1 = ls_mara-size1
                                                 fsh_season = space
                                                 fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                                 BINARY SEARCH.
                                      IF NOT sy-subrc IS INITIAL.

                                        READ TABLE gi_r1stdcost
                                          INTO ls_r1stdcost
                                          WITH KEY model = ls_mara-zzmodel
                                                   parte = space
                                                   color = space
                                                   size1 = ls_mara-size1
                                                   fsh_season = space
                                                   fsh_season_year = space
                                                   BINARY SEARCH.
                                        IF NOT sy-subrc IS INITIAL.

                                          READ TABLE gi_r1stdcost
                                            INTO ls_r1stdcost
                                            WITH KEY model = ls_mara-zzmodel
                                                     parte = space
                                                     color = ls_mara-color
                                                     size1 = space
                                                     fsh_season = ls_fsh_sesason_mat-fsh_season
                                                     fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                                     BINARY SEARCH.
                                          IF NOT sy-subrc IS INITIAL.

                                            READ TABLE gi_r1stdcost
                                              INTO ls_r1stdcost
                                              WITH KEY model = ls_mara-zzmodel
                                                       parte = space
                                                       color = ls_mara-color
                                                       size1 = space
                                                       fsh_season = space
                                                       fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                                       BINARY SEARCH.
                                            IF NOT sy-subrc IS INITIAL.

                                              READ TABLE gi_r1stdcost
                                                INTO ls_r1stdcost
                                                WITH KEY model = ls_mara-zzmodel
                                                         parte = space
                                                         color = ls_mara-color
                                                         size1 = space
                                                         fsh_season = space
                                                         fsh_season_year = space
                                                         BINARY SEARCH.
                                              IF NOT sy-subrc IS INITIAL.

                                                READ TABLE gi_r1stdcost
                                                  INTO ls_r1stdcost
                                                  WITH KEY model = ls_mara-zzmodel
                                                           parte = space
                                                           color = space
                                                           size1 = space
                                                           fsh_season = ls_fsh_sesason_mat-fsh_season
                                                           fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                                           BINARY SEARCH.
                                                IF NOT sy-subrc IS INITIAL.

                                                  READ TABLE gi_r1stdcost
                                                    INTO ls_r1stdcost
                                                    WITH KEY model = ls_mara-zzmodel
                                                             parte = space
                                                             color = space
                                                             size1 = space
                                                             fsh_season = space
                                                             fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                                                             BINARY SEARCH.
                                                  IF NOT sy-subrc IS INITIAL.

                                                    READ TABLE gi_r1stdcost
                                                      INTO ls_r1stdcost
                                                      WITH KEY model = ls_mara-zzmodel
                                                               parte = space
                                                               color = space
                                                               size1 = space
                                                               fsh_season = space
                                                               fsh_season_year = space
                                                               BINARY SEARCH.
                                                  ENDIF.
                                                ENDIF.
                                              ENDIF.
                                            ENDIF.
                                          ENDIF.
                                        ENDIF.
                                      ENDIF.
                                    ENDIF.
                                  ENDIF.
                                ENDIF.
                              ENDIF.
                            ENDIF.
                          ENDIF.
                        ENDIF.
                      ENDIF.
                    ENDIF.
                  ENDIF.
                ENDIF.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ELSEIF ls_mara-mtart = lc_zraw . " --- FMANCOSU - Insert 10.10.2022 12:15:54

      READ TABLE gi_r1stdcost_raw
        INTO ls_r1stdcost
        WITH KEY model = ls_mara-zzmodel
                 parte = ls_mara-zzparte
                 color = ls_mara-color
                 size1 = space
                 size2 = ls_mara-size1
*                 fsh_season = ls_fsh_sesason_mat-fsh_season
*                 fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                 BINARY SEARCH.
      IF NOT sy-subrc IS INITIAL.

*        READ TABLE gi_r1stdcost
*          INTO ls_r1stdcost
*          WITH KEY parte = ls_mara-zzparte
*                   color = ls_mara-color
*                   size1 = space
*                   size2 = ls_mara-size1
*                   fsh_season = space
*                   fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
*                   BINARY SEARCH.
*        IF NOT sy-subrc IS INITIAL.

*          READ TABLE gi_r1stdcost
*            INTO ls_r1stdcost
*            WITH KEY parte = ls_mara-zzparte
*                     color = ls_mara-color
*                     size1 = space
*                     size2 = ls_mara-size1
*                     fsh_season = space
*                     fsh_season_year = space
*                     BINARY SEARCH.
*          IF NOT sy-subrc IS INITIAL.

        READ TABLE gi_r1stdcost_raw
          INTO ls_r1stdcost
          WITH KEY model = ls_mara-zzmodel
                   parte = ls_mara-zzparte
                   color = space
                   size1 = space
                   size2 = ls_mara-size1
*                       fsh_season = ls_fsh_sesason_mat-fsh_season
*                       fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                   BINARY SEARCH.
        IF NOT sy-subrc IS INITIAL.

*              READ TABLE gi_r1stdcost
*                INTO ls_r1stdcost
*                WITH KEY parte = ls_mara-zzparte
*                         color = space
*                         size1 = space
*                         size2 = ls_mara-size1
*                         fsh_season = space
*                         fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
*                         BINARY SEARCH.
*              IF NOT sy-subrc IS INITIAL.

*                READ TABLE gi_r1stdcost
*                  INTO ls_r1stdcost
*                  WITH KEY parte = ls_mara-zzparte
*                           color = space
*                           size1 = space
*                           size2 = ls_mara-size1
*                           fsh_season = space
*                           fsh_season_year = space
*                           BINARY SEARCH.
*                IF NOT sy-subrc IS INITIAL.

          READ TABLE gi_r1stdcost_raw
            INTO ls_r1stdcost
            WITH KEY model = ls_mara-zzmodel
                     parte = ls_mara-zzparte
                     color = ls_mara-color
                     size1 = space
                     size2 = space
*                             fsh_season = ls_fsh_sesason_mat-fsh_season
*                             fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                     BINARY SEARCH.
          IF NOT sy-subrc IS INITIAL.

*                    READ TABLE gi_r1stdcost
*                      INTO ls_r1stdcost
*                      WITH KEY parte = ls_mara-zzparte
*                               color = ls_mara-color
*                               size1 = space
*                               size2 = space
*                               fsh_season = space
*                               fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
*                               BINARY SEARCH.
*                    IF NOT sy-subrc IS INITIAL.

*                      READ TABLE gi_r1stdcost
*                        INTO ls_r1stdcost
*                        WITH KEY parte = ls_mara-zzparte
*                                 color = ls_mara-color
*                                 size1 = space
*                                 size2 = space
*                                 fsh_season = space
*                                 fsh_season_year = space
*                                 BINARY SEARCH.
*                      IF NOT sy-subrc IS INITIAL.

            READ TABLE gi_r1stdcost_raw
              INTO ls_r1stdcost
              WITH KEY model = ls_mara-zzmodel
                       parte = ls_mara-zzparte
                       color = space
                       size1 = space
                       size2 = space
*                                   fsh_season = ls_fsh_sesason_mat-fsh_season
*                                   fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
                       BINARY SEARCH.
            IF NOT sy-subrc IS INITIAL.

*                          READ TABLE gi_r1stdcost
*                            INTO ls_r1stdcost
*                            WITH KEY parte = ls_mara-zzparte
*                                     color = space
*                                     size1 = space
*                                     size2 = space
*                                     fsh_season = space
*                                     fsh_season_year = ls_fsh_sesason_mat-fsh_season_year
*                                     BINARY SEARCH.
*                          IF NOT sy-subrc IS INITIAL .

*                            READ TABLE gi_r1stdcost
*                              INTO ls_r1stdcost
*                              WITH KEY parte = ls_mara-zzparte
*                                       color = space
*                                       size1 = space
*                                       size2 = space
*                                       fsh_season = space
*                                       fsh_season_year = space
*                                       BINARY SEARCH.
*                          ENDIF.
*                        ENDIF.
*                      ENDIF.
*                    ENDIF.
*                  ENDIF.
*                ENDIF.
*              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
    " --- FMANCOSU - End 27.10.2022 10:02:30

    IF sy-subrc IS INITIAL.

      IF ls_mara-meins <> ls_r1stdcost-meins.

        gs_output-zresult = TEXT-w00.
      ENDIF.

      gs_output-stdcostl = ls_r1stdcost-stdcostl.
      gs_output-stcdost_bwkey = ls_r1stdcost-bwkey.
      gs_output-stcdost_peinh = ls_r1stdcost-peinh.
      gs_output-stcdost_meins = ls_r1stdcost-meins.

      " --- FMANCOSU - Begin 20.10.2022 09:46:59
      gs_output-ztfi_saiso = ls_r1stdcost-fsh_season.
      gs_output-ztfi_saisj = ls_r1stdcost-fsh_season_year.
      gs_output-ztfi_model = ls_r1stdcost-model.
      gs_output-ztfi_parte =   ls_r1stdcost-parte.
      gs_output-ztfi_color =   ls_r1stdcost-color.
      gs_output-ztfi_size1 =   ls_r1stdcost-size1.
      gs_output-ztfi_size2 =   ls_r1stdcost-size2.
      " --- FMANCOSU - End 20.10.2022 09:46:59

      IF ls_mara-stprs > 0.

        gs_output-stprs_perc = ( ( ls_r1stdcost-stdcostl - ls_mara-stprs ) / ls_mara-stprs ) * 100.
      ENDIF.
      IF ls_mara-bwprs > 0.

        gs_output-bwprs_perc = ( ( ls_r1stdcost-stdcostl - ls_mara-bwprs ) / ls_mara-bwprs ) * 100.
      ENDIF.
      IF ls_mara-bwprh > 0.

        gs_output-bwprh_perc = ( ( ls_r1stdcost-stdcostl - ls_mara-bwprh ) / ls_mara-bwprh ) * 100.
      ENDIF.

      IF ls_r1stdcost-stdcostl <= 0.

        gs_output-zresult = TEXT-e04.
      ENDIF.
    ELSE.
      IF rb_delta IS NOT INITIAL.
        CLEAR: gs_output, ls_r1stdcost.
        CONTINUE.
      ELSE.

        gs_output-zresult = TEXT-e03.

      ENDIF.
    ENDIF.

    gs_output-bwkey = ls_mara-bwkey.
    gs_output-mtart = ls_mara-mtart.
    gs_output-matnr = ls_mara-matnr.
    gs_output-satnr = ls_mara-satnr.
    IF gs_output-satnr IS INITIAL.
      gs_output-satnr = ls_mara-matnr.
    ENDIF.
    gs_output-matkl = ls_mara-matkl.
    gs_output-zzmodel = ls_mara-zzmodel.
    gs_output-zzparte = ls_mara-zzparte.
    gs_output-color = ls_mara-color.
    gs_output-size1 = ls_mara-size1.
    gs_output-stprs = ls_mara-stprs.
    gs_output-peinh = ls_mara-peinh.
    gs_output-meins = ls_mara-meins.
    gs_output-bwprh = ls_mara-bwprh.
    gs_output-bwprs = ls_mara-bwprs.
    gs_output-zvers = gv_zvers.
    gs_output-zctyp = gv_zctyp.
    gs_output-bwpei = ls_mara-bwpei. " --- FMANCOSU - Insert 11.10.2022 16:58:03

    APPEND gs_output TO gt_output.
    CLEAR: gs_output, ls_r1stdcost.
  ENDLOOP.

  REFRESH: gi_mara, gi_fsh_seasons_mat, gi_r1stdcost.
  FREE: gi_mara, gi_fsh_seasons_mat, gi_r1stdcost.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_sel_seas
*&---------------------------------------------------------------------*
FORM f_sel_seas .

  LOOP AT gi_mara ASSIGNING FIELD-SYMBOL(<fs_mara>).
    IF <fs_mara>-satnr IS INITIAL.
      <fs_mara>-satnr = <fs_mara>-matnr.
    ENDIF.

  ENDLOOP.

  SORT gi_mara BY satnr matnr bwkey.
  DELETE ADJACENT DUPLICATES FROM gi_mara COMPARING satnr matnr bwkey.

  IF NOT gi_mara IS INITIAL.

    DATA: li_matnr TYPE STANDARD TABLE OF matnr,
          lv_matnr TYPE matnr.


    SELECT fsh_seasons_mat~matnr,                       "#EC CI_SEL_DEL
           fsh_seasons_mat~fsh_season,
           fsh_seasons_mat~fsh_season_year
      FROM fsh_seasons_mat
      FOR ALL ENTRIES IN @gi_mara ##ITAB_KEY_IN_SELECT
   WHERE matnr EQ @gi_mara-satnr
    AND fsh_season IN @s_seas
    AND fsh_season_year IN @s_year
      INTO TABLE @gi_fsh_seasons_mat.

    IF NOT gi_fsh_seasons_mat IS INITIAL.

      SORT gi_fsh_seasons_mat BY matnr
                                 fsh_season DESCENDING
                                 fsh_season_year DESCENDING.

      DELETE ADJACENT DUPLICATES FROM gi_fsh_seasons_mat
        COMPARING matnr.
    ENDIF.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_select_delta
*&---------------------------------------------------------------------*
FORM f_select_delta .

  SELECT *
     FROM ztfi_r1stdcost
    WHERE ztfi_r1stdcost~zvers = @gv_zvers
      AND ztfi_r1stdcost~zctyp = @gv_zctyp
      AND ztfi_r1stdcost~datbi = '99991231'
      AND ztfi_r1stdcost~bwkey IN @gr_bwkey2
      AND ztfi_r1stdcost~loekz = @space
      AND ztfi_r1stdcost~datab IN @s_datab
      AND ztfi_r1stdcost~erdat IN @s_erdat
      AND ztfi_r1stdcost~fsh_season IN @s_seas1
      AND ztfi_r1stdcost~fsh_season_year IN @s_year1
     INTO TABLE @gi_r1stdcost.
  IF sy-subrc IS NOT INITIAL.
    MESSAGE s208(00) WITH TEXT-e01
      DISPLAY LIKE 'E'.
    STOP.
  ENDIF.

  DATA(li_r1stdcost) = gi_r1stdcost[].
  SORT li_r1stdcost BY model parte.
  DELETE ADJACENT DUPLICATES FROM li_r1stdcost COMPARING model parte.

  SELECT mara~satnr,
         mbew~matnr,
         mbew~bwkey,
         mbew~stprs,
         mbew~bwprs,
         mbew~bwprh,
         mara~zzmodel,
         mara~zzparte,
         mara~color,
         mara~size1,
         mara~saiso,
         mara~saisj,
         mara~meins,
         mara~mtart,
         mara~matkl,
         mbew~peinh,
         mbew~bwpei " --- FMANCOSU - Insert 11.10.2022 16:57:03
    FROM mbew
   INNER JOIN mara
      ON mbew~matnr = mara~matnr
    FOR ALL ENTRIES IN @li_r1stdcost
   WHERE mbew~bwkey IN @s_bwkey
     AND mara~mtart IN @s_mtart
     AND mbew~matnr IN @s_matnr
     AND mara~matkl IN @s_matkl
     AND mbew~bklas IN @s_bklas
     AND mara~lvorm EQ @space
     AND mara~zzmodel EQ @li_r1stdcost-model
     AND mara~zzparte EQ @li_r1stdcost-parte
     AND mara~free_char <> @abap_on " --- FMANCOSU - Insert 16.04.2025 11:54:19
    INTO TABLE @gi_mara.

  li_r1stdcost[] = gi_r1stdcost[].

  DELETE li_r1stdcost WHERE model IS INITIAL.
  SORT li_r1stdcost BY parte.
  DELETE ADJACENT DUPLICATES FROM li_r1stdcost COMPARING parte.

  IF sy-subrc IS INITIAL.

    SELECT mara~satnr,
           mbew~matnr,
           mbew~bwkey,
           mbew~stprs,
           mbew~bwprs,
           mbew~bwprh,
           mara~zzmodel,
           mara~zzparte,
           mara~color,
           mara~size1,
           mara~saiso,
           mara~saisj,
           mara~meins,
           mara~mtart,
           mara~matkl,
           mbew~peinh,
           mbew~bwpei " --- FMANCOSU - Insert 11.10.2022 16:57:03
      FROM mbew
     INNER JOIN mara
        ON mbew~matnr = mara~matnr
      FOR ALL ENTRIES IN @li_r1stdcost
     WHERE mbew~bwkey IN @s_bwkey
       AND mara~mtart IN @s_mtart
       AND mbew~matnr IN @s_matnr
       AND mara~matkl IN @s_matkl
       AND mbew~bklas IN @s_bklas
       AND mara~lvorm EQ @space
       AND mara~zzparte EQ @li_r1stdcost-parte
       AND mara~free_char <> @abap_on " --- FMANCOSU - Insert 16.04.2025 11:54:19
      APPENDING TABLE @gi_mara.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_select_repr
*&---------------------------------------------------------------------*
FORM f_select_repr .

  REFRESH gt_ztle_fin002_log.

  SELECT *
    FROM ztle_fin002_log
    INTO TABLE @gt_ztle_fin002_log
    WHERE matnr IN @s_matnr
      AND loekz EQ @space.
  IF sy-subrc IS NOT INITIAL.
    MESSAGE s208(00) DISPLAY LIKE 'E' WITH 'Nessun data estratto'(001).
    STOP.
  ENDIF.

  SELECT mara~satnr,
       mbew~matnr,
       mbew~bwkey,
       mbew~stprs,
       mbew~bwprs,
       mbew~bwprh,
       mara~zzmodel,
       mara~zzparte,
       mara~color,
       mara~size1,
       mara~saiso,
       mara~saisj,
       mara~meins,
       mara~mtart,
       mara~matkl,
       mbew~peinh,
       mbew~bwpei
  FROM mbew
 INNER JOIN mara
    ON mbew~matnr = mara~matnr
    FOR ALL ENTRIES IN @gt_ztle_fin002_log
 WHERE mbew~bwkey IN @s_bwkey
   AND mara~mtart IN @s_mtart
   AND mbew~matnr IN @s_matnr
   AND mara~matkl IN @s_matkl
   AND mbew~bklas IN @s_bklas
   AND mara~lvorm EQ @space
   AND mara~matnr EQ @gt_ztle_fin002_log-matnr
   AND mbew~bwkey EQ @gt_ztle_fin002_log-werks
  INTO TABLE @gi_mara.

  IF NOT sy-subrc IS INITIAL.

    MESSAGE s208(00) WITH TEXT-e01
      DISPLAY LIKE 'E'.
    STOP.

  ENDIF.

  SELECT *
    FROM ztfi_r1stdcost
*   INNER JOIN @li_mara AS li_mara ##ITAB_KEY_IN_SELECT
*      ON li_mara~zzmodel = ztfi_r1stdcost~model
*     AND li_mara~zzparte = ztfi_r1stdcost~parte
    FOR ALL ENTRIES IN @gi_mara
   WHERE ztfi_r1stdcost~zvers = @gv_zvers
     AND ztfi_r1stdcost~zctyp = @gv_zctyp
     AND ztfi_r1stdcost~datbi = '99991231'
     AND ztfi_r1stdcost~bwkey IN @gr_bwkey2
     AND ztfi_r1stdcost~loekz = @space
     AND ztfi_r1stdcost~model = @gi_mara-zzmodel
     AND ztfi_r1stdcost~parte = @gi_mara-zzparte
     AND ztfi_r1stdcost~fsh_season IN @s_seas1
     AND ztfi_r1stdcost~fsh_season_year IN @s_year1
    INTO TABLE @gi_r1stdcost.

  SELECT *
    FROM ztfi_r1stdcost
*   INNER JOIN @li_mara AS li_mara ##ITAB_KEY_IN_SELECT
*       ON li_mara~zzparte = ztfi_r1stdcost~parte
   FOR ALL ENTRIES IN @gi_mara
   WHERE ztfi_r1stdcost~zvers = @gv_zvers
     AND ztfi_r1stdcost~zctyp = @gv_zctyp
     AND ztfi_r1stdcost~datbi = '99991231'
     AND ztfi_r1stdcost~bwkey IN @gr_bwkey2
     AND ztfi_r1stdcost~loekz = @space
     AND ztfi_r1stdcost~model = @space
     AND ztfi_r1stdcost~parte = @gi_mara-zzparte
     AND ztfi_r1stdcost~fsh_season IN @s_seas1
     AND ztfi_r1stdcost~fsh_season_year IN @s_year1
    APPENDING TABLE @gi_r1stdcost.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_update_table
*&---------------------------------------------------------------------*
FORM f_update_table .

  SORT gt_output_fin BY bwkey matnr.

  CHECK p_test IS INITIAL.
  LOOP AT gt_ztle_fin002_log ASSIGNING FIELD-SYMBOL(<fs_fin002>).

    READ TABLE gt_output_fin INTO DATA(ls_out) WITH KEY bwkey = <fs_fin002>-werks
                                                    matnr = <fs_fin002>-matnr.
    IF sy-subrc IS INITIAL.

      IF ls_out-zresult IS INITIAL.
        <fs_fin002>-loekz = abap_true.
      ENDIF.
    ENDIF.


  ENDLOOP.

  MODIFY ztle_fin002_log FROM TABLE gt_ztle_fin002_log.
  IF sy-subrc IS INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*     EXPORTING
*       WAIT          =
*     IMPORTING
*       RETURN        =
      .

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_ALV
*&---------------------------------------------------------------------*
FORM f_alv .

* ALV
  DATA : gr_table               TYPE REF TO cl_salv_table,
         gr_columns             TYPE REF TO cl_salv_columns_table,
         cl_salv_functions_list TYPE REF TO cl_salv_functions_list,
         lc_cx_salv_msg         TYPE REF TO cx_salv_msg.

  CHECK rb_spool IS NOT INITIAL.

  TRY.
      CALL METHOD cl_salv_table=>factory
        EXPORTING
          list_display = if_salv_c_bool_sap=>false
*         R_CONTAINER  =
*         CONTAINER_NAME =
        IMPORTING
          r_salv_table = gr_table
        CHANGING
          t_table      = gt_output_fin.
      .
    CATCH cx_salv_msg INTO lc_cx_salv_msg.
  ENDTRY.

  gr_columns = gr_table->get_columns( ).
  gr_columns->set_optimize( abap_true ).

  cl_salv_functions_list = gr_table->get_functions( ).
  cl_salv_functions_list->set_all( abap_true ).

  CALL METHOD gr_table->display.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_delete_file
*&---------------------------------------------------------------------*
FORM f_delete_file .

  DATA: lv_fir_name TYPE epsf-epsdirnam,
        lt_dir_list TYPE STANDARD TABLE OF  epsfili.

  CHECK rb_csv IS NOT INITIAL.
  CHECK p_test IS INITIAL.

  lv_fir_name = gv_zfi_fin002_path.

  CALL FUNCTION 'EPS_GET_DIRECTORY_LISTING'
    EXPORTING
      dir_name               = lv_fir_name
*     FILE_MASK              = ' '
* IMPORTING
*     DIR_NAME               =
*     FILE_COUNTER           =
*     ERROR_COUNTER          =
    TABLES
      dir_list               = lt_dir_list
    EXCEPTIONS
      invalid_eps_subdir     = 1
      sapgparam_failed       = 2
      build_directory_failed = 3
      no_authorization       = 4
      read_directory_failed  = 5
      too_many_read_errors   = 6
      empty_directory_list   = 7
      OTHERS                 = 8.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.

  LOOP AT lt_dir_list INTO DATA(ls_dir_list).

    CONCATENATE gv_zfi_fin002_path ls_dir_list-name INTO DATA(lv_file).
    DELETE DATASET lv_file.

  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_mail
*&---------------------------------------------------------------------*
FORM f_mail .

  DATA: lv_subj        TYPE c LENGTH 50,
        lt_email       TYPE STANDARD TABLE OF ty_mail,
        ls_email       LIKE LINE OF lt_email,
        lt_text        TYPE soli_tab,
        ls_text        LIKE LINE OF lt_text,
        lv_type        TYPE so_obj_tp,
        lv_emailsender TYPE uname,
        lt_tline       TYPE STANDARD TABLE OF tline,
        lt_att         TYPE STANDARD TABLE OF ty_att,
        ls_att         LIKE LINE OF lt_att,
        lv_string      TYPE string,
        lv_string2     TYPE string.

  DATA: lv_char   TYPE c LENGTH 15,
        lv_char2  TYPE c LENGTH 15,
        lv_char3  TYPE c LENGTH 15,
        lv_char4  TYPE c LENGTH 15,
        lv_char5  TYPE c LENGTH 15,
        lv_char6  TYPE c LENGTH 15,
        lv_char7  TYPE c LENGTH 15,
        lv_char8  TYPE c LENGTH 20,
        lv_char9  TYPE c LENGTH 20,
        lv_char10 TYPE c LENGTH 20,
        lv_meins  TYPE c LENGTH 2,
        lv_meins2 TYPE c LENGTH 2.

  DATA: lc_cx_salv_msg      TYPE REF TO cx_salv_msg.

  FIELD-SYMBOLS: <fs_data> TYPE ANY TABLE.

  CHECK p_mail IS NOT INITIAL.

*  CHECK gr_mail[] IS NOT INITIAL.

  CHECK gt_output_fin[] IS NOT INITIAL.

* indirizzi Mail
*  LOOP AT gr_mail INTO DATA(ls_mail).
*    ls_email-email = ls_mail-low.
*    APPEND ls_email TO  lt_email.
*    CLEAR ls_email.
*  ENDLOOP.

* Mittente
  lv_emailsender = sy-uname.

* Oggetto
  lv_subj = gv_object.

* Attachment


  GET REFERENCE OF gt_output_fin INTO DATA(lo_data_ref).
  ASSIGN lo_data_ref->* TO <fs_data>.

  TRY.
      cl_salv_table=>factory(
        IMPORTING r_salv_table = DATA(lo_table)
        CHANGING  t_table      = <fs_data> ).

      DATA(lt_fcat) =
        cl_salv_controller_metadata=>get_lvc_fieldcatalog(
          r_columns      = lo_table->get_columns( )
          r_aggregations = lo_table->get_aggregations( ) ).
    CATCH cx_salv_msg INTO lc_cx_salv_msg.
  ENDTRY.

  CLEAR lv_string.
  LOOP AT lt_fcat ASSIGNING FIELD-SYMBOL(<fs_fcat>).

    AT FIRST.
      lv_string = <fs_fcat>-reptext.
      CONTINUE.
    ENDAT.

    AT LAST.
      CONCATENATE lv_string <fs_fcat>-reptext cl_abap_char_utilities=>newline INTO lv_string SEPARATED BY cl_abap_char_utilities=>horizontal_tab.
      CONTINUE.
    ENDAT.
    CONCATENATE lv_string <fs_fcat>-reptext INTO lv_string SEPARATED BY cl_abap_char_utilities=>horizontal_tab.
  ENDLOOP.

  LOOP AT gt_output_fin INTO DATA(ls_out).

    lv_char  = ls_out-stprs.
    lv_char2 = ls_out-bwprs.
    lv_char3 = ls_out-bwprh.
    lv_char4 = ls_out-peinh.
    lv_char5 = ls_out-bwpei.
    lv_char6 = ls_out-stdcostl.
    lv_char7 = ls_out-stcdost_peinh.
    lv_char8 = ls_out-stprs_perc.
    lv_char9 = ls_out-bwprs_perc.
    lv_char10 = ls_out-bwprh_perc.

    CLEAR lv_meins.
    CALL FUNCTION 'CONVERSION_EXIT_CUNIT_OUTPUT'
      EXPORTING
        input          = ls_out-meins
*       LANGUAGE       = SY-LANGU
      IMPORTING
*       LONG_TEXT      =
        output         = lv_meins
*       SHORT_TEXT     =
      EXCEPTIONS
        unit_not_found = 1
        OTHERS         = 2.
    IF sy-subrc <> 0.
* Implement suitable error handling here
    ENDIF.

    CLEAR lv_meins2.
    CALL FUNCTION 'CONVERSION_EXIT_CUNIT_OUTPUT'
      EXPORTING
        input          = ls_out-stcdost_meins
*       LANGUAGE       = SY-LANGU
      IMPORTING
*       LONG_TEXT      =
        output         = lv_meins2
*       SHORT_TEXT     =
      EXCEPTIONS
        unit_not_found = 1
        OTHERS         = 2.
    IF sy-subrc <> 0.
* Implement suitable error handling here
    ENDIF.

    CLEAR lv_string2.
    CONCATENATE ls_out-satnr
                ls_out-bwkey
                ls_out-mtart
                ls_out-matkl
                ls_out-matnr
                ls_out-zzmodel
                ls_out-zzparte
                ls_out-color
                ls_out-size1
                ls_out-fsh_sesaon
                ls_out-fsh_sesaon_year
                lv_char            "ls_out-stprs
                lv_char2           "ls_out-bwprs
                lv_char3           "ls_out-bwprh
                lv_char4           "ls_out-peinh
                lv_char5           "ls_out-bwpei
                lv_meins           "ls_out-meins
                ls_out-stcdost_bwkey
                ls_out-zvers
                ls_out-zctyp
                ls_out-ztfi_model
                ls_out-ztfi_parte
                ls_out-ztfi_color
                ls_out-ztfi_size1
                ls_out-ztfi_size2
                ls_out-ztfi_saiso
                ls_out-ztfi_saisj
                lv_char6           "ls_out-stdcostl
                lv_char7           "ls_out-stcdost_peinh
                lv_meins2          "ls_out-stcdost_meins
                lv_char8            "ls_out-stprs_perc
                lv_char9            "ls_out-bwprs_perc
                lv_char10           "ls_out-bwprh_perc
                ls_out-zresult
                cl_abap_char_utilities=>newline
    INTO  lv_string2 SEPARATED BY cl_abap_char_utilities=>horizontal_tab.
*    CONDENSE lv_string2.
    CONCATENATE lv_string lv_string2 INTO lv_string.
  ENDLOOP.

  ls_att-line  = lv_string.
  ls_att-type  = 'CSV'.
  CONCATENATE 'Output_' 'FIN002' '_' sy-datum '.csv' INTO ls_att-title.
*    wa_att-title = 'Output.csv'.
  APPEND ls_att TO lt_att.
  CLEAR ls_att.


  lv_type = 'RAW'.

  PERFORM f_send_mail TABLES
*                             lt_email
                             lt_att
*                             lt_text
                      USING lv_subj
                            lv_type
                            abap_true
                            lv_emailsender.



*  CALL FUNCTION 'ZQM_EMAIL_SENDER'
*    EXPORTING
*      i_subj            = lv_subj
*      it_dest           = lt_email
*      it_att            = lt_att
*      it_text           = lt_text
*      i_type            = lv_type
**     I_COMMIT          = 'X'
*      i_sender          = lv_emailsender
*    EXCEPTIONS
*      ex_invalid_string = 1
*      ex_send_req_bcs   = 2
*      ex_to_not_valid   = 3
*      OTHERS            = 4.
*  IF sy-subrc <> 0.
** Implement suitable error handling here
*  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_send_mail
*&---------------------------------------------------------------------*
FORM f_send_mail  TABLES
*                           it_dest STRUCTURE gs_mail
                           it_att STRUCTURE gs_att
                  USING    i_subj  TYPE  char50
                           i_type  TYPE so_obj_tp
                           i_commit TYPE flag
                           i_sender TYPE uname.

  CONSTANTS lc_abapencode TYPE abap_encod VALUE '4103'.
  DATA: lv_data_string    TYPE string,
        lv_xstring        TYPE xstring,
        li_binary_content TYPE solix_tab,
        lo_send_request   TYPE REF TO cl_bcs,
        lo_document       TYPE REF TO cl_document_bcs,
        lo_sender         TYPE REF TO if_sender_bcs,
        lo_recipient      TYPE REF TO if_recipient_bcs,
        lv_type           TYPE so_obj_tp,
        lo_bcs_dl         TYPE REF TO if_recipient_bcs,
        lv_dl_name        TYPE so_obj_nam VALUE 'FIN002'.


  DATA: it_text TYPE soli_tab,
        ls_text LIKE LINE OF it_text.
  DATA: lt_tline       TYPE STANDARD TABLE OF tline.
* Read Body
  REFRESH: lt_tline.
  CALL FUNCTION 'READ_TEXT'
    EXPORTING
*     CLIENT                  = SY-MANDT
      id                      = 'ST'
      language                = sy-langu
      name                    = 'ZFI-FIN002_MAIL'
      object                  = 'TEXT'
*     ARCHIVE_HANDLE          = 0
*     LOCAL_CAT               = ' '
*     IMPORTING
*     HEADER                  =
*     OLD_LINE_COUNTER        =
    TABLES
      lines                   = lt_tline
    EXCEPTIONS
      id                      = 1
      language                = 2
      name                    = 3
      not_found               = 4
      object                  = 5
      reference_check         = 6
      wrong_access_to_archive = 7
      OTHERS                  = 8.
  IF sy-subrc <> 0."#FM_SUBRC_OK
* Implement suitable error handling here
  ENDIF.

  LOOP AT lt_tline ASSIGNING FIELD-SYMBOL(<fs_line>).
    ls_text-line = <fs_line>-tdline.
    APPEND ls_text TO it_text.
  ENDLOOP.


  TRY.
      lo_send_request = cl_bcs=>create_persistent( ).

      lo_document = cl_document_bcs=>create_document(
                      i_type         = i_type
                      i_text         = it_text
                      i_subject      = i_subj ).

      lo_send_request->set_document( lo_document ).

      IF it_att[] IS NOT INITIAL.

        LOOP AT it_att[]
          INTO DATA(ls_att)
          WHERE type IS NOT INITIAL
            AND title IS NOT INITIAL.

          TRY.

              cl_bcs_convert=>string_to_solix( EXPORTING iv_string   = ls_att-line
                                                         iv_codepage = lc_abapencode
                                                         iv_add_bom  = abap_true
                                               IMPORTING et_solix    = li_binary_content
                                                         ev_size     = DATA(lv_size) ).
            CATCH cx_bcs INTO DATA(lx_bcs).

              RAISE ex_conv_error.
          ENDTRY.

          "add attachment
          lo_document->add_attachment(
            EXPORTING i_attachment_type    = ls_att-type
                      i_attachment_subject = ls_att-title
                      i_att_content_hex    = li_binary_content  ).
        ENDLOOP.
      ENDIF.

      lo_sender = cl_sapuser_bcs=>create( i_sender ).

      lo_send_request->set_sender(
        EXPORTING i_sender = lo_sender ).

      lo_bcs_dl ?=  cl_distributionlist_bcs=>getu_persistent( i_dliname = lv_dl_name   i_private = space ).
      lo_send_request->add_recipient( i_recipient  = lo_bcs_dl ).



*      LOOP AT it_dest
*        INTO DATA(ls_cc)
*        WHERE email IS NOT INITIAL.
*
*        lo_recipient = cl_cam_address_bcs=>create_internet_address( CONV ad_smtpadr( ls_cc-email ) ).
*
*        lo_send_request->add_recipient(
*          EXPORTING i_recipient   = lo_recipient
*                    i_express     = COND os_boolean( WHEN ls_cc-cc  IS INITIAL AND
*                                                          ls_cc-bcc IS INITIAL
*                                                        THEN abap_true )
*                    i_copy        = COND os_boolean( WHEN ls_cc-cc  IS NOT INITIAL
*                                                       THEN abap_true )
*                    i_blind_copy  = COND os_boolean( WHEN ls_cc-bcc IS NOT INITIAL
*                                                       THEN abap_true ) ).
*      ENDLOOP.

      lo_send_request->set_send_immediately(
        EXPORTING i_send_immediately = abap_true ).

      lo_send_request->send(
        EXPORTING i_with_error_screen = abap_true ).

    CATCH cx_send_req_bcs cx_address_bcs cx_document_bcs.
      RAISE ex_send_req_bcs.
  ENDTRY.

  "------ Update DB
  IF NOT i_commit IS INITIAL.

    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
      EXPORTING
        wait = abap_true.
  ELSE.

    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  ENDIF.


ENDFORM.