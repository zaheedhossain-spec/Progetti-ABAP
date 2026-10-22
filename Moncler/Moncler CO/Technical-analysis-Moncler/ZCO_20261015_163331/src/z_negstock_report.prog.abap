*&---------------------------------------------------------------------*
*& Report Z_NEGSTOCK_REPORT
*&---------------------------------------------------------------------*
*& PWC-DDB 02.09.2026
*& Fix: eliminata logica MATACTVAL, sostituita con MBEW + MBEWH
*& Logica: periodo corrente -> MBEW; periodo precedente -> MBEWH se
*& esiste record per il periodo, altrimenti MBEW (materiale invariato).
*&---------------------------------------------------------------------*
REPORT z_negstock_report.
INCLUDE z_negstock_report_top.

*======================================================================*
* SELECTION-SCREEN                                                     *
*======================================================================*
SELECTION-SCREEN BEGIN OF BLOCK bl1 WITH FRAME TITLE TEXT-s01.
  PARAMETERS: pa_bukrs TYPE bukrs.
  SELECT-OPTIONS: so_matnr FOR mara-matnr.
  PARAMETERS: pa_year  TYPE mbewh-lfgja DEFAULT sy-datum(4) OBLIGATORY,
              pa_monat TYPE mbewh-lfmon DEFAULT sy-datum+4(2) OBLIGATORY.
SELECTION-SCREEN END OF BLOCK bl1.
SELECTION-SCREEN BEGIN OF BLOCK bl2 WITH FRAME TITLE TEXT-s02.
  PARAMETERS: rb_rep  RADIOBUTTON GROUP grp1 DEFAULT 'X' USER-COMMAND fil,
              rb_adj  RADIOBUTTON GROUP grp1,
              fl_test TYPE xfeld AS CHECKBOX DEFAULT 'X'MODIF ID sim USER-COMMAND uc2,
              rb_log  RADIOBUTTON GROUP grp1.

  PARAMETERS: pa_vari TYPE slis_vari MODIF ID ly.
SELECTION-SCREEN END OF BLOCK bl2.
SELECTION-SCREEN BEGIN OF BLOCK bl3 WITH FRAME TITLE TEXT-s04.
  SELECTION-SCREEN COMMENT /1(75) gc_set1.
  SELECTION-SCREEN COMMENT /1(75) gc_set2.
SELECTION-SCREEN END OF BLOCK bl3.

INITIALIZATION.
  gc_set1 = text-l01.
  gc_set2 = text-l02.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_year.
  PERFORM f4_year.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_monat.
  PERFORM f4_monat.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_vari.
  DATA: ls_layout_key TYPE salv_s_layout_key,
        ls_layout     TYPE salv_s_layout_info.

  ls_layout_key-report = sy-repid.

  ls_layout = cl_salv_layout_service=>f4_layouts(
    EXPORTING
      s_key    = ls_layout_key
      restrict = if_salv_c_layout=>restrict_none
 ).

  pa_vari = ls_layout-layout.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    IF screen-group1 = 'LY'.
      IF rb_log IS INITIAL.
        screen-active = 0.
      ELSE.
        screen-active = 1.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.

    IF screen-group1 = 'SIM'.
      IF rb_adj = 'X'.
        screen-active = 1.
      ELSE.
        screen-active = 0.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

START-OF-SELECTION.

  DATA lv_batch TYPE xfeld.

*---------------- Authorization Check on Company Code ----------------*
  DATA lv_bukrs TYPE bukrs.
  lv_bukrs = pa_bukrs.

  AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
    ID 'ACTVT' FIELD '03'
    ID 'BUKRS' FIELD lv_bukrs.

  IF sy-subrc <> 0.
    MESSAGE 'You are not authorized to display this BUKRS' TYPE 'E'.

    IF sy-batch = abap_true.
      WRITE: / 'You are not authorized to display this BUKRS'.
      EXIT.
    ENDIF.
  ENDIF.

  PERFORM check_selection_screen.

  PERFORM set_extraction USING    'ZCO_NGSTK_BKLASINCL'
                                  'ZCO_NGSTK_PLANTEXCL'.

  SELECT SINGLE *
    FROM marv
    INTO @DATA(gs_marv)
    WHERE bukrs = @pa_bukrs.

  IF pa_year = gs_marv-lfgja AND pa_monat = gs_marv-lfmon.
  ELSEIF pa_year = gs_marv-vmgja AND pa_monat = gs_marv-vmmon.
  ELSE.
    MESSAGE TEXT-e10 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

*---------------------------------------------------------------------*
* Execution Mode: Report (Display Only)
*---------------------------------------------------------------------*

  IF rb_rep IS NOT INITIAL.

    gv_adj = abap_false.

    PERFORM get_data_mpc USING gv_adj.

    IF gt_neg IS INITIAL.
      MESSAGE TEXT-e04 TYPE 'S' DISPLAY LIKE 'E'.
      EXIT.
    ELSE.
      IF sy-batch = abap_false.
        PERFORM output USING gv_adj.
      ENDIF.
    ENDIF.

*---------------------------------------------------------------------*
* Execution Mode: Adjustment Posting
*---------------------------------------------------------------------*
  ELSEIF rb_adj IS NOT INITIAL.
    PERFORM clear_log_testmode.

    SELECT SINGLE *
      FROM marv
      INTO @DATA(ls_marv)
      WHERE bukrs = @pa_bukrs.

    DATA: lv_answer(1).

    IF lines( gt_neg ) > 500 AND sy-batch <> abap_true.
      CALL FUNCTION 'POPUP_DISPLAY_MESSAGE'
        EXPORTING
          titel = 'ATTENTION!'
          msgid = 'ZMDENSEMBLE_ODATA'
          msgty = 'E'
          msgno = 024.
      LEAVE LIST-PROCESSING.
    ENDIF.

    gv_adj = abap_true.

    PERFORM get_data_mpc USING gv_adj.

    PERFORM get_data_mp USING gv_adj.

    LOOP AT gt_neg_adj ASSIGNING FIELD-SYMBOL(<fs_neg_adj>)
         WHERE quantity_end < 0.
      PERFORM get_ccst_2 USING <fs_neg_adj>.
    ENDLOOP.

    gv_pos = abap_true.
    PERFORM goods_movement USING gt_pos_adj
                                 gv_pos
                                 ''.

    PERFORM init.

    IF sy-batch = abap_false.
      PERFORM output USING gv_adj.
    ELSE.
      DATA(lv_msg) = |{ TEXT-s03 }|.
      WRITE: / lv_msg.
    ENDIF.
  ELSEIF rb_log IS NOT INITIAL.
    PERFORM display_negstock_log.

  ENDIF.

END-OF-SELECTION.

*&---------------------------------------------------------------------*
*& Form f4_year
*&---------------------------------------------------------------------*
FORM f4_year.

  DATA: lt_return TYPE TABLE OF ddshretval.

  SELECT DISTINCT lfgja
    FROM mbewh
      INTO TABLE @DATA(lt_values).
  SORT lt_values BY lfgja ASCENDING.
  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield        = 'PLANT'
      dynpprog        = sy-repid
      dynpnr          = sy-dynnr
      dynprofield     = 'SO_BWKEY-LOW'
      value_org       = 'S'
    TABLES
      value_tab       = lt_values
      return_tab      = lt_return
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form f4_monat
*&---------------------------------------------------------------------*
FORM f4_monat.

  DATA: lt_return TYPE TABLE OF ddshretval.

  SELECT DISTINCT lfmon
    FROM mbewh
      INTO TABLE @DATA(lt_values).
  SORT lt_values BY lfmon ASCENDING.
  CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
    EXPORTING
      retfield        = 'PLANT'
      dynpprog        = sy-repid
      dynpnr          = sy-dynnr
      dynprofield     = 'SO_BWKEY-LOW'
      value_org       = 'S'
    TABLES
      value_tab       = lt_values
      return_tab      = lt_return
    EXCEPTIONS
      parameter_error = 1
      no_values_found = 2
      OTHERS          = 3.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form check_selection_screen
*&---------------------------------------------------------------------*
FORM check_selection_screen.

  IF rb_log IS INITIAL AND pa_bukrs IS INITIAL.
    MESSAGE TEXT-e01 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

  IF pa_year IS INITIAL.
    MESSAGE TEXT-e05 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

  IF pa_monat IS INITIAL.
    MESSAGE TEXT-e06 TYPE 'S' DISPLAY LIKE 'E'.
    LEAVE LIST-PROCESSING.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_data_mpc
*&---------------------------------------------------------------------*
*& Retrieves negative stock situations and, when in adjustment mode,
*& searches for positive stock with same model/part/color.
*& Uses MBEW for current period, MBEWH + MBEW fallback for past periods.
*&---------------------------------------------------------------------*
FORM get_data_mpc USING gv_adj TYPE c.

  DATA: lv_qty_par TYPE menge_d,
        lt_mbew    TYPE tty_cds_stock,
        ls_neg_adj TYPE zcds_neg_stock_st_mbew.

  IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
    SELECT *
      FROM zcds_neg_stock( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @pa_bukrs )
        INTO TABLE @DATA(lt_mbewh)
        WHERE quantity <> 0
          AND matnr IN @so_matnr
          AND bwkey NOT IN @gr_bwkey_excl
          AND bklas IN @gr_bklas_incl.
  ELSE.
    SELECT *
      FROM zcds_neg_stock_st( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @pa_bukrs )
       INTO TABLE @lt_mbewh
       WHERE matnr IN @so_matnr
         AND bwkey NOT IN @gr_bwkey_excl
         AND bklas IN @gr_bklas_incl.

    " MBEW fallback: materials not in MBEWH or with qty=0 in MBEWH
    SELECT *
      FROM zcds_neg_stock_curr( p_bukrs = @pa_bukrs )
        INTO TABLE @DATA(lt_mbew_init)
*        WHERE quantity <> 0
          WHERE matnr IN @so_matnr
          AND bwkey NOT IN @gr_bwkey_excl
          AND bklas IN @gr_bklas_incl.

    DATA lt_matnr_init TYPE RANGE OF matnr.
    lt_matnr_init = VALUE #( FOR ls_m IN lt_mbewh
                             ( sign = 'I' option = 'EQ' low = ls_m-matnr ) ).
    IF lt_matnr_init IS NOT INITIAL.
      DELETE lt_mbew_init WHERE matnr IN lt_matnr_init.
    ENDIF.

    lt_mbewh = VALUE #( BASE lt_mbewh FOR ls_row IN lt_mbew_init
                        ( CORRESPONDING #( ls_row ) ) ).
  ENDIF.

  LOOP AT lt_mbewh ASSIGNING FIELD-SYMBOL(<fs_mbewh>).
    IF <fs_mbewh>-quantity < 0.

      IF gv_adj = abap_false.
        MOVE-CORRESPONDING <fs_mbewh> TO gs_neg.
        APPEND gs_neg TO gt_neg.
        CLEAR gs_neg.

      ELSEIF gv_adj = abap_true.
        MOVE-CORRESPONDING <fs_mbewh> TO gs_neg_adj.
        gs_neg_adj-quantity_start = <fs_mbewh>-quantity.
        gs_neg_adj-quantity_end   = <fs_mbewh>-quantity.
        gs_neg_adj-zzmodel        = <fs_mbewh>-zzmodel.
        gs_neg_adj-zzparte        = <fs_mbewh>-zzparte.
        gs_neg_adj-zzcodcolor     = <fs_mbewh>-zzcodcolor.
        APPEND gs_neg_adj TO gt_neg_adj.
        CLEAR gs_neg_adj.
      ENDIF.
    ENDIF.
  ENDLOOP.

  IF gv_adj = abap_true.
    IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
      SELECT *
        FROM zcds_neg_stock_st_mbew( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @pa_bukrs )
          FOR ALL ENTRIES IN @gt_neg_adj
            WHERE quantity > 0
              AND zzmodel    = @gt_neg_adj-zzmodel
              AND zzparte    = @gt_neg_adj-zzparte
              AND zzcodcolor = @gt_neg_adj-zzcodcolor
              AND bwkey      = @gt_neg_adj-bwkey
              AND bwkey NOT IN @gr_bwkey_excl
              AND bklas IN @gr_bklas_incl
                INTO TABLE @DATA(lt_mbewh_adj).
    ELSE.
      SELECT *
        FROM zcds_neg_stock_st( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @pa_bukrs )
          FOR ALL ENTRIES IN @gt_neg_adj
*            WHERE quantity > 0
              WHERE zzmodel    = @gt_neg_adj-zzmodel
              AND zzparte    = @gt_neg_adj-zzparte
              AND zzcodcolor = @gt_neg_adj-zzcodcolor
              AND bwkey      = @gt_neg_adj-bwkey
              AND bwkey NOT IN @gr_bwkey_excl
              AND bklas IN @gr_bklas_incl
          INTO TABLE @lt_mbewh_adj.
    ENDIF.

    IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
      LOOP AT lt_mbewh ASSIGNING <fs_mbewh> WHERE quantity > 0.
        MOVE-CORRESPONDING <fs_mbewh> TO ls_neg_adj.
        ls_neg_adj-zzmodel    = <fs_mbewh>-zzmodel.
        ls_neg_adj-zzparte    = <fs_mbewh>-zzparte.
        ls_neg_adj-zzcodcolor = <fs_mbewh>-zzcodcolor.
        APPEND ls_neg_adj TO lt_mbewh_adj.
        CLEAR ls_neg_adj.
      ENDLOOP.
    ELSE.
      PERFORM get_data_mbew CHANGING lt_mbew
                                      lt_mbewh_adj.
    ENDIF.

    DELETE lt_mbewh_adj WHERE quantity <= 0.
    SORT lt_mbewh_adj BY zzmodel zzparte zzcodcolor ASCENDING.

    lt_mbewh_adj = VALUE #( BASE lt_mbewh_adj FOR ls_rows IN lt_mbew
                            ( CORRESPONDING #( ls_rows ) ) ).
    DELETE lt_mbewh_adj WHERE quantity <= 0.
    LOOP AT gt_neg_adj ASSIGNING FIELD-SYMBOL(<fs_neg_adj>).

      LOOP AT lt_mbewh_adj ASSIGNING FIELD-SYMBOL(<fs_mbewh_adj>)
        WHERE zzmodel    = <fs_neg_adj>-zzmodel
          AND zzparte    = <fs_neg_adj>-zzparte
          AND zzcodcolor = <fs_neg_adj>-zzcodcolor
          AND bwkey      = <fs_neg_adj>-bwkey.

        IF <fs_mbewh_adj>-quantity <= 0.
          CONTINUE.
        ENDIF.
        IF <fs_neg_adj>-quantity_end < 0.

          <fs_neg_adj>-matnr_de = <fs_mbewh_adj>-matnr.

          MOVE-CORRESPONDING <fs_mbewh_adj> TO gs_pos_adj.
          gs_pos_adj-quantity_start = <fs_mbewh_adj>-quantity.
          gs_pos_adj-zzmodel        = <fs_mbewh_adj>-zzmodel.
          gs_pos_adj-zzparte        = <fs_mbewh_adj>-zzparte.
          gs_pos_adj-matnr_de       = <fs_neg_adj>-matnr.

          IF abs( <fs_neg_adj>-quantity_end ) <= abs( <fs_mbewh_adj>-quantity ).
            <fs_mbewh_adj>-quantity -= abs( <fs_neg_adj>-quantity_end ).
            <fs_neg_adj>-quantity_end = 0.
          ELSE.
            <fs_neg_adj>-quantity_end += <fs_mbewh_adj>-quantity.
            <fs_mbewh_adj>-quantity = 0.
          ENDIF.
          gs_pos_adj-bwkey_de = <fs_neg_adj>-bwkey.
          gs_pos_adj-quantity_end = <fs_mbewh_adj>-quantity.

          APPEND gs_pos_adj TO gt_pos_adj.
          CLEAR gs_pos_adj.
        ELSE.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_data_mp
*&---------------------------------------------------------------------*
*& Searches for positive stock with same model/part (ignoring color)
*& to compensate remaining negative stock.
*&---------------------------------------------------------------------*
FORM get_data_mp USING gv_adj TYPE c.

  DATA: lt_mbew TYPE tty_cds_stock.
  IF gv_adj = abap_true.
    IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
      SELECT *
        FROM zcds_neg_stock_st_mbew( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @pa_bukrs )
          FOR ALL ENTRIES IN @gt_neg_adj
            WHERE quantity > 0
              AND zzmodel = @gt_neg_adj-zzmodel
              AND zzparte = @gt_neg_adj-zzparte
              AND bwkey   = @gt_neg_adj-bwkey
                INTO TABLE @DATA(lt_mbewh_adj).
    ELSE.
      SELECT *
        FROM zcds_neg_stock_st( p_year = @pa_year, p_period = @pa_monat, p_bukrs = @pa_bukrs )
          FOR ALL ENTRIES IN @gt_neg_adj
*            WHERE quantity > 0
              WHERE zzmodel = @gt_neg_adj-zzmodel
              AND zzparte = @gt_neg_adj-zzparte
              AND bwkey   = @gt_neg_adj-bwkey
                INTO TABLE @lt_mbewh_adj.
    ENDIF.

    IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
    ELSE.
      PERFORM get_data_mbew CHANGING lt_mbew
                                      lt_mbewh_adj.
    ENDIF.

    lt_mbewh_adj = VALUE #( BASE lt_mbewh_adj FOR ls_rows IN lt_mbew
                            ( CORRESPONDING #( ls_rows ) ) ).

    PERFORM update_mbew USING gt_pos_adj
                        CHANGING lt_mbewh_adj.

    SORT lt_mbewh_adj BY zzmodel zzparte ASCENDING.

    LOOP AT gt_neg_adj ASSIGNING FIELD-SYMBOL(<fs_neg_adj>).
      LOOP AT lt_mbewh_adj ASSIGNING FIELD-SYMBOL(<fs_mbewh_adj>) WHERE zzmodel = <fs_neg_adj>-zzmodel
                                                                    AND zzparte = <fs_neg_adj>-zzparte
                                                                    AND bwkey   = <fs_neg_adj>-bwkey.
        IF <fs_mbewh_adj>-quantity <= 0.
          CONTINUE.
        ENDIF.
        IF <fs_neg_adj>-quantity_end < 0.
          <fs_neg_adj>-matnr_de = <fs_mbewh_adj>-matnr.

          MOVE-CORRESPONDING <fs_mbewh_adj> TO gs_pos_adj.
          gs_pos_adj-quantity_start = <fs_mbewh_adj>-quantity.
          gs_pos_adj-zzmodel        = <fs_mbewh_adj>-zzmodel.
          gs_pos_adj-zzparte        = <fs_mbewh_adj>-zzparte.
          gs_pos_adj-matnr_de       = <fs_neg_adj>-matnr.

          IF abs( <fs_neg_adj>-quantity_end ) <= abs( <fs_mbewh_adj>-quantity ).
            <fs_mbewh_adj>-quantity -= abs( <fs_neg_adj>-quantity_end ).
            <fs_neg_adj>-quantity_end = 0.
          ELSE.
            <fs_neg_adj>-quantity_end = <fs_neg_adj>-quantity_end + <fs_mbewh_adj>-quantity.
            <fs_mbewh_adj>-quantity = 0.
          ENDIF.

          gs_pos_adj-bwkey_de = <fs_neg_adj>-bwkey.
          gs_pos_adj-quantity_end = <fs_mbewh_adj>-quantity.

          APPEND gs_pos_adj TO gt_pos_adj.
          CLEAR gs_pos_adj.
        ELSE.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form output
*&---------------------------------------------------------------------*
FORM output USING gv_adj TYPE c.
  DATA: lo_alv TYPE REF TO cl_salv_table.

  IF gv_adj = abap_false.

    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = lo_alv
      CHANGING
        t_table      = gt_neg ).

  ELSE.

    SORT gt_salv_adj BY plant_neg material_neg pos ASCENDING.

    cl_salv_table=>factory(
      IMPORTING
        r_salv_table = lo_alv
      CHANGING
        t_table      = gt_salv_adj ).

  ENDIF.

  lo_alv->get_display_settings( )->set_list_header( 'Negative Stock' ).
  lo_alv->get_display_settings( )->set_striped_pattern( abap_true ).

  lo_alv->set_screen_status(
    pfstatus = 'ZSTATUS'
    report   = sy-repid ).

  lo_alv->get_columns( )->set_optimize( ).
  DATA(lo_columns) = lo_alv->get_columns( ).
  PERFORM column_order CHANGING lo_columns.
  PERFORM set_technical_columns CHANGING lo_columns.

  DATA: lo_column    TYPE REF TO cl_salv_column_table,
        ls_color     TYPE lvc_s_colo,
        lv_col_red   TYPE lvc_fname,
        lv_col_green TYPE lvc_fname.

  IF gv_adj = abap_false.
    lv_col_red   = 'MATNR'.
    lv_col_green = 'MATNR_DE'.
  ELSE.
    lv_col_red   = 'MATERIAL_NEG'.
    lv_col_green = 'MATERIAL_POS'.
  ENDIF.

  TRY.
      lo_column ?= lo_columns->get_column( lv_col_red ).
      ls_color = VALUE #( col = 6 int = 1 inv = 0 ).
      lo_column->set_color( ls_color ).
    CATCH cx_salv_not_found.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( lv_col_green ).
      ls_color = VALUE #( col = 5 int = 1 inv = 0 ).
      lo_column->set_color( ls_color ).
    CATCH cx_salv_not_found.
  ENDTRY.

  lo_alv->get_functions( )->set_all( abap_true ).
  DATA(lo_layout) = lo_alv->get_layout( ).
  lo_layout->set_key( VALUE salv_s_layout_key( report = sy-repid ) ).
  lo_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).

  lo_alv->display( ).

ENDFORM.

*&---------------------------------------------------------------------*
*& Form goods_movement
*&---------------------------------------------------------------------*
FORM goods_movement USING gt_stock_adj TYPE tty_stock_adj
                          gv_pos       TYPE c
                          rb_init      TYPE c.

  DATA: ls_header   TYPE bapi2017_gm_head_01,
        ls_code     TYPE bapi2017_gm_code,
        lv_date     TYPE sy-datum,
        lt_item     TYPE TABLE OF bapi2017_gm_item_create,
        ls_item     TYPE bapi2017_gm_item_create,
        lv_type     TYPE bwart,
        lt_return   TYPE TABLE OF bapiret2,
        ls_negstock TYPE zco_negstock,
        ls_last_mov TYPE ty_temp_qty,
        lv_mblnr    TYPE mblnr.

  CLEAR: ls_code, lv_date.

  IF gv_pos = abap_true.
    ls_code-gm_code = '06'.
    lv_type         = '9N0'.
  ENDIF.

  IF rb_init IS INITIAL.

    CONCATENATE pa_year pa_monat '01' INTO lv_date.

    CALL FUNCTION 'LAST_DAY_OF_MONTHS'
      EXPORTING
        day_in            = lv_date
      IMPORTING
        last_day_of_month = lv_date
      EXCEPTIONS
        day_in_no_date    = 1
        OTHERS            = 2.

  ELSE.

    DATA: lv_next_month TYPE mbewh-lfmon,
          lv_year       TYPE mbewh-lfgja.

    lv_next_month = COND #( WHEN pa_monat = 12 THEN 1 ELSE pa_monat + 1 ).
    lv_year       = COND #( WHEN pa_monat = 12 THEN pa_year + 1 ELSE pa_year ).

    CONCATENATE lv_year lv_next_month '01' INTO lv_date.

    SELECT *
      FROM zco_negstock
        FOR ALL ENTRIES IN @gt_stock_adj
          WHERE mblnr = @gt_stock_adj-mblnr_n
            AND bukrs = @pa_bukrs
              INTO TABLE @DATA(lt_negstock_values).

  ENDIF.

  SELECT DISTINCT werks AS plant,
                  rcntr AS kostl
    FROM zco_revcdc_pr
    INTO TABLE @DATA(lt_kostl)
    FOR ALL ENTRIES IN @gt_stock_adj
    WHERE werks = @gt_stock_adj-bwkey.

  SELECT DISTINCT werks,
                  lgort
    FROM t001l
    INTO TABLE @DATA(lt_lgort)
    FOR ALL ENTRIES IN @gt_stock_adj
    WHERE werks = @gt_stock_adj-bwkey.

  LOOP AT gt_stock_adj INTO DATA(ls_stock_adj)
       GROUP BY ( matnr_de = ls_stock_adj-matnr_de
                  bwkey_de = ls_stock_adj-bwkey_de )
       ASSIGNING FIELD-SYMBOL(<lfs_group_matneg>).

    CLEAR ls_last_mov.
    DATA(lv_cnt_group) = 0.

    LOOP AT GROUP <lfs_group_matneg>
         ASSIGNING FIELD-SYMBOL(<fs_stock_adj>).

      CLEAR: ls_header, ls_item, lt_item, lv_mblnr.
      lv_cnt_group += 1.

      ls_header-pstng_date = lv_date.
      ls_header-doc_date   = lv_date.
      CONCATENATE <fs_stock_adj>-matnr
                  '-'
                  pa_monat
                  '-'
                  pa_year
             INTO ls_header-header_txt.

      ls_item-material_long = <fs_stock_adj>-matnr.
      ls_item-move_mat_long = <fs_stock_adj>-matnr_de.
      ls_item-entry_qnt     = abs( <fs_stock_adj>-quantity_start
                                   - <fs_stock_adj>-quantity_end ).
      ls_item-entry_uom     = 'EA'.
      ls_item-plant         = <fs_stock_adj>-bwkey.
      ls_item-move_plant    = <fs_stock_adj>-bwkey.
      ls_item-move_type     = lv_type.

      READ TABLE lt_lgort ASSIGNING FIELD-SYMBOL(<fs_lgort>)
           WITH KEY werks = <fs_stock_adj>-bwkey.
      IF sy-subrc = 0.
        ls_item-stge_loc   = <fs_lgort>-lgort.
        ls_item-move_stloc = <fs_lgort>-lgort.
      ENDIF.

      READ TABLE lt_kostl ASSIGNING FIELD-SYMBOL(<fs_kostl>)
           WITH KEY plant = <fs_stock_adj>-bwkey.
      IF sy-subrc = 0.
        ls_item-costcenter = <fs_kostl>-kostl.
      ENDIF.

      APPEND ls_item TO lt_item.

      CALL FUNCTION 'BAPI_GOODSMVT_CREATE'
        EXPORTING
          goodsmvt_header  = ls_header
          goodsmvt_code    = ls_code
        IMPORTING
          materialdocument = lv_mblnr
        TABLES
          goodsmvt_item    = lt_item
          return           = lt_return.

      READ TABLE lt_return ASSIGNING FIELD-SYMBOL(<fs_return>)
           WITH KEY type = 'E'.

      IF sy-subrc = 0.
        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
        COMMIT WORK AND WAIT.

      ELSE.

        IF fl_test = abap_true.
          CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
        ELSE.
          CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
            EXPORTING
              wait = 'X'.
        ENDIF.

        COMMIT WORK AND WAIT.

        IF rb_init <> abap_true.

          MOVE-CORRESPONDING ls_item TO ls_negstock.
          ls_negstock-plant_neg  = ls_item-plant.
          ls_negstock-bukrs      = pa_bukrs.
          ls_negstock-mblnr      = lv_mblnr.
          ls_negstock-lfgja      = pa_year.
          ls_negstock-lfmon      = pa_monat.
          ls_negstock-pstng_date = ls_header-pstng_date.
          ls_negstock-doc_date   = ls_header-doc_date.

          ls_negstock-material_pos = lt_item[ 1 ]-material_long.
          ls_negstock-material_neg = VALUE #( lt_item[ 1 ]-move_mat_long OPTIONAL ).

          DATA(ls_pos_adj_data) = VALUE #( gt_pos_adj[ matnr    = ls_negstock-material_pos
                                                       matnr_de = ls_negstock-material_neg
                                                       bwkey    = ls_negstock-plant_neg ] OPTIONAL ).
          ls_negstock-quantity_pos_av  = ls_pos_adj_data-quantity_start.
          ls_negstock-quantity_pos_mov = lt_item[ 1 ]-entry_qnt.
          ls_negstock-quantity_pos_res = ls_pos_adj_data-quantity_end.

          ls_negstock-plant_neg = <fs_stock_adj>-bwkey_de.

          ls_negstock-quantity_neg_i =
            VALUE #( gt_neg_adj[
                        matnr = ls_negstock-material_neg
                        bwkey = <fs_stock_adj>-bwkey_de ]-quantity_start OPTIONAL ).

          ls_negstock-quantity_neg_par =
            COND #( WHEN ls_last_mov IS INITIAL THEN ls_negstock-quantity_neg_i
                    ELSE ( ls_last_mov-qty_par + ls_last_mov-qty_mov ) ).

          ls_negstock-quantity_neg_res =
            COND #( WHEN abs( ls_negstock-quantity_pos_mov ) > abs( ls_negstock-quantity_neg_par ) THEN 0
                    ELSE ls_negstock-quantity_neg_par + ls_negstock-quantity_pos_mov ).

          ls_negstock-stdprice_neg = VALUE #( gt_neg_adj[ matnr = ls_negstock-material_neg
                                                          bwkey = <fs_stock_adj>-bwkey_de ]-stdprice OPTIONAL ).
          ls_negstock-stdprice_pos = ls_pos_adj_data-stdprice.

          ls_negstock-tot_price_neg =
              ls_negstock-stdprice_neg * ls_negstock-quantity_neg_par.

          ls_negstock-tot_price_pos =
              ls_negstock-stdprice_pos * ls_negstock-quantity_pos_mov.

          ls_negstock-delta_tot =
              ( ls_negstock-stdprice_neg - ls_negstock-stdprice_pos ) * ls_negstock-quantity_pos_mov.

          ls_negstock-ztest_mode = fl_test.
          ls_negstock-pos        = lv_cnt_group.

          CLEAR ls_last_mov.
          ls_last_mov-material_neg = ls_negstock-material_neg.
          ls_last_mov-material_pos = ls_negstock-material_pos.
          ls_last_mov-qty_mov      = ls_negstock-quantity_pos_mov.
          ls_last_mov-qty_par      = ls_negstock-quantity_neg_par.
          ls_last_mov-bwkey        = <fs_stock_adj>-bwkey.

          IF fl_test = abap_true.
            CLEAR: ls_negstock-mblnr, ls_negstock-mblnr_init.
          ENDIF.

          MODIFY zco_negstock FROM ls_negstock.
          COMMIT WORK AND WAIT.

          APPEND ls_negstock TO gt_salv_adj.
          CLEAR ls_negstock.

        ELSE.

          READ TABLE lt_negstock_values ASSIGNING FIELD-SYMBOL(<fs_negstock>)
               WITH KEY mblnr        = <fs_stock_adj>-mblnr_n
                        material_neg = <fs_stock_adj>-matnr
                        material_pos = <fs_stock_adj>-matnr_de.
          IF sy-subrc = 0.

            <fs_negstock>-init_stock = abap_true.
            <fs_negstock>-mblnr_init = lv_mblnr.
            IF fl_test = abap_true.
              CLEAR: <fs_negstock>-mblnr, <fs_negstock>-mblnr_init.
            ENDIF.
            MODIFY zco_negstock FROM <fs_negstock>.
            COMMIT WORK AND WAIT.

            APPEND <fs_negstock> TO gt_salv_adj.
          ENDIF.

        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_ccst
*&---------------------------------------------------------------------*
FORM get_ccst USING fs_neg_adj TYPE ty_stock_adj.

  SELECT SINGLE *
    FROM zcds_ccst_stock( p_lfmon = @pa_monat, p_lfgja = @pa_year, p_bwkey = @fs_neg_adj-bwkey, p_target_ratio = 0 )
      INTO @DATA(ls_ccst_neg_stock)
        WHERE matnr = @fs_neg_adj-matnr.

  SELECT *
    FROM zcds_ccst_stock( p_lfmon = @pa_monat, p_lfgja = @pa_year, p_bwkey = @fs_neg_adj-bwkey, p_target_ratio = @ls_ccst_neg_stock-ratio )
      INTO TABLE @DATA(lt_ccst_stock)
        WHERE matnr <> @fs_neg_adj-matnr.
  SORT lt_ccst_stock BY ratio_diff ASCENDING.

  LOOP AT lt_ccst_stock ASSIGNING FIELD-SYMBOL(<fs_ccst_stock>).
    IF <fs_ccst_stock>-quantity > 0.
      IF fs_neg_adj-quantity_end < 0.
        fs_neg_adj-matnr_de = <fs_ccst_stock>-matnr.
        IF abs( fs_neg_adj-quantity_end ) <= abs( <fs_ccst_stock>-quantity ).
          DATA(lv_quantity_end_neg) = fs_neg_adj-quantity_end.
          fs_neg_adj-quantity_end = 0.
        ELSE.
          fs_neg_adj-quantity_end = fs_neg_adj-quantity_end + <fs_ccst_stock>-quantity.
          lv_quantity_end_neg = fs_neg_adj-quantity_end.
        ENDIF.
        MOVE-CORRESPONDING <fs_ccst_stock> TO gs_pos_adj.
        gs_pos_adj-quantity_start = <fs_ccst_stock>-quantity.
        gs_pos_adj-matnr_de = fs_neg_adj-matnr.
        IF fs_neg_adj-quantity_end = 0.
          gs_pos_adj-quantity_end = gs_pos_adj-quantity_start + lv_quantity_end_neg.
        ELSE.
          gs_pos_adj-quantity_end = 0.
        ENDIF.
        APPEND gs_pos_adj TO gt_pos_adj.
        CLEAR gs_pos_adj.
      ENDIF.
    ENDIF.
  ENDLOOP.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_ccst_2
*&---------------------------------------------------------------------*
*& Cross-cost-center stock search. Uses MBEW for current period,
*& MBEWH + MBEW fallback for past periods. No MATACTVAL.
*&---------------------------------------------------------------------*
FORM get_ccst_2 USING fs_neg_adj TYPE ty_stock_adj.
  DATA: lt_pos_adj_temp TYPE TABLE OF ty_stock_adj,
        lv_prev_month   TYPE poper,
        lv_prev_year    TYPE gjahr.
  lv_prev_month = ( pa_monat + 10 ) MOD 12 + 1.
  lv_prev_year  = COND #( WHEN pa_monat = 1 THEN pa_year - 1 ELSE pa_year ).

  lt_pos_adj_temp = gt_pos_adj.

  DATA lv_target_ratio TYPE zcds_ccst_stock_mbew-ratio.
  lv_target_ratio = CONV #( VALUE #( gt_neg_adj[ matnr = fs_neg_adj-matnr
                                                 bwkey = fs_neg_adj-bwkey ]-stdprice OPTIONAL ) ).

  IF lv_target_ratio IS INITIAL.
    IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
      SELECT SINGLE stdprice
        FROM zcds_ccst_stock_mbew( p_lfmon = @pa_monat, p_lfgja = @pa_year, p_bwkey = @fs_neg_adj-bwkey, p_target_ratio = 0 )
          INTO @lv_target_ratio
            WHERE matnr = @fs_neg_adj-matnr
              AND bwkey NOT IN @gr_bwkey_excl
              AND bklas IN @gr_bklas_incl.
    ELSE.
      SELECT SINGLE stdprice
        FROM zcds_ccst_stock( p_lfmon = @pa_monat, p_lfgja = @pa_year, p_bwkey = @fs_neg_adj-bwkey, p_target_ratio = 0 )
          INTO @lv_target_ratio
            WHERE matnr = @fs_neg_adj-matnr
              AND bwkey NOT IN @gr_bwkey_excl
              AND bklas IN @gr_bklas_incl.
    ENDIF.
  ENDIF.

  IF pa_monat = sy-datum+4(2) AND pa_year = sy-datum+0(4).
    SELECT *
      FROM zcds_ccst_stock_mbew( p_lfmon = @pa_monat, p_lfgja = @pa_year, p_bwkey = @fs_neg_adj-bwkey, p_target_ratio = @lv_target_ratio )
        INTO TABLE @DATA(lt_ccst_stock)
          WHERE quantity <> 0
            AND matnr <> @fs_neg_adj-matnr
            AND bwkey NOT IN @gr_bwkey_excl
            AND bklas IN @gr_bklas_incl.
  ELSE.
    SELECT *
      FROM zcds_ccst_stock( p_lfmon = @pa_monat, p_lfgja = @pa_year, p_bwkey = @fs_neg_adj-bwkey, p_target_ratio = @lv_target_ratio )
        INTO TABLE @lt_ccst_stock
*          WHERE quantity <> 0
            WHERE matnr <> @fs_neg_adj-matnr
            AND bwkey NOT IN @gr_bwkey_excl
            AND bklas IN @gr_bklas_incl.
    SELECT *
      FROM zcds_neg_stock_curr( p_bukrs = @pa_bukrs )
        INTO TABLE @DATA(lt_mbew_ccst)
          WHERE quantity > 0
            AND bwkey  = @fs_neg_adj-bwkey
            AND matnr <> @fs_neg_adj-matnr
            AND bwkey NOT IN @gr_bwkey_excl
            AND bklas IN @gr_bklas_incl.
  ENDIF.

  DATA: lt_matnr TYPE RANGE OF matnr.

  lt_matnr = VALUE #( FOR ls_mbewh IN lt_ccst_stock
*                      WHERE ( quantity <> 0 )
                      ( sign   = 'I'
                        option = 'EQ'
                        low    = ls_mbewh-matnr ) ).

  lt_matnr = VALUE #( BASE lt_matnr
                      FOR ls_neg IN gt_neg_adj
                      WHERE ( bwkey = fs_neg_adj-bwkey )
                      ( sign   = 'I'
                        option = 'EQ'
                        low    = ls_neg-matnr ) ).

  DELETE lt_mbew_ccst WHERE matnr IN lt_matnr.

  LOOP AT lt_mbew_ccst INTO DATA(ls_mbew_ccst_row).
    APPEND INITIAL LINE TO lt_ccst_stock ASSIGNING FIELD-SYMBOL(<fs_new_ccst>).
    MOVE-CORRESPONDING ls_mbew_ccst_row TO <fs_new_ccst>.
    <fs_new_ccst>-ratio_diff = abs( ls_mbew_ccst_row-stdprice - lv_target_ratio ).
  ENDLOOP.

  SORT lt_ccst_stock BY ratio_diff ASCENDING.
  SORT lt_pos_adj_temp BY matnr bwkey quantity_end ASCENDING.

  LOOP AT lt_ccst_stock ASSIGNING FIELD-SYMBOL(<fs_ccst_stock>)
    WHERE quantity > 0
      AND bwkey = <fs_neg_adj>-bwkey.

    IF gt_pos_adj IS NOT INITIAL.
      READ TABLE lt_pos_adj_temp WITH KEY matnr = <fs_ccst_stock>-matnr
                                          bwkey = <fs_ccst_stock>-bwkey
                                 INTO DATA(ls_upd_quantity).
      IF sy-subrc = 0.
        <fs_ccst_stock>-quantity = ls_upd_quantity-quantity_end.
      ENDIF.
    ENDIF.
    IF <fs_ccst_stock>-quantity = 0.
      CONTINUE.
    ENDIF.
    IF fs_neg_adj-quantity_end < 0.
      fs_neg_adj-matnr_de = <fs_ccst_stock>-matnr.

      MOVE-CORRESPONDING <fs_ccst_stock> TO gs_pos_adj.
      gs_pos_adj-quantity_start = <fs_ccst_stock>-quantity.
      gs_pos_adj-matnr_de = fs_neg_adj-matnr.

      IF abs( fs_neg_adj-quantity_end ) <= abs( <fs_ccst_stock>-quantity ).
        <fs_ccst_stock>-quantity -= abs( fs_neg_adj-quantity_end ).
        fs_neg_adj-quantity_end = 0.
      ELSE.
        fs_neg_adj-quantity_end = fs_neg_adj-quantity_end + <fs_ccst_stock>-quantity.
        <fs_ccst_stock>-quantity = 0.
      ENDIF.

      gs_pos_adj-quantity_end = <fs_ccst_stock>-quantity.
      gs_pos_adj-bwkey_de = <fs_neg_adj>-bwkey.
      gs_pos_adj-matnr_de = <fs_neg_adj>-matnr.
      gs_pos_adj-bwkey_de = <fs_neg_adj>-bwkey.
      APPEND gs_pos_adj TO gt_pos_adj.
      CLEAR gs_pos_adj.
    ELSE.
      EXIT.
    ENDIF.

  ENDLOOP.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form init
*&---------------------------------------------------------------------*
FORM init.

  DATA lv_date TYPE sy-datum.

  CALL FUNCTION 'MONTH_PLUS_DETERMINE'
    EXPORTING
      months  = -1
      olddate = sy-datum
    IMPORTING
      newdate = lv_date.
  SELECT *
    FROM zco_negstock
      INTO TABLE @DATA(lt_stock)
        WHERE lfgja = @lv_date(4)
          AND lfmon = @lv_date+4(2)
          AND material_neg IN @so_matnr
          AND init_stock = @abap_false
          AND ztest_mode = @abap_false
          AND bukrs = @pa_bukrs.
  CLEAR gt_neg_adj.
  LOOP AT lt_stock ASSIGNING FIELD-SYMBOL(<fs_stock>).
    gs_neg_adj-matnr        = <fs_stock>-material_neg.
    gs_neg_adj-matnr_de     = <fs_stock>-material_pos.
    gs_neg_adj-bukrs        = <fs_stock>-bukrs.
    gs_neg_adj-ref_year     = <fs_stock>-lfgja.
    gs_neg_adj-period       = <fs_stock>-lfmon.
    gs_neg_adj-bwkey        = <fs_stock>-plant_neg.
    gs_neg_adj-quantity_end = <fs_stock>-quantity_pos_mov.
    gs_neg_adj-lgort        = <fs_stock>-move_stloc.
    gs_neg_adj-mblnr_n      = <fs_stock>-mblnr.
    APPEND gs_neg_adj TO gt_neg_adj.
    CLEAR gs_neg_adj.
  ENDLOOP.

  gv_pos = abap_true.
  IF gt_neg_adj IS NOT INITIAL.
    CLEAR gt_salv_adj.
  ENDIF.
  PERFORM goods_movement USING gt_neg_adj
                               gv_pos
                               'X'.

ENDFORM.

FORM check_timestamp USING iv_bukrs TYPE t001-bukrs.
  DATA: lv_tzone         TYPE tznzone,
        lv_utc_ts        TYPE timestampl,
        lv_loc_ts        TYPE timestampl,
        lv_time          TYPE t,
        lv_time_jobstart TYPE t,
        lv_time_jobend   TYPE t,
        lv_date          TYPE d,
        lv_msg           TYPE string.
  lv_time_jobstart = 000000.
  lv_time_jobend = 040000.
  SELECT SINGLE adrc~time_zone
    INTO @lv_tzone
    FROM adrc
    INNER JOIN t001 AS t ON t~adrnr = adrc~addrnumber
    WHERE t~bukrs = @iv_bukrs.
  IF sy-subrc = 0.
    GET TIME STAMP FIELD lv_utc_ts.

    CONVERT TIME STAMP lv_utc_ts
      TIME ZONE lv_tzone
      INTO DATE lv_date TIME lv_time.

    IF NOT lv_time BETWEEN lv_time_jobstart AND lv_time_jobend.
      lv_msg = TEXT-e09.
      WRITE: / lv_msg.
      MESSAGE 'Non sei autorizzato a visualizzare questo BUKRS' TYPE 'E'.
    ENDIF.

  ENDIF.
ENDFORM.

FORM update_mbew  USING    gt_pos_adj TYPE tty_stock_adj
                  CHANGING pt_mbewh_adj TYPE tty_cds_stock.

  DATA: lt_mbew_grouped TYPE tty_cds_stock.

  LOOP AT pt_mbewh_adj ASSIGNING FIELD-SYMBOL(<lfs_src>)
       GROUP BY ( matnr = <lfs_src>-matnr
                  bwkey = <lfs_src>-bwkey )
       ASSIGNING FIELD-SYMBOL(<lfs_group>).
    DATA(ls_line) = VALUE #( pt_mbewh_adj[ matnr = <lfs_group>-matnr
                                           bwkey = <lfs_group>-bwkey ] ).
    ls_line-quantity = 0.
    LOOP AT GROUP <lfs_group> ASSIGNING FIELD-SYMBOL(<lfs_member>).
      ls_line-quantity = ls_line-quantity + <lfs_member>-quantity.
    ENDLOOP.
    APPEND ls_line TO lt_mbew_grouped.
  ENDLOOP.

  pt_mbewh_adj = lt_mbew_grouped.

  LOOP AT gt_pos_adj ASSIGNING FIELD-SYMBOL(<lfs_adj>).
    READ TABLE pt_mbewh_adj WITH KEY matnr = <lfs_adj>-matnr
                                     bwkey = <lfs_adj>-bwkey
                            ASSIGNING FIELD-SYMBOL(<lfs_mbew>).
    IF sy-subrc = 0.
      <lfs_mbew>-quantity = <lfs_adj>-quantity_end.
    ENDIF.
  ENDLOOP.

  DELETE pt_mbewh_adj WHERE quantity <= 0.
ENDFORM.

FORM set_technical_columns USING ir_columns TYPE REF TO cl_salv_columns_table.

  DATA lr_column TYPE REF TO cl_salv_column.

  TRY.
      lr_column = ir_columns->get_column( 'MANDT' ).
      lr_column->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.                            "#EC NO_HANDLER
  ENDTRY.
  IF fl_test = abap_true.
    TRY.
        lr_column = ir_columns->get_column( 'MBLNR' ).
        lr_column->set_technical( if_salv_c_bool_sap=>true ).
      CATCH cx_salv_not_found.                          "#EC NO_HANDLER
    ENDTRY.
  ENDIF.

  TRY.
      lr_column = ir_columns->get_column( 'PSTNG_DATE' ).
      lr_column->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.                            "#EC NO_HANDLER
  ENDTRY.

  TRY.
      lr_column = ir_columns->get_column( 'INIT_STOCK' ).
      lr_column->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.                            "#EC NO_HANDLER
  ENDTRY.
ENDFORM.

FORM column_order CHANGING lo_columns TYPE REF TO cl_salv_columns_table.

  DATA lo_column TYPE REF TO cl_salv_column.
  IF rb_adj = abap_true.
    TRY.

        lo_columns->set_column_position( columnname = 'ZTEST_MODE'       position = 1 ).
        lo_columns->set_column_position( columnname = 'BUKRS'            position = 2 ).
        lo_columns->set_column_position( columnname = 'PLANT_NEG'        position = 3 ).
        lo_columns->set_column_position( columnname = 'LFGJA'            position = 4 ).
        lo_columns->set_column_position( columnname = 'LFMON'            position = 5 ).
        lo_columns->set_column_position( columnname = 'PSTNG_DATE'       position = 6 ).
        lo_columns->set_column_position( columnname = 'DOC_DATE'         position = 7 ).
        lo_columns->set_column_position( columnname = 'MOVE_TYPE'        position = 8 ).
        lo_columns->set_column_position( columnname = 'MATERIAL_NEG'     position = 9 ).
        lo_columns->set_column_position( columnname = 'MBLNR'            position = 10 ).
        lo_columns->set_column_position( columnname = 'POS'              position = 11 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_NEG_I'   position = 12 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_NEG_PAR' position = 13 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_NEG_RES' position = 14 ).
        lo_columns->set_column_position( columnname = 'STDPRICE_NEG'     position = 15 ).
        lo_columns->set_column_position( columnname = 'TOT_PRICE_NEG'    position = 16 ).
        lo_columns->set_column_position( columnname = 'MATERIAL_POS'     position = 17 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_POS_AV'  position = 19 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_POS_MOV' position = 20 ).
        lo_columns->set_column_position( columnname = 'QUANTITY_POS_RES' position = 21 ).
        lo_columns->set_column_position( columnname = 'STDPRICE_POS'     position = 22 ).
        lo_columns->set_column_position( columnname = 'TOT_PRICE_POS'    position = 23 ).
        lo_columns->set_column_position( columnname = 'COSTCENTER'       position = 24 ).
        lo_columns->set_column_position( columnname = 'DELTA_TOT'        position = 25 ).
        lo_columns->set_column_position( columnname = 'MOVE_STLOC'       position = 26 ).
        lo_columns->set_column_position( columnname = 'MBLNR_INIT'       position = 27 ).
        lo_columns->set_column_position( columnname = 'INIT_STOCK'       position = 28 ).

      CATCH cx_salv_not_found INTO DATA(lx_not_found).
        MESSAGE lx_not_found->get_text( ) TYPE 'W'.
    ENDTRY.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_data_mbew
*&---------------------------------------------------------------------*
*& For past periods: reads current stock from MBEW for materials not
*& already present in MBEWH (or with qty = 0 in MBEWH, meaning the
*& material was moved in the current period).
*& This implements the doc logic: if MBEWH has no record for the
*& requested period, the material is unchanged and MBEW values apply.
*&---------------------------------------------------------------------*
FORM get_data_mbew CHANGING pt_mbew      TYPE tty_cds_stock
                            pt_mbewh_adj TYPE tty_cds_stock.
  CLEAR pt_mbew.

  SELECT *
    FROM zcds_neg_stock_curr( p_bukrs = @pa_bukrs )
      INTO TABLE @DATA(lt_mbew_curr)
      WHERE quantity > 0
        AND bwkey NOT IN @gr_bwkey_excl
        AND bklas IN @gr_bklas_incl.

  DATA lt_matnr TYPE RANGE OF matnr.
  lt_matnr = VALUE #( FOR ls_mbewh IN pt_mbewh_adj
                      ( sign   = 'I'
                        option = 'EQ'
                        low    = ls_mbewh-matnr ) ).

  lt_matnr = VALUE #( BASE lt_matnr
                      FOR ls_neg IN gt_neg_adj ( sign   = 'I'
                                                  option = 'EQ'
                                                  low    = ls_neg-matnr ) ).

  IF lt_matnr IS NOT INITIAL.
    DELETE lt_mbew_curr WHERE matnr IN lt_matnr.
  ENDIF.

  pt_mbew = VALUE #( FOR ls_row IN lt_mbew_curr
                     ( CORRESPONDING #( ls_row ) ) ).
ENDFORM.

*&---------------------------------------------------------------------*
*& Form set_extraction
*&---------------------------------------------------------------------*
FORM set_extraction  USING lv_set_bklas_incl
                           lv_set_bwkey_excl.
  FREE: gr_bklas_incl,
           gr_bwkey_excl.

  SELECT valsign, valoption, valfrom, valto
   FROM setleaf
   WHERE setname = @lv_set_bklas_incl
    INTO TABLE @gr_bklas_incl.

  SELECT valsign, valoption, valfrom, valto
   FROM setleaf
   WHERE setname = @lv_set_bwkey_excl
    INTO TABLE @gr_bwkey_excl.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form clear_log_testmode
*&---------------------------------------------------------------------*
FORM clear_log_testmode.

  DELETE FROM zco_negstock
   WHERE ztest_mode = @fl_test
     AND bukrs      = @pa_bukrs
     AND lfmon      = @pa_monat
     AND lfgja      = @pa_year.
  COMMIT WORK AND WAIT.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form display_negstock_log
*&---------------------------------------------------------------------*
FORM display_negstock_log.

  DATA: lt_negstock TYPE TABLE OF zco_negstock,
        lo_alv      TYPE REF TO cl_salv_table.

  IF pa_bukrs IS INITIAL.
    SELECT *
      FROM zco_negstock
        INTO TABLE @lt_negstock
          WHERE lfgja = @pa_year
            AND lfmon = @pa_monat
            AND material_neg IN @so_matnr.
  ELSE.
    SELECT *
      FROM zco_negstock
        INTO TABLE @lt_negstock
          WHERE bukrs = @pa_bukrs
            AND lfgja = @pa_year
            AND lfmon = @pa_monat
            AND material_neg IN @so_matnr.
  ENDIF.

  IF lt_negstock IS INITIAL.
    MESSAGE 'No records found in ZCO_NEGSTOCK' TYPE 'S' DISPLAY LIKE 'E'.
    RETURN.
  ENDIF.

  cl_salv_table=>factory(
    IMPORTING
      r_salv_table = lo_alv
    CHANGING
      t_table      = lt_negstock ).

  lo_alv->get_display_settings( )->set_list_header( 'Negative Stock Log' ).
  lo_alv->get_display_settings( )->set_striped_pattern( abap_true ).
  lo_alv->get_columns( )->set_optimize( ).

  DATA(lo_columns) = lo_alv->get_columns( ).
  TRY.
      DATA(lo_col_mandt) = lo_columns->get_column( 'MANDT' ).
      lo_col_mandt->set_technical( if_salv_c_bool_sap=>true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  lo_alv->get_functions( )->set_all( abap_true ).

  DATA(lo_layout) = lo_alv->get_layout( ).
  lo_layout->set_key( VALUE salv_s_layout_key( report = sy-repid ) ).
  lo_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
  IF pa_vari IS NOT INITIAL.
    lo_layout->set_initial_layout( pa_vari ).
  ENDIF.

  lo_alv->display( ).

ENDFORM.
