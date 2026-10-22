
FUNCTION zfmco_negstock.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_WERKS) TYPE  WERKS_D OPTIONAL
*"     VALUE(IV_BUKRS) TYPE  BUKRS OPTIONAL
*"     VALUE(IV_YEAR) TYPE  GJAHR OPTIONAL
*"     VALUE(IV_MONAT) TYPE  MBEWH-LFMON OPTIONAL
*"     VALUE(IV_ADJ) TYPE  XFELD OPTIONAL
*"     VALUE(IV_TEST) TYPE  XFELD OPTIONAL
*"  TABLES
*"      IT_MATNR STRUCTURE  RSDSSELOPT
*"      IT_BKLAS_INCL STRUCTURE  RSDSSELOPT
*"      IT_BWKEY_EXCL STRUCTURE  RSDSSELOPT
*"      ET_RESULT_NEGSTOCK STRUCTURE  ZCO_NEGSTOCK
*"      ET_RESULT_NEG STRUCTURE  ZCO_NEGSTOCK
*"----------------------------------------------------------------------



*--- Clear all globals ---
  CLEAR: gt_neg, gt_neg_adj, gt_pos_adj, gt_salv_adj,
         gs_neg, gs_neg_adj, gs_pos_adj,
         gv_adj, gv_pos,
         gr_matnr, gr_bklas_incl, gr_bwkey_excl,
         gt_all_stock, gt_mbew_bulk, gt_ccst_bulk,
         gt_mat_meins.
  REFRESH: et_result_negstock, et_result_neg.

*--- Copy parameters to globals ---
  gv_werks = iv_werks.
  gv_bukrs = iv_bukrs.
  gv_year  = iv_year.
  gv_monat = iv_monat.
  gv_test  = iv_test.

*--- Convert RSDSSELOPT ranges to typed ranges ---
  LOOP AT it_matnr INTO DATA(ls_rm).
    APPEND VALUE #( sign   = ls_rm-sign
                    option = ls_rm-option
                    low    = ls_rm-low
                    high   = ls_rm-high ) TO gr_matnr.
  ENDLOOP.

  LOOP AT it_bklas_incl INTO DATA(ls_rb).
    APPEND VALUE #( sign   = ls_rb-sign
                    option = ls_rb-option
                    low    = ls_rb-low
                    high   = ls_rb-high ) TO gr_bklas_incl.
  ENDLOOP.

  LOOP AT it_bwkey_excl INTO DATA(ls_rw).
    APPEND VALUE #( sign   = ls_rw-sign
                    option = ls_rw-option
                    low    = ls_rw-low
                    high   = ls_rw-high ) TO gr_bwkey_excl.
  ENDLOOP.

*--- Bulk extraction: one set of SELECTs for this plant ---
  PERFORM extract_bulk_data.

*--- REP mode (display only) ---
  IF iv_adj = abap_false.
    gv_adj = abap_false.
    LOOP AT gt_all_stock ASSIGNING FIELD-SYMBOL(<fs_rep>)
         WHERE quantity < 0.
      MOVE-CORRESPONDING <fs_rep> TO gs_neg.
      APPEND gs_neg TO gt_neg.
      CLEAR gs_neg.
    ENDLOOP.

    LOOP AT gt_neg INTO DATA(ls_neg_out).
      APPEND INITIAL LINE TO et_result_neg ASSIGNING FIELD-SYMBOL(<fs_out>).
      MOVE-CORRESPONDING ls_neg_out TO <fs_out>.
    ENDLOOP.
    RETURN.
  ENDIF.

*--- ADJ mode (adjustment posting) ---
  gv_adj = abap_true.

  PERFORM build_neg_adj.

  PERFORM compensate_level1.

  PERFORM compensate_level2.

  LOOP AT gt_neg_adj ASSIGNING FIELD-SYMBOL(<fs_neg_adj>)
       WHERE quantity_end < 0.
    PERFORM compensate_level3 USING <fs_neg_adj>.
  ENDLOOP.

  gv_pos = abap_true.
  PERFORM goods_movement_par USING gt_pos_adj
                                   gv_pos
                                   ''.

  PERFORM init_par.

*--- Return results ---
  et_result_negstock[] = gt_salv_adj.

ENDFUNCTION.


*&---------------------------------------------------------------------*
*& Form extract_bulk_data
*&---------------------------------------------------------------------*
*& One-time extraction for all stock data needed by this plant.
*& Replaces all individual SELECTs in get_data_mpc/mp/ccst.
*&---------------------------------------------------------------------*
FORM extract_bulk_data.

**Begin of Mod. A.Scotti 24.09.2026 ***
* Determinazione del periodo corrente tramite MARV
  SELECT SINGLE lfgja,
                lfmon,
                vmgja,
                vmmon
    FROM marv
    WHERE bukrs = @gv_bukrs
    INTO @DATA(ls_marv).

  DATA(lv_current_period) = xsdbool(
      gv_year = ls_marv-lfgja
  AND gv_monat = ls_marv-lfmon ).
**End of Mod. A.Scotti 24.09.2026 ***


*--- 1. Main stock: all materials for this plant ---
**Begin of Mod. A.Scotti 24.09.2026 ***
*IF gv_monat = sy-datum+4(2) AND gv_year = sy-datum+0(4).
  IF lv_current_period = abap_true.
**End of Mod. A.Scotti 24.09.2026 ***
    SELECT *
      FROM zcds_neg_stock( p_year = @gv_year, p_period = @gv_monat, p_bukrs = @gv_bukrs )
        INTO TABLE @gt_all_stock
         WHERE bwkey = @gv_werks
          AND bwkey NOT IN @gr_bwkey_excl
          AND bklas IN @gr_bklas_incl.
*        WHERE matnr IN @gr_matnr  "Mod A.Scotti 29.09.2026 bug materiale in selezione
*          AND bwkey = @gv_werks
*          AND bwkey NOT IN @gr_bwkey_excl
*          AND bklas IN @gr_bklas_incl.
  ELSE.
    SELECT *
      FROM zcds_neg_stock_st( p_year = @gv_year, p_period = @gv_monat, p_bukrs = @gv_bukrs )
       INTO TABLE @gt_all_stock
          WHERE bwkey = @gv_werks
           AND bwkey NOT IN @gr_bwkey_excl
           AND bklas IN @gr_bklas_incl.
*       WHERE matnr IN @gr_matnr  "Mod A.Scotti 29.09.2026 bug materiale in selezione
*         AND bwkey = @gv_werks
*         AND bwkey NOT IN @gr_bwkey_excl
*         AND bklas IN @gr_bklas_incl.

*--- 2. MBEW fallback (past periods): current MBEW for materials not in MBEWH ---
    SELECT *
      FROM zcds_neg_stock_curr( p_bukrs = @gv_bukrs )
        INTO TABLE @gt_mbew_bulk
        WHERE bwkey = @gv_werks
          AND bwkey NOT IN @gr_bwkey_excl
          AND bklas IN @gr_bklas_incl.

    DATA lt_matnr_exist TYPE RANGE OF matnr.
    lt_matnr_exist = VALUE #( FOR ls_m IN gt_all_stock
                              ( sign = 'I' option = 'EQ' low = ls_m-matnr ) ).
    IF lt_matnr_exist IS NOT INITIAL.
      DELETE gt_mbew_bulk WHERE matnr IN lt_matnr_exist.
    ENDIF.

***Begin of A.Scotti 29.09.2026 bug materiale in selezione ********
*    gt_all_stock = VALUE #( BASE gt_all_stock FOR ls_row IN gt_mbew_bulk
*                            WHERE ( quantity <> 0 AND matnr IN gr_matnr )
*                            ( CORRESPONDING #( ls_row ) ) ).

    gt_all_stock = VALUE #( BASE gt_all_stock FOR ls_row IN gt_mbew_bulk
                            WHERE ( quantity <> 0 )
                            ( CORRESPONDING #( ls_row ) ) ).
***end of A.Scotti 29.09.2026 bug materiale in selezione ********
  ENDIF.

*--- 3. CCST stock for level 3 (with p_target_ratio=0 → raw stdprice) ---

**Begin of Mod. A.Scotti 24.09.2026 ***
*IF gv_monat = sy-datum+4(2) AND gv_year = sy-datum+0(4).
  IF lv_current_period = abap_true.
**End of Mod. A.Scotti 24.09.2026 ***
    SELECT *
      FROM zcds_ccst_stock_mbew( p_lfmon = @gv_monat, p_lfgja = @gv_year,
                                  p_bwkey = @gv_werks, p_target_ratio = 0 )
        INTO TABLE @gt_ccst_bulk
          WHERE bwkey NOT IN @gr_bwkey_excl
            AND bklas IN @gr_bklas_incl.
  ELSE.
    SELECT *
      FROM zcds_ccst_stock( p_lfmon = @gv_monat, p_lfgja = @gv_year,
                             p_bwkey = @gv_werks, p_target_ratio = 0 )
        INTO TABLE @gt_ccst_bulk
          WHERE bwkey NOT IN @gr_bwkey_excl
            AND bklas IN @gr_bklas_incl.
  ENDIF.


**Begin of Mod. A.Scotti 28.09.2026 ***
* Lettura massiva unità di misura base da MARA
  TYPES: BEGIN OF ty_matnr_key,
           matnr TYPE mara-matnr,
         END OF ty_matnr_key.

  DATA lt_matnr_meins TYPE SORTED TABLE OF ty_matnr_key
                      WITH UNIQUE KEY matnr.

* Materiali estratti per livelli 1 e 2
  LOOP AT gt_all_stock ASSIGNING FIELD-SYMBOL(<fs_all_meins>).
    INSERT VALUE #( matnr = <fs_all_meins>-matnr )
      INTO TABLE lt_matnr_meins.
  ENDLOOP.

* Materiali MBEW aggiuntivi per periodi precedenti
  LOOP AT gt_mbew_bulk ASSIGNING FIELD-SYMBOL(<fs_mbew_meins>).
    INSERT VALUE #( matnr = <fs_mbew_meins>-matnr )
      INTO TABLE lt_matnr_meins.
  ENDLOOP.

* Materiali utilizzabili nel livello 3
  LOOP AT gt_ccst_bulk ASSIGNING FIELD-SYMBOL(<fs_ccst_meins>).
    INSERT VALUE #( matnr = <fs_ccst_meins>-matnr )
      INTO TABLE lt_matnr_meins.
  ENDLOOP.

  IF lt_matnr_meins IS NOT INITIAL.
    SELECT matnr,
           meins
      FROM mara
      FOR ALL ENTRIES IN @lt_matnr_meins
      WHERE matnr = @lt_matnr_meins-matnr
      INTO TABLE @gt_mat_meins.
  ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***


ENDFORM.


*&---------------------------------------------------------------------*
*& Form build_neg_adj
*&---------------------------------------------------------------------*
*& Builds gt_neg_adj from pre-loaded gt_all_stock (negative qty only)
*&---------------------------------------------------------------------*
FORM build_neg_adj.

  LOOP AT gt_all_stock ASSIGNING FIELD-SYMBOL(<fs_mbewh>)
       WHERE quantity < 0.

**Begin of Mod. A.Scotti 29.09.2026 ***
* Il filtro Material limita solo i materiali negativi da elaborare
  IF gr_matnr IS NOT INITIAL
     AND <fs_mbewh>-matnr NOT IN gr_matnr.
    CONTINUE.
  ENDIF.
**End of Mod. A.Scotti 29.09.2026 ***

    MOVE-CORRESPONDING <fs_mbewh> TO gs_neg_adj.
    gs_neg_adj-quantity_start = <fs_mbewh>-quantity.
    gs_neg_adj-quantity_end   = <fs_mbewh>-quantity.
    gs_neg_adj-zzmodel        = <fs_mbewh>-zzmodel.
    gs_neg_adj-zzparte        = <fs_mbewh>-zzparte.
    gs_neg_adj-zzcodcolor     = <fs_mbewh>-zzcodcolor.
    APPEND gs_neg_adj TO gt_neg_adj.
    CLEAR gs_neg_adj.
  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form compensate_level1
*&---------------------------------------------------------------------*
*& Level 1: matching model/part/color/plant — works on gt_all_stock
*&---------------------------------------------------------------------*
FORM compensate_level1.

  DATA: lt_pos_pool TYPE tty_cds_stock.

**Begin of Mod. A.Scotti 24.09.2026 ***
  SELECT SINGLE lfgja,
                lfmon
    FROM marv
    WHERE bukrs = @gv_bukrs
    INTO @DATA(ls_marv).

  DATA(lv_current_period) = xsdbool(
      gv_year = ls_marv-lfgja
  AND gv_monat = ls_marv-lfmon ).
**End of Mod. A.Scotti 24.09.2026 ***

*--- Build positive stock pool from gt_all_stock ---
  lt_pos_pool = VALUE #( FOR ls_s IN gt_all_stock
                         WHERE ( quantity > 0 )
                         ( ls_s ) ).

*--- For past periods, add MBEW fallback positives ---
**Begin of Mod. A.Scotti 24.09.2026 ***
*  IF NOT ( gv_monat = sy-datum+4(2) AND gv_year = sy-datum+0(4) ).
  IF lv_current_period = abap_false.
**End of Mod. A.Scotti 24.09.2026 ***

    DATA: lt_mbew_extra TYPE tty_cds_stock.
    DATA lt_matnr_excl TYPE RANGE OF matnr.
    lt_matnr_excl = VALUE #( FOR ls_e IN lt_pos_pool
                             ( sign = 'I' option = 'EQ' low = ls_e-matnr ) ).
    lt_matnr_excl = VALUE #( BASE lt_matnr_excl
                             FOR ls_n IN gt_neg_adj
                             ( sign = 'I' option = 'EQ' low = ls_n-matnr ) ).
    lt_mbew_extra = VALUE #( FOR ls_b IN gt_mbew_bulk
                             WHERE ( quantity > 0 )
                             ( CORRESPONDING #( ls_b ) ) ).
    IF lt_matnr_excl IS NOT INITIAL.
      DELETE lt_mbew_extra WHERE matnr IN lt_matnr_excl.
    ENDIF.
    APPEND LINES OF lt_mbew_extra TO lt_pos_pool.
  ENDIF.

  DELETE lt_pos_pool WHERE quantity <= 0.
  SORT lt_pos_pool BY zzmodel zzparte zzcodcolor ASCENDING.

*--- Compensate: same logic as original get_data_mpc ---
  LOOP AT gt_neg_adj ASSIGNING FIELD-SYMBOL(<fs_neg_adj>).

**Begin of Mod. A.Scotti 28.09.2026 ***
* Recupero unità di misura del materiale negativo
    READ TABLE gt_mat_meins
      ASSIGNING FIELD-SYMBOL(<fs_neg_meins>)
      WITH TABLE KEY matnr = <fs_neg_adj>-matnr.

    IF sy-subrc <> 0.
      CONTINUE.
    ENDIF.

    IF <fs_neg_meins>-meins IS INITIAL.
      CONTINUE.
    ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***
    LOOP AT lt_pos_pool ASSIGNING FIELD-SYMBOL(<fs_pos>)
      WHERE zzmodel    = <fs_neg_adj>-zzmodel
        AND zzparte    = <fs_neg_adj>-zzparte
        AND zzcodcolor = <fs_neg_adj>-zzcodcolor
        AND bwkey      = <fs_neg_adj>-bwkey.

**Begin of Mod. A.Scotti 28.09.2026 ***
* Il positivo deve avere la stessa unità di misura del negativo
      READ TABLE gt_mat_meins
        ASSIGNING FIELD-SYMBOL(<fs_pos_meins>)
        WITH TABLE KEY matnr = <fs_pos>-matnr.

      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      IF <fs_pos_meins>-meins IS INITIAL.
        CONTINUE.
      ENDIF.

      IF <fs_pos_meins>-meins <> <fs_neg_meins>-meins.
        CONTINUE.
      ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***
      IF <fs_pos>-quantity <= 0.
        CONTINUE.
      ENDIF.
      IF <fs_neg_adj>-quantity_end < 0.
        <fs_neg_adj>-matnr_de = <fs_pos>-matnr.
        MOVE-CORRESPONDING <fs_pos> TO gs_pos_adj.
        gs_pos_adj-quantity_start = <fs_pos>-quantity.
        gs_pos_adj-zzmodel        = <fs_pos>-zzmodel.
        gs_pos_adj-zzparte        = <fs_pos>-zzparte.
        gs_pos_adj-matnr_de       = <fs_neg_adj>-matnr.

        IF abs( <fs_neg_adj>-quantity_end ) <= abs( <fs_pos>-quantity ).
          <fs_pos>-quantity -= abs( <fs_neg_adj>-quantity_end ).
          <fs_neg_adj>-quantity_end = 0.
        ELSE.
          <fs_neg_adj>-quantity_end += <fs_pos>-quantity.
          <fs_pos>-quantity = 0.
        ENDIF.
        gs_pos_adj-bwkey_de = <fs_neg_adj>-bwkey.
        gs_pos_adj-quantity_end = <fs_pos>-quantity.
        APPEND gs_pos_adj TO gt_pos_adj.
        CLEAR gs_pos_adj.
      ELSE.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form compensate_level2
*&---------------------------------------------------------------------*
*& Level 2: matching model/part (ignoring color) — works on gt_all_stock
*&---------------------------------------------------------------------*
FORM compensate_level2.

  DATA: lt_pos_pool TYPE tty_cds_stock.

**Begin of Mod. A.Scotti 24.09.2026 ***
* Determinazione del periodo corrente tramite MARV
  SELECT SINGLE lfgja,
                lfmon
    FROM marv
    WHERE bukrs = @gv_bukrs
    INTO @DATA(ls_marv).

  DATA(lv_current_period) = xsdbool(
      gv_year = ls_marv-lfgja
  AND gv_monat = ls_marv-lfmon ).
**End of Mod. A.Scotti 24.09.2026 ***
*--- Build positive stock pool ---
  lt_pos_pool = VALUE #( FOR ls_s IN gt_all_stock
                         WHERE ( quantity > 0 )
                         ( ls_s ) ).
**Begin of Mod. A.Scotti 24.09.2026 ***
*  IF NOT ( gv_monat = sy-datum+4(2) AND gv_year = sy-datum+0(4) ).
  IF lv_current_period = abap_false.
**End of Mod. A.Scotti 24.09.2026 ***
    DATA: lt_mbew_extra TYPE tty_cds_stock.
    DATA lt_matnr_excl TYPE RANGE OF matnr.
    lt_matnr_excl = VALUE #( FOR ls_e IN lt_pos_pool
                             WHERE ( quantity <> 0 )
                             ( sign = 'I' option = 'EQ' low = ls_e-matnr ) ).
    lt_matnr_excl = VALUE #( BASE lt_matnr_excl
                             FOR ls_n IN gt_neg_adj
                             ( sign = 'I' option = 'EQ' low = ls_n-matnr ) ).
    lt_mbew_extra = VALUE #( FOR ls_b IN gt_mbew_bulk
                             WHERE ( quantity > 0 )
                             ( CORRESPONDING #( ls_b ) ) ).
    IF lt_matnr_excl IS NOT INITIAL.
      DELETE lt_mbew_extra WHERE matnr IN lt_matnr_excl.
    ENDIF.
    APPEND LINES OF lt_mbew_extra TO lt_pos_pool.
  ENDIF.

*--- update_mbew: group by matnr+bwkey, subtract already-used quantities ---
  PERFORM update_mbew_par USING gt_pos_adj
                          CHANGING lt_pos_pool.

  SORT lt_pos_pool BY zzmodel zzparte ASCENDING.

*--- Compensate: same logic as original get_data_mp ---
  LOOP AT gt_neg_adj ASSIGNING FIELD-SYMBOL(<fs_neg_adj>).

**Begin of Mod. A.Scotti 28.09.2026 ***
* Recupero unità di misura del materiale negativo
    READ TABLE gt_mat_meins
      ASSIGNING FIELD-SYMBOL(<fs_neg_meins>)
      WITH TABLE KEY matnr = <fs_neg_adj>-matnr.

    IF sy-subrc <> 0.
      CONTINUE.
    ENDIF.

    IF <fs_neg_meins>-meins IS INITIAL.
      CONTINUE.
    ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***


    LOOP AT lt_pos_pool ASSIGNING FIELD-SYMBOL(<fs_pos>)
         WHERE zzmodel = <fs_neg_adj>-zzmodel
           AND zzparte = <fs_neg_adj>-zzparte
           AND bwkey   = <fs_neg_adj>-bwkey.


**Begin of Mod. A.Scotti 28.09.2026 ***
* Compensazione consentita solo con la stessa unità di misura
      READ TABLE gt_mat_meins
        ASSIGNING FIELD-SYMBOL(<fs_pos_meins>)
        WITH TABLE KEY matnr = <fs_pos>-matnr.

      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      IF <fs_pos_meins>-meins IS INITIAL.
        CONTINUE.
      ENDIF.

      IF <fs_pos_meins>-meins <> <fs_neg_meins>-meins.
        CONTINUE.
      ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***

      IF <fs_pos>-quantity <= 0.
        CONTINUE.
      ENDIF.
      IF <fs_neg_adj>-quantity_end < 0.
        <fs_neg_adj>-matnr_de = <fs_pos>-matnr.
        MOVE-CORRESPONDING <fs_pos> TO gs_pos_adj.
        gs_pos_adj-quantity_start = <fs_pos>-quantity.
        gs_pos_adj-zzmodel        = <fs_pos>-zzmodel.
        gs_pos_adj-zzparte        = <fs_pos>-zzparte.
        gs_pos_adj-matnr_de       = <fs_neg_adj>-matnr.

        IF abs( <fs_neg_adj>-quantity_end ) <= abs( <fs_pos>-quantity ).
          <fs_pos>-quantity -= abs( <fs_neg_adj>-quantity_end ).
          <fs_neg_adj>-quantity_end = 0.
        ELSE.
          <fs_neg_adj>-quantity_end = <fs_neg_adj>-quantity_end + <fs_pos>-quantity.
          <fs_pos>-quantity = 0.
        ENDIF.

        gs_pos_adj-bwkey_de = <fs_neg_adj>-bwkey.
        gs_pos_adj-quantity_end = <fs_pos>-quantity.
        APPEND gs_pos_adj TO gt_pos_adj.
        CLEAR gs_pos_adj.
      ELSE.
        EXIT.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form compensate_level3
*&---------------------------------------------------------------------*
*& Level 3: CCST price proximity — works on gt_ccst_bulk (NO SELECTs)
*& Calculates ratio_diff in ABAP instead of via CDS parameter
*&---------------------------------------------------------------------*
FORM compensate_level3 USING fs_neg_adj TYPE ty_stock_adj.

**Begin of Mod. A.Scotti 21.09.2026 ***
*  DATA: lt_pos_adj_temp TYPE TABLE OF ty_stock_adj,
*        lt_ccst_work    TYPE TABLE OF zcds_ccst_stock_mbew.
*
*  lt_pos_adj_temp = gt_pos_adj.

**Begin of Mod. A.Scotti 24.09.2026 ***
* Determinazione del periodo corrente tramite MARV
  SELECT SINGLE lfgja,
                lfmon
    FROM marv
    WHERE bukrs = @gv_bukrs
    INTO @DATA(ls_marv).

  DATA(lv_current_period) = xsdbool(
      gv_year = ls_marv-lfgja
  AND gv_monat = ls_marv-lfmon ).
**End of Mod. A.Scotti 24.09.2026 ***


  DATA: lt_ccst_work    TYPE TABLE OF zcds_ccst_stock_mbew,
        ls_upd_quantity TYPE ty_stock_adj,
        lv_used_found   TYPE abap_bool.
**End of Mod. A.Scotti 21.09.2026 ***




**Begin of Mod. A.Scotti 28.09.2026 ***
* Recupero unità di misura del materiale negativo
  READ TABLE gt_mat_meins
    ASSIGNING FIELD-SYMBOL(<fs_neg_meins_l3>)
    WITH TABLE KEY matnr = fs_neg_adj-matnr.

  IF sy-subrc <> 0.
    RETURN.
  ENDIF.

  IF <fs_neg_meins_l3>-meins IS INITIAL.
    RETURN.
  ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***

*--- Determine target ratio (stdprice of negative material) ---
  DATA lv_target_ratio TYPE zcds_ccst_stock_mbew-ratio.
  lv_target_ratio = CONV #( VALUE #( gt_neg_adj[ matnr = fs_neg_adj-matnr
                                                  bwkey = fs_neg_adj-bwkey ]-stdprice OPTIONAL ) ).

  IF lv_target_ratio IS INITIAL.
    READ TABLE gt_ccst_bulk INTO DATA(ls_ccst_self)
         WITH KEY matnr = fs_neg_adj-matnr.
    IF sy-subrc = 0.
      lv_target_ratio = ls_ccst_self-stdprice.
    ENDIF.
  ENDIF.

*--- Filter CCST bulk: exclude current material, calculate ratio_diff ---
  LOOP AT gt_ccst_bulk ASSIGNING FIELD-SYMBOL(<fs_ccst_src>)
       WHERE quantity <> 0
         AND matnr <> fs_neg_adj-matnr
         AND bwkey = fs_neg_adj-bwkey.
    APPEND <fs_ccst_src> TO lt_ccst_work.
  ENDLOOP.


*--- For past periods: add MBEW fallback materials not already in CCST ---

**Begin of Mod. A.Scotti 24.09.2026 ***
*IF NOT ( gv_monat = sy-datum+4(2) AND gv_year = sy-datum+0(4) ).
  IF lv_current_period = abap_false.
**End of Mod. A.Scotti 24.09.2026 ***
    DATA: lt_matnr TYPE RANGE OF matnr.
    lt_matnr = VALUE #( FOR ls_c IN lt_ccst_work
                        WHERE ( quantity <> 0 )
                        ( sign = 'I' option = 'EQ' low = ls_c-matnr ) ).
    lt_matnr = VALUE #( BASE lt_matnr
                        FOR ls_neg IN gt_neg_adj
                        WHERE ( bwkey = fs_neg_adj-bwkey )
                        ( sign = 'I' option = 'EQ' low = ls_neg-matnr ) ).

    LOOP AT gt_mbew_bulk INTO DATA(ls_mbew_row)
         WHERE quantity > 0
           AND bwkey = fs_neg_adj-bwkey
           AND matnr <> fs_neg_adj-matnr.
      IF lt_matnr IS NOT INITIAL AND line_exists( lt_matnr[ low = ls_mbew_row-matnr ] ).
        CONTINUE.
      ENDIF.
      APPEND INITIAL LINE TO lt_ccst_work ASSIGNING FIELD-SYMBOL(<fs_new_ccst>).
      MOVE-CORRESPONDING ls_mbew_row TO <fs_new_ccst>.
    ENDLOOP.
  ENDIF.

*--- Calculate ratio_diff in ABAP and sort ---
  LOOP AT lt_ccst_work ASSIGNING FIELD-SYMBOL(<fs_ccst_w>).
    <fs_ccst_w>-ratio_diff = abs( <fs_ccst_w>-stdprice - lv_target_ratio ).
  ENDLOOP.

  SORT lt_ccst_work BY ratio_diff ASCENDING.
**Begin of Mod. A.Scotti 21.09.2026 ***
*  SORT lt_pos_adj_temp BY matnr bwkey quantity_end ASCENDING.
**End of Mod. A.Scotti 21.09.2026 ***
*--- Compensate: same logic as original get_ccst_2 ---
  LOOP AT lt_ccst_work ASSIGNING FIELD-SYMBOL(<fs_ccst_stock>)
    WHERE quantity > 0
      AND bwkey = fs_neg_adj-bwkey.

**Begin of Mod. A.Scotti 28.09.2026 ***
* Compensazione consentita solo con la stessa unità di misura
    READ TABLE gt_mat_meins
      ASSIGNING FIELD-SYMBOL(<fs_pos_meins_l3>)
      WITH TABLE KEY matnr = <fs_ccst_stock>-matnr.

    IF sy-subrc <> 0.
      CONTINUE.
    ENDIF.

    IF <fs_pos_meins_l3>-meins IS INITIAL.
      CONTINUE.
    ENDIF.

    IF <fs_pos_meins_l3>-meins <> <fs_neg_meins_l3>-meins.
      CONTINUE.
    ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***

**Begin of Mod. A.Scotti 21.09.2026 ***
* Evita l'utilizzo di una fotografia non aggiornata dello stock positivo
* durante la compensazione di livello 3.
* La quantità residua deve sempre considerare le assegnazioni già effettuate
* sullo stesso materiale/plant nei passaggi precedenti.
*--------------------------------------------------------------------------*
*    IF gt_pos_adj IS NOT INITIAL.
*      READ TABLE lt_pos_adj_temp WITH KEY matnr = <fs_ccst_stock>-matnr
*                                          bwkey = <fs_ccst_stock>-bwkey
*                                 INTO DATA(ls_upd_quantity).
*      IF sy-subrc = 0.
*        <fs_ccst_stock>-quantity = ls_upd_quantity-quantity_end.
*      ENDIF.
*    ENDIF.

    CLEAR: ls_upd_quantity,
              lv_used_found.

    LOOP AT gt_pos_adj INTO ls_upd_quantity
         WHERE matnr = <fs_ccst_stock>-matnr
           AND bwkey = <fs_ccst_stock>-bwkey.

      "Manteniamo l'ultima situazione calcolata
      "per questo materiale/plant
      lv_used_found = abap_true.

    ENDLOOP.

    IF lv_used_found = abap_true.
      <fs_ccst_stock>-quantity = ls_upd_quantity-quantity_end.
    ENDIF.
**End of Mod. A.Scotti 21.09.2026 ***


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
      gs_pos_adj-bwkey_de = fs_neg_adj-bwkey.
      gs_pos_adj-matnr_de = fs_neg_adj-matnr.
      gs_pos_adj-bwkey_de = fs_neg_adj-bwkey.
      APPEND gs_pos_adj TO gt_pos_adj.
      CLEAR gs_pos_adj.
    ELSE.
      EXIT.
    ENDIF.
  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form goods_movement_par
*&---------------------------------------------------------------------*
*& BAPI goods movements for a single plant (unchanged from V1)
*&---------------------------------------------------------------------*
FORM goods_movement_par USING pt_stock_adj TYPE tty_stock_adj
                              pv_pos       TYPE c
                              pv_init      TYPE c.

**Begin of Mod. A.Scotti 21.09.2026 ***
* protezione for all entries
  IF pt_stock_adj IS INITIAL.
    RETURN.
  ENDIF.
**End of Mod. A.Scotti 21.09.2026 ***

**Begin of Mod. A.Scotti 28.09.2026 ***
* Assicura la disponibilità della MEINS anche per gli storni
  DATA lt_missing_matnr TYPE SORTED TABLE OF mara-matnr
                        WITH UNIQUE KEY table_line.

  LOOP AT pt_stock_adj ASSIGNING FIELD-SYMBOL(<fs_meins_chk>).

    READ TABLE gt_mat_meins
      WITH TABLE KEY matnr = <fs_meins_chk>-matnr
      TRANSPORTING NO FIELDS.

    IF sy-subrc <> 0.
      INSERT <fs_meins_chk>-matnr INTO TABLE lt_missing_matnr.
    ENDIF.

    READ TABLE gt_mat_meins
      WITH TABLE KEY matnr = <fs_meins_chk>-matnr_de
      TRANSPORTING NO FIELDS.

    IF sy-subrc <> 0 AND <fs_meins_chk>-matnr_de IS NOT INITIAL.
      INSERT <fs_meins_chk>-matnr_de INTO TABLE lt_missing_matnr.
    ENDIF.

  ENDLOOP.

  IF lt_missing_matnr IS NOT INITIAL.

    SELECT matnr,
           meins
      FROM mara
      FOR ALL ENTRIES IN @lt_missing_matnr
      WHERE matnr = @lt_missing_matnr-table_line
      INTO TABLE @DATA(lt_missing_meins).

    LOOP AT lt_missing_meins ASSIGNING FIELD-SYMBOL(<fs_missing_meins>).
      INSERT VALUE #( matnr = <fs_missing_meins>-matnr
                      meins = <fs_missing_meins>-meins )
        INTO TABLE gt_mat_meins.
    ENDLOOP.

  ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***


  DATA: ls_header       TYPE bapi2017_gm_head_01,
        ls_code         TYPE bapi2017_gm_code,
        lv_date         TYPE sy-datum,
        lt_item         TYPE TABLE OF bapi2017_gm_item_create,
        ls_item         TYPE bapi2017_gm_item_create,
        lv_type         TYPE bwart,
        lt_return       TYPE TABLE OF bapiret2,
        ls_negstock     TYPE zco_negstock,
        ls_last_mov     TYPE ty_temp_qty,
        lv_mblnr        TYPE mblnr,

**Begin of Mod. A.Scotti 21.09.2026 ***
        lv_bapi_error   TYPE abap_bool,
        lv_bapi_message TYPE bapiret2-message.
**End of Mod. A.Scotti 21.09.2026 ***

  CLEAR: ls_code, lv_date.

  IF pv_pos = abap_true.
    ls_code-gm_code = '06'.
    lv_type         = '9N0'.
  ENDIF.

  IF pv_init IS INITIAL.
    CONCATENATE gv_year gv_monat '01' INTO lv_date.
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
    lv_next_month = COND #( WHEN gv_monat = 12 THEN 1 ELSE gv_monat + 1 ).
    lv_year       = COND #( WHEN gv_monat = 12 THEN gv_year + 1 ELSE gv_year ).
    CONCATENATE lv_year lv_next_month '01' INTO lv_date.

    SELECT *
      FROM zco_negstock
        FOR ALL ENTRIES IN @pt_stock_adj
          WHERE mblnr = @pt_stock_adj-mblnr_n
            AND bukrs = @gv_bukrs
              INTO TABLE @DATA(lt_negstock_values).
  ENDIF.

  SELECT DISTINCT werks AS plant,
                  rcntr AS kostl
    FROM zco_revcdc_pr
    INTO TABLE @DATA(lt_kostl)
    FOR ALL ENTRIES IN @pt_stock_adj
    WHERE werks = @pt_stock_adj-bwkey.

  SELECT DISTINCT werks,
                  lgort
    FROM t001l
    INTO TABLE @DATA(lt_lgort)
    FOR ALL ENTRIES IN @pt_stock_adj
    WHERE werks = @pt_stock_adj-bwkey.

  LOOP AT pt_stock_adj INTO DATA(ls_stock_adj)
       GROUP BY ( matnr_de = ls_stock_adj-matnr_de
                  bwkey_de = ls_stock_adj-bwkey_de )
       ASSIGNING FIELD-SYMBOL(<lfs_group_matneg>).

    CLEAR ls_last_mov.
    DATA(lv_cnt_group) = 0.

    LOOP AT GROUP <lfs_group_matneg>
         ASSIGNING FIELD-SYMBOL(<fs_stock_adj>).

      CLEAR: ls_header, ls_item, lt_item, lv_mblnr, lv_bapi_error, lv_bapi_message, lt_return. "A.Scotti 21.09.2026
      lv_cnt_group += 1.

      ls_header-pstng_date = lv_date.
      ls_header-doc_date   = lv_date.
      CONCATENATE <fs_stock_adj>-matnr
                  '-'
                  gv_monat
                  '-'
                  gv_year
             INTO ls_header-header_txt.

      ls_item-material_long = <fs_stock_adj>-matnr.
      ls_item-move_mat_long = <fs_stock_adj>-matnr_de.
      ls_item-entry_qnt     = abs( <fs_stock_adj>-quantity_start
                                   - <fs_stock_adj>-quantity_end ).

**Begin of Mod. A.Scotti 28.09.2026 ***
*     ls_item-entry_uom     = 'EA'.

* Utilizzo dell'unità di misura base reale del materiale
      READ TABLE gt_mat_meins
        ASSIGNING FIELD-SYMBOL(<fs_bapi_meins>)
        WITH TABLE KEY matnr = <fs_stock_adj>-matnr.

      IF sy-subrc = 0
         AND <fs_bapi_meins>-meins IS NOT INITIAL.
        ls_item-entry_uom = <fs_bapi_meins>-meins.
      ELSE.
        CONTINUE.
      ENDIF.
**End of Mod. A.Scotti 28.09.2026 ***


      ls_item-plant         = <fs_stock_adj>-bwkey.
      ls_item-move_plant    = <fs_stock_adj>-bwkey.
      ls_item-move_type     = lv_type.
**Begin of Mod. A.Scotti 21.09.2026 ***
*      READ TABLE lt_lgort ASSIGNING FIELD-SYMBOL(<fs_lgort>)
*           WITH KEY werks = <fs_stock_adj>-bwkey.
*      IF sy-subrc = 0.
*        ls_item-stge_loc   = <fs_lgort>-lgort.
*        ls_item-move_stloc = <fs_lgort>-lgort.
*      ENDIF.


* utilizzo dello stesso LGORT del movimento originale in fase di storno
      IF pv_init = abap_true
         AND <fs_stock_adj>-lgort IS NOT INITIAL.

        ls_item-stge_loc = <fs_stock_adj>-lgort.
        ls_item-move_stloc = <fs_stock_adj>-lgort.

      ELSE.

        READ TABLE lt_lgort ASSIGNING FIELD-SYMBOL(<fs_lgort>)
             WITH KEY werks = <fs_stock_adj>-bwkey.

        IF sy-subrc = 0.
          ls_item-stge_loc = <fs_lgort>-lgort.
          ls_item-move_stloc = <fs_lgort>-lgort.
        ENDIF.

      ENDIF.
**End of Mod. A.Scotti 21.09.2026 ***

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

**Begin of Mod. A.Scotti 21.09.2026 ***
*      READ TABLE lt_return ASSIGNING FIELD-SYMBOL(<fs_return>)
*           WITH KEY type = 'E'.
*
**      IF sy-subrc = 0.
**        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
**        COMMIT WORK AND WAIT.
**      ELSE.
*        IF gv_test = abap_true or sy-subrc = 0.
*          CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
*        ELSE.
*          CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*            EXPORTING
*              wait = 'X'.
*        ENDIF.
*
*        COMMIT WORK AND WAIT.


      LOOP AT lt_return ASSIGNING FIELD-SYMBOL(<fs_return>) "Consideriamo TUTTI GLI ERRORI
              WHERE type = 'E'
                 OR type = 'A'
                 OR type = 'X'.

        lv_bapi_error = abap_true.

        IF lv_bapi_message IS INITIAL.
          lv_bapi_message = <fs_return>-message.
        ELSE.
          lv_bapi_message =
            |{ lv_bapi_message }; { <fs_return>-message }|.
        ENDIF.

      ENDLOOP.

      IF gv_test = abap_true
         OR lv_bapi_error = abap_true.

        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.

      ELSE.

        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
          EXPORTING
            wait = 'X'.

      ENDIF.
**End of Mod. A.Scotti 21.09.2026 ***








      IF pv_init <> abap_true.

        MOVE-CORRESPONDING ls_item TO ls_negstock.
        ls_negstock-plant_neg  = ls_item-plant.
        ls_negstock-bukrs      = gv_bukrs.
        ls_negstock-mblnr      = lv_mblnr.
        ls_negstock-lfgja      = gv_year.
        ls_negstock-lfmon      = gv_monat.
        ls_negstock-pstng_date = ls_header-pstng_date.
        ls_negstock-doc_date   = ls_header-doc_date.

        ls_negstock-material_pos = lt_item[ 1 ]-material_long.
        ls_negstock-material_neg = VALUE #( lt_item[ 1 ]-move_mat_long OPTIONAL ).

        DATA(ls_pos_adj_data) = VALUE #( gt_pos_adj[ matnr    = ls_negstock-material_pos
                                                     matnr_de = ls_negstock-material_neg
                                                     bwkey    = ls_negstock-plant_neg ] OPTIONAL ).
        ls_negstock-quantity_pos_av  = ls_pos_adj_data-quantity_start.


**Begin of Mod. A.Scotti 21.09.2026 ***

        IF lv_bapi_error = abap_true.

          "Nessun movimento realmente contabilizzato
          ls_negstock-quantity_pos_mov = 0.
          ls_negstock-quantity_pos_res =
            ls_negstock-quantity_pos_av.

        ELSE.

          "Movimento riuscito oppure simulazione senza errori BAPI
          ls_negstock-quantity_pos_mov = lt_item[ 1 ]-entry_qnt.
          ls_negstock-quantity_pos_res = ls_pos_adj_data-quantity_end.

        ENDIF.

**End of Mod. A.Scotti 21.09.2026 ***


        ls_negstock-plant_neg = <fs_stock_adj>-bwkey_de.

        ls_negstock-quantity_neg_i =
          VALUE #( gt_neg_adj[
                      matnr = ls_negstock-material_neg
                      bwkey = <fs_stock_adj>-bwkey_de ]-quantity_start OPTIONAL ).

        ls_negstock-quantity_neg_par =
          COND #( WHEN ls_last_mov IS INITIAL THEN ls_negstock-quantity_neg_i
                  ELSE ( ls_last_mov-qty_par + ls_last_mov-qty_mov ) ).



**Begin of Mod. A.Scotti 21.09.2026 ***
*        ls_negstock-quantity_neg_res =
*          COND #( WHEN abs( ls_negstock-quantity_pos_mov ) > abs( ls_negstock-quantity_neg_par ) THEN 0
*                  ELSE ls_negstock-quantity_neg_par + ls_negstock-quantity_pos_mov ).

        IF lv_bapi_error = abap_true.

          "BAPI non contabilizzata: il negativo rimane invariato
          ls_negstock-quantity_neg_res =
            ls_negstock-quantity_neg_par.

        ELSE.

          "BAPI contabilizzata oppure simulazione OK
          ls_negstock-quantity_neg_res =
            COND #( WHEN abs( ls_negstock-quantity_pos_mov )
                         > abs( ls_negstock-quantity_neg_par )
                    THEN 0
                    ELSE ls_negstock-quantity_neg_par
                         + ls_negstock-quantity_pos_mov ).

        ENDIF.

**End of Mod. A.Scotti 21.09.2026 ***

        ls_negstock-stdprice_neg = VALUE #( gt_neg_adj[ matnr = ls_negstock-material_neg
                                                        bwkey = <fs_stock_adj>-bwkey_de ]-stdprice OPTIONAL ).
        ls_negstock-stdprice_pos = ls_pos_adj_data-stdprice.

        ls_negstock-tot_price_neg =
            ls_negstock-stdprice_neg * ls_negstock-quantity_neg_par.

        ls_negstock-tot_price_pos =
            ls_negstock-stdprice_pos * ls_negstock-quantity_pos_mov.

        ls_negstock-delta_tot =
            ( ls_negstock-stdprice_neg - ls_negstock-stdprice_pos ) * ls_negstock-quantity_pos_mov.

        ls_negstock-ztest_mode = gv_test.
        ls_negstock-pos        = lv_cnt_group.


**Begin of Mod. A.Scotti 21.09.2026 ***
        ls_negstock-bapi_message = lv_bapi_message.
**End of Mod. A.Scotti 21.09.2026 ***


        IF lv_bapi_error = abap_false. "Mod. A.Scotti 21.09.2026 ***
          CLEAR ls_last_mov.
          ls_last_mov-material_neg = ls_negstock-material_neg.
          ls_last_mov-material_pos = ls_negstock-material_pos.
          ls_last_mov-qty_mov      = ls_negstock-quantity_pos_mov.
          ls_last_mov-qty_par      = ls_negstock-quantity_neg_par.
          ls_last_mov-bwkey        = <fs_stock_adj>-bwkey.
        ENDIF.


        IF gv_test = abap_true.
          CLEAR: ls_negstock-mblnr, ls_negstock-mblnr_init.
        ENDIF.

        MODIFY zco_negstock FROM ls_negstock.
        COMMIT WORK AND WAIT.

        APPEND ls_negstock TO gt_salv_adj.
        CLEAR ls_negstock.

**Begin of Mod. A.Scotti 21.09.2026 ***

*      ELSE.
*
*        READ TABLE lt_negstock_values ASSIGNING FIELD-SYMBOL(<fs_negstock>)
*             WITH KEY mblnr        = <fs_stock_adj>-mblnr_n
*                      material_neg = <fs_stock_adj>-matnr
*                      material_pos = <fs_stock_adj>-matnr_de.
*        IF sy-subrc = 0.
*          <fs_negstock>-init_stock = abap_true.
*          <fs_negstock>-mblnr_init = lv_mblnr.
*          IF gv_test = abap_true.
*            CLEAR: <fs_negstock>-mblnr, <fs_negstock>-mblnr_init.
*          ENDIF.
*          MODIFY zco_negstock FROM <fs_negstock>.
*          COMMIT WORK AND WAIT.
*          APPEND <fs_negstock> TO gt_salv_adj.
*        ENDIF.
*
*      ENDIF.

      ELSE.

        READ TABLE lt_negstock_values ASSIGNING FIELD-SYMBOL(<fs_negstock>)
             WITH KEY mblnr        = <fs_stock_adj>-mblnr_n
                      material_neg = <fs_stock_adj>-matnr
                      material_pos = <fs_stock_adj>-matnr_de.

        IF sy-subrc = 0.

          IF lv_bapi_error = abap_true.

            "Storno fallito:
            "non impostare INIT_STOCK e non valorizzare MBLNR_INIT
            <fs_negstock>-bapi_message = lv_bapi_message.

            MODIFY zco_negstock FROM <fs_negstock>.
            COMMIT WORK AND WAIT.

            APPEND <fs_negstock> TO gt_salv_adj.

          ELSEIF gv_test = abap_true.

            "Modalità TEST:
            "la BAPI è stata rollbackata, quindi non modificare il DB
            APPEND <fs_negstock> TO gt_salv_adj.

          ELSE.

            "Storno realmente contabilizzato con successo
            <fs_negstock>-init_stock = abap_true.
            <fs_negstock>-mblnr_init = lv_mblnr.

            "Se un precedente tentativo di storno era fallito,
            "eliminiamo il vecchio messaggio di errore
            CLEAR <fs_negstock>-bapi_message.

            MODIFY zco_negstock FROM <fs_negstock>.
            COMMIT WORK AND WAIT.

            APPEND <fs_negstock> TO gt_salv_adj.

          ENDIF.

        ENDIF.

      ENDIF.

**End of Mod. A.Scotti 21.09.2026 ***
    ENDLOOP.
  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form init_par (unchanged from V1)
*&---------------------------------------------------------------------*
FORM init_par.

**Begin of Mod. A.Scotti 24.09.2026 ***
*  DATA lv_date TYPE sy-datum.
*
*  CALL FUNCTION 'MONTH_PLUS_DETERMINE'
*    EXPORTING
*      months  = -1
*      olddate = sy-datum
*    IMPORTING
*      newdate = lv_date.



* Determinazione del periodo precedente tramite MARV
  SELECT SINGLE vmgja,
                vmmon
    FROM marv
    WHERE bukrs = @gv_bukrs
    INTO @DATA(ls_marv).
**End of Mod. A.Scotti 24.09.2026 ***


  SELECT *
    FROM zco_negstock
      INTO TABLE @DATA(lt_stock)
*        WHERE lfgja       = @lv_date(4)  Mod. A.Scotti 24.09.2026 ***
*          AND lfmon        = @lv_date+4(2)   Mod. A.Scotti 24.09.2026 ***
WHERE lfgja = @ls_marv-vmgja  "Mod. A.Scotti 24.09.2026 ***
  AND lfmon = @ls_marv-vmmon  "Mod. A.Scotti 24.09.2026 ***
          AND material_neg IN @gr_matnr
          AND init_stock   = @abap_false
          AND ztest_mode   = @abap_false
          AND bukrs        = @gv_bukrs
          AND plant_neg    = @gv_werks
**Begin of Mod. A.Scotti 21.09.2026 ***
          AND mblnr <> @space "Significa fai lo storno solo se esiste il documento materiale originale
          AND quantity_pos_mov > 0. "Significa non creare storno per righe che non hanno movimentato alcuna quantità
**End of Mod. A.Scotti 21.09.2026 ***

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

  PERFORM goods_movement_par USING gt_neg_adj
                                   gv_pos
                                   'X'.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form update_mbew_par (unchanged from V1)
*&---------------------------------------------------------------------*
FORM update_mbew_par  USING    pt_pos_adj   TYPE tty_stock_adj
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

  LOOP AT pt_pos_adj ASSIGNING FIELD-SYMBOL(<lfs_adj>).
    READ TABLE pt_mbewh_adj WITH KEY matnr = <lfs_adj>-matnr
                                     bwkey = <lfs_adj>-bwkey
                            ASSIGNING FIELD-SYMBOL(<lfs_mbew>).
    IF sy-subrc = 0.
      <lfs_mbew>-quantity = <lfs_adj>-quantity_end.
    ENDIF.
  ENDLOOP.

  DELETE pt_mbewh_adj WHERE quantity <= 0.
ENDFORM.
