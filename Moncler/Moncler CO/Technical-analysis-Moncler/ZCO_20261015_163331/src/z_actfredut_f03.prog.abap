*&---------------------------------------------------------------------*
*& Include          Z_ACTFREDUT_F03
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Form post
*&---------------------------------------------------------------------*
FORM post.

  DATA: lt_matstock     TYPE TABLE OF ty_matstockpost,
        lt_matstock_rev TYPE TABLE OF ty_matstockpost,
        lt_acdoca       TYPE TABLE OF zv_actfredut_ac,
        lt_acdoca_rev   TYPE TABLE OF zv_actfredut_ac,
        lt_consumi      TYPE TABLE OF zv_actfredut_con,
        lt_consumi_rev  TYPE TABLE OF zv_actfredut_con,
        ls_matstock     TYPE ty_matstockpost,
        lv_dluttval     TYPE acdoca-hsl,
        lv_dltttval     TYPE acdoca-hsl,
        lv_hsl          TYPE acdoca-hsl,
        lv_werks        TYPE werks_d,
        lv_tabix        TYPE sy-tabix,
        lv_iter         TYPE sy-tabix.

  SELECT DISTINCT werks, prctr
    FROM zco_mtrmst
    FOR ALL ENTRIES IN @gt_matactval
      WHERE werks = @gt_matactval-werks
        AND bklas = 'ZFNG'
          INTO TABLE @DATA(lt_prctr).

  SELECT DISTINCT werks, rcntr
    FROM ztco_rtlcogs
    FOR ALL ENTRIES IN @gt_matactval
      WHERE werks = @gt_matactval-werks
        INTO TABLE @DATA(lt_rcntr).

  SELECT DISTINCT werks, COUNT(*) AS count
    FROM zcds_actfredut_mldoc_union( p_poper = @pa_poper,
                                  p_ryear = @pa_ryear ) AS cds
      WHERE rbukrs IN @so_bukrs
        AND werks IN @so_werks                                  "Modifica Gabriele Giovannangeli 19/05/2026
        AND bklas IN @gr_bklas
        GROUP BY werks
          INTO TABLE @DATA(lt_stk_count).

  "STOCK
  SORT gt_matactval BY werks.
  LOOP AT gt_matactval INTO DATA(ls_rows)
    GROUP BY ( werks = ls_rows-werks ) INTO DATA(ls_group).
    CLEAR: lv_tabix,
           lv_iter.
    LOOP AT GROUP ls_group INTO DATA(ls_grp_art).

*   L.A. - Fix: Remove materials with 0
*    IF ls_grp_art-dltttval IS INITIAL.
*      CONTINUE.
*    ENDIF.

      IF lv_tabix GE 998.
        lv_iter += lv_tabix.
        READ TABLE lt_stk_count ASSIGNING FIELD-SYMBOL(<fs_stk_count>) WITH KEY ls_grp_art-werks.
        IF sy-subrc EQ 0.
          DATA(lv_count) = <fs_stk_count>-count - lv_iter.
        ENDIF.
        lv_tabix = 1.
      ELSE.
        lv_tabix += 1.
      ENDIF.
      IF lv_werks NE ls_grp_art-werks.
        lv_werks = ls_grp_art-werks.
        lv_tabix = 1.
        READ TABLE lt_stk_count ASSIGNING <fs_stk_count> WITH KEY ls_grp_art-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_stk_count>-count - lv_iter.
        ENDIF.
      ENDIF.
      CLEAR gs_matstockpost.
      MOVE-CORRESPONDING ls_grp_art TO gs_matstockpost.
      CASE gs_matstockpost-bklas.
        WHEN 'ZFNG'.
          gs_matstockpost-racct = co_account_zfng.
        WHEN 'ZUNF'.
          gs_matstockpost-racct = co_account_zunf.
        WHEN 'ZNS1' .
          gs_matstockpost-racct = co_account_zns1.
        WHEN OTHERS.
      ENDCASE.
      gs_matstockpost-blart  = co_blart.
      gs_matstockpost-bldat  = gv_date_end.
      gs_matstockpost-budat  = gv_date_end.
      gs_matstockpost-zcount = lv_tabix.
      READ TABLE lt_rcntr ASSIGNING FIELD-SYMBOL(<fs_rcntr>) WITH KEY ls_grp_art-werks.
      IF sy-subrc EQ 0.
        gs_matstockpost-rcntr    = <fs_rcntr>-rcntr.
      ENDIF.
      APPEND gs_matstockpost TO lt_matstock.
      lv_dluttval += ls_grp_art-dluttval.
      lv_dltttval += ls_grp_art-dltttval.
      CLEAR: gs_matstockpost-dluttval,
             gs_matstockpost-dltttval,
             gs_matstockpost-racct,
             gs_matstockpost-zcount,
             gs_matstockpost-matnr.
      IF lines( lt_matstock ) GE 998 OR lv_tabix = lv_count.
        gs_matstockpost-dluttval = - lv_dluttval.
        gs_matstockpost-dltttval = - lv_dltttval.
        gs_matstockpost-racct    = co_account_counter.
        gs_matstockpost-zcount   = lv_tabix + 1.
        READ TABLE lt_prctr ASSIGNING FIELD-SYMBOL(<fs_prctr>) WITH KEY ls_grp_art-werks.
        IF sy-subrc EQ 0.
          gs_matstockpost-prctr    = <fs_prctr>-prctr.
        ENDIF.
        APPEND gs_matstockpost TO lt_matstock.
        CLEAR gs_matstockpost.
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_stk.
        APPEND LINES OF lt_matstock TO gt_matstockpost.
        lt_matstock_rev = VALUE #( FOR ls IN lt_matstock
                               ( poper    = gv_date_next+4(2)
                                 ryear    = gv_date_next(4)
                                 rbukrs   = ls-rbukrs
                                 rhcur    = ls-rhcur
                                 werks    = ls-werks
                                 matnr    = ls-matnr
                                 racct    = ls-racct
                                 dluttval = - ls-dluttval
                                 dltttval = - ls-dltttval
                                 bldat    = gv_date_next
                                 budat    = gv_date_next
                                 zcount   = ls-zcount
                                 prctr    = ls-prctr
                                 rcntr    = ls-rcntr
                                 blart    = ls-blart ) ).
        PERFORM bapi_acc_document USING lt_matstock_rev lt_acdoca lt_consumi co_stk.
        CLEAR: lt_matstock[],
               lv_dluttval,
               lv_dltttval,
               lv_count.
      ENDIF.
    ENDLOOP.
  ENDLOOP.
*  "CGS
  SELECT DISTINCT *
      FROM zcds_actfredut_acdoca( p_poper = @pa_poper,
                                  p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                                  "Modifica Gabriele Giovannangeli 19/05/2026
          INTO TABLE @DATA(lt_acdoca_init).
  IF lt_acdoca_init[] IS NOT INITIAL.
    SELECT DISTINCT werks, COUNT(*) * 3 AS count
      FROM zcds_actfredut_acdoca( p_poper = @pa_poper,
                                  p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                                  "Modifica Gabriele Giovannangeli 19/05/2026
          GROUP BY werks
            INTO TABLE @DATA(lt_cgs_count).
    SELECT DISTINCT werks, rcntr
      FROM ztco_rtlcogs
        FOR ALL ENTRIES IN @lt_acdoca_init
          WHERE werks = @lt_acdoca_init-werks
            INTO TABLE @DATA(lt_rcntr_acdoca).
  ENDIF.

  SORT lt_acdoca_init BY werks.
  CLEAR: lv_iter,
         lv_tabix,
         lv_count.
  LOOP AT lt_acdoca_init INTO DATA(ls_rows_ac)
    GROUP BY ( werks = ls_rows_ac-werks ) INTO DATA(ls_group_ac).
    CLEAR: lv_tabix,
           lv_iter.
    LOOP AT GROUP ls_group_ac INTO DATA(ls_grp_art_ac).
      IF lv_tabix GE 996.
        lv_iter += lv_tabix.
        READ TABLE lt_cgs_count ASSIGNING FIELD-SYMBOL(<fs_cgs_count>) WITH KEY ls_grp_art_ac-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cgs_count>-count - lv_iter.
        ENDIF.
        lv_tabix = 1.
      ELSE.
        lv_tabix += 1.
      ENDIF.
      IF lv_werks NE ls_grp_art_ac-werks.
        lv_werks = ls_grp_art_ac-werks.
        lv_tabix = 1.
        READ TABLE lt_cgs_count ASSIGNING <fs_cgs_count> WITH KEY ls_grp_art_ac-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cgs_count>-count - lv_iter.
        ENDIF.
      ENDIF.
      CLEAR gs_acdoca.
      MOVE-CORRESPONDING ls_grp_art_ac TO gs_acdoca.
      gs_acdoca-racct  = co_mp_hk.
      gs_acdoca-zcount = lv_tabix.
      gs_acdoca-budat  = gv_date_end.
      READ TABLE lt_rcntr ASSIGNING <fs_rcntr> WITH KEY ls_grp_art_ac-werks.
      IF sy-subrc EQ 0.
        gs_acdoca-rcntr = <fs_rcntr>-rcntr.
      ENDIF.
      READ TABLE gt_matactval ASSIGNING FIELD-SYMBOL(<fs_matactval>) WITH KEY poper  = pa_poper
                                                                              ryear  = pa_ryear
                                                                              rbukrs = ls_grp_art_ac-rbukrs
                                                                              werks  = ls_grp_art_ac-werks
                                                                              matnr  = ls_grp_art_ac-matnr.
      IF sy-subrc EQ 0.
        gs_acdoca-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dlmpval.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      lv_hsl += gs_acdoca-hsl.
      gs_acdoca-zcount += 1.
      lv_tabix += 1.
      gs_acdoca-racct = co_freight_hk.
      READ TABLE gt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = pa_poper
                                                                ryear  = pa_ryear
                                                                rbukrs = ls_grp_art_ac-rbukrs
                                                                werks  = ls_grp_art_ac-werks
                                                                matnr  = ls_grp_art_ac-matnr.
      IF sy-subrc EQ 0.
        gs_acdoca-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dltfrval.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      lv_hsl += gs_acdoca-hsl.
      gs_acdoca-zcount += 1.
      lv_tabix += 1.
      gs_acdoca-racct = co_duty_hk.
      READ TABLE gt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = pa_poper
                                                                ryear  = pa_ryear
                                                                rbukrs = ls_grp_art_ac-rbukrs
                                                                werks  = ls_grp_art_ac-werks
                                                                matnr  = ls_grp_art_ac-matnr.
      IF sy-subrc EQ 0.
        gs_acdoca-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dltduval.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      lv_hsl += gs_acdoca-hsl.
      CLEAR: gs_acdoca-hsl,
             gs_acdoca-racct,
             gs_acdoca-zcount,
             gs_acdoca-matnr.
      IF lines( lt_acdoca ) GE 996 OR lv_tabix = lv_count.
        gs_acdoca-hsl = - lv_hsl.
        gs_acdoca-racct    = co_acc_count.
        gs_acdoca-zcount   = lv_tabix + 1.
        READ TABLE lt_prctr ASSIGNING <fs_prctr> WITH KEY ls_grp_art_ac-werks.
        IF sy-subrc EQ 0.
          gs_acdoca-prctr    = <fs_prctr>-prctr.
        ENDIF.
        APPEND gs_acdoca TO lt_acdoca.
        CLEAR gs_acdoca.
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_cgs.
        APPEND LINES OF lt_acdoca TO gt_acdoca.
        lt_acdoca_rev = VALUE #( FOR lac IN lt_acdoca
                               ( rbukrs                    = lac-rbukrs
                                 werks                     = lac-werks
                                 ryear                     = gv_date_next(4)
                                 poper                     = gv_date_next+4(2)
                                 matnr                     = lac-matnr
                                 paobjnr                   = lac-paobjnr
                                 kunnr                     = lac-kunnr
                                 rcntr                     = lac-rcntr
                                 prctr                     = lac-prctr
                                 rhcur                     = lac-rhcur
                                 vkorg                     = lac-vkorg
                                 vtweg                     = lac-vtweg
                                 spart                     = lac-spart
                                 land1                     = lac-land1
                                 kunre                     = lac-kunre
                                 kunwe                     = lac-kunwe
                                 zz1_elementary_line_mse   = lac-zz1_elementary_line_mse
                                 zz1_prodseasonyear_mse    = lac-zz1_prodseasonyear_mse
                                 zz1_mcarea_mse            = lac-zz1_mcarea_mse
                                 zz1_ship_to_country_mse   = lac-zz1_ship_to_country_mse
                                 zz1_macro_line_mse        = lac-zz1_macro_line_mse
                                 zz1_market_mse            = lac-zz1_market_mse
                                 zz1_rsub_class_mse        = lac-zz1_rsub_class_mse
                                 zz1_group_line_mse        = lac-zz1_group_line_mse
                                 zz1_retail_class_mse      = lac-zz1_retail_class_mse
                                 zz1_region_mse            = lac-zz1_region_mse
                                 zz1_zz1_subchn1_mse_mse   = lac-zz1_zz1_subchn1_mse_mse
                                 zz1_merch_col_mse         = lac-zz1_merch_col_mse
                                 zz1_material_group_mse    = lac-zz1_material_group_mse
                                 zz1_channel_mse           = lac-zz1_channel_mse
                                 zz1_prodseasonality_mse   = lac-zz1_prodseasonality_mse
                                 zz1_gender_mse            = lac-zz1_gender_mse
                                 zz1_brand_mse             = lac-zz1_brand_mse
                                 zz1_zz1_subchn2_mse_mse   = lac-zz1_zz1_subchn2_mse_mse
                                 zzline                    = lac-zzline
                                 zzchannel                 = lac-zzchannel
                                 zzseason                  = lac-zzseason
                                 zzsalestyp                = lac-zzsalestyp
                                 zzmarket                  = lac-zzmarket
                                 zzbrand                   = lac-zzbrand
                                 budat                     = gv_date_next
                                 racct                     = lac-racct
                                 zcount                    = lac-zcount
                                 hsl                       = - lac-hsl
                                 co_megbtr                 = lac-co_megbtr ) ).
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca_rev lt_consumi co_cgs.
        CLEAR: lt_acdoca[],
               lv_hsl.
      ENDIF.
    ENDLOOP.
    IF lt_acdoca[] IS NOT INITIAL.
      CLEAR gs_acdoca.
      gs_acdoca-hsl      = - lv_hsl.
      gs_acdoca-racct    = co_acc_count.
      gs_acdoca-zcount   = lv_tabix + 1.
      gs_acdoca-werks    = lv_werks.
      gs_acdoca-budat    = gv_date_end.
      READ TABLE lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_ac>) INDEX 1.
      IF sy-subrc EQ 0.
        gs_acdoca-rhcur  = <fs_ac>-rhcur.
      ENDIF.
      READ TABLE lt_prctr ASSIGNING <fs_prctr> WITH KEY lv_werks.
      IF sy-subrc EQ 0.
        gs_acdoca-prctr  = <fs_prctr>-prctr.
      ENDIF.
      READ TABLE lt_rcntr ASSIGNING <fs_rcntr> WITH KEY lv_werks.
      IF sy-subrc EQ 0.
        gs_acdoca-rcntr  = <fs_rcntr>-rcntr.
      ENDIF.
      APPEND gs_acdoca TO lt_acdoca.
      CLEAR gs_acdoca.
      PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_cgs.
      APPEND LINES OF lt_acdoca TO gt_acdoca.
      lt_acdoca_rev = VALUE #( FOR lac IN lt_acdoca
                             ( rbukrs                    = lac-rbukrs
                               werks                     = lac-werks
                               ryear                     = gv_date_next(4)
                               poper                     = gv_date_next+4(2)
                               matnr                     = lac-matnr
                               paobjnr                   = lac-paobjnr
                               kunnr                     = lac-kunnr
                               rcntr                     = lac-rcntr
                               prctr                     = lac-prctr
                               rhcur                     = lac-rhcur
                               vkorg                     = lac-vkorg
                               vtweg                     = lac-vtweg
                               spart                     = lac-spart
                               land1                     = lac-land1
                               kunre                     = lac-kunre
                               kunwe                     = lac-kunwe
                               zz1_elementary_line_mse   = lac-zz1_elementary_line_mse
                               zz1_prodseasonyear_mse    = lac-zz1_prodseasonyear_mse
                               zz1_mcarea_mse            = lac-zz1_mcarea_mse
                               zz1_ship_to_country_mse   = lac-zz1_ship_to_country_mse
                               zz1_macro_line_mse        = lac-zz1_macro_line_mse
                               zz1_market_mse            = lac-zz1_market_mse
                               zz1_rsub_class_mse        = lac-zz1_rsub_class_mse
                               zz1_group_line_mse        = lac-zz1_group_line_mse
                               zz1_retail_class_mse      = lac-zz1_retail_class_mse
                               zz1_region_mse            = lac-zz1_region_mse
                               zz1_zz1_subchn1_mse_mse   = lac-zz1_zz1_subchn1_mse_mse
                               zz1_merch_col_mse         = lac-zz1_merch_col_mse
                               zz1_material_group_mse    = lac-zz1_material_group_mse
                               zz1_channel_mse           = lac-zz1_channel_mse
                               zz1_prodseasonality_mse   = lac-zz1_prodseasonality_mse
                               zz1_gender_mse            = lac-zz1_gender_mse
                               zz1_brand_mse             = lac-zz1_brand_mse
                               zz1_zz1_subchn2_mse_mse   = lac-zz1_zz1_subchn2_mse_mse
                               zzline                    = lac-zzline
                               zzchannel                 = lac-zzchannel
                               zzseason                  = lac-zzseason
                               zzsalestyp                = lac-zzsalestyp
                               zzmarket                  = lac-zzmarket
                               zzbrand                   = lac-zzbrand
                               budat                     = gv_date_next
                               racct                     = lac-racct
                               zcount                    = lac-zcount
                               hsl                       = - lac-hsl
                               co_megbtr                 = lac-co_megbtr ) ).
      PERFORM bapi_acc_document USING lt_matstock lt_acdoca_rev lt_consumi co_cgs.
      CLEAR: lt_acdoca[],
             lv_hsl.
    ENDIF.
  ENDLOOP.

  "CONSUMI
  SELECT DISTINCT *
    FROM zcds_actfredut_acdoca_cons( p_poper = @pa_poper,
                                     p_ryear = @pa_ryear )
      WHERE rbukrs IN @so_bukrs
        AND werks IN @so_werks                                  "Modifica Gabriele Giovannangeli 19/05/2026
        AND bklas in @gr_bklas                                  "L.A. - Fix: Filter BKLAS with set
        INTO TABLE @DATA(lt_acdoca_cons_init).
  IF lt_acdoca_cons_init[] IS NOT INITIAL.
    SELECT DISTINCT werks, COUNT(*) AS count
      FROM zcds_actfredut_acdoca_cons( p_poper = @pa_poper,
                                       p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                                  "Modifica Gabriele Giovannangeli 19/05/2026
          AND bklas in @gr_bklas                                  "L.A. - Fix: Filter BKLAS with set
          GROUP BY werks
            INTO TABLE @DATA(lt_cns_count).
  ENDIF.

  SORT lt_acdoca_cons_init BY werks.
  CLEAR: lv_iter,
         lv_tabix,
         lv_count.
  LOOP AT lt_acdoca_cons_init INTO DATA(ls_rows_cons)
  GROUP BY ( werks = ls_rows_cons-werks ) INTO DATA(ls_group_cons).
    CLEAR: lv_tabix,
           lv_iter.
    LOOP AT GROUP ls_group_cons INTO DATA(ls_grp_art_cons).
      IF lv_tabix GE 998.
        lv_iter += lv_tabix.
        READ TABLE lt_cns_count ASSIGNING FIELD-SYMBOL(<fs_cns_count>) WITH KEY ls_grp_art_cons-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cns_count>-count - lv_iter.
        ENDIF.
        lv_tabix = 1.
      ELSE.
        lv_tabix += 1.
      ENDIF.
      IF lv_werks NE ls_grp_art_cons-werks.
        lv_werks = ls_grp_art_cons-werks.
        lv_tabix = 1.
        READ TABLE lt_cns_count ASSIGNING <fs_cns_count> WITH KEY ls_grp_art_cons-werks.
        IF sy-subrc EQ 0.
          lv_count = <fs_cns_count>-count - lv_iter.
        ENDIF.
      ENDIF.
      CLEAR gs_consumi.
      MOVE-CORRESPONDING ls_grp_art_cons TO gs_consumi.
      gs_consumi-zcount = lv_tabix.
      gs_consumi-budat = gv_date_end.
      READ TABLE lt_rcntr ASSIGNING <fs_rcntr> WITH KEY ls_grp_art_cons-werks.
      IF sy-subrc EQ 0.
        gs_consumi-rcntr = <fs_rcntr>-rcntr.
      ENDIF.
      READ TABLE gt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = pa_poper
                                                                ryear  = pa_ryear
                                                                rbukrs = ls_grp_art_cons-rbukrs
                                                                werks  = ls_grp_art_cons-werks
                                                                matnr  = ls_grp_art_cons-matnr.
      IF sy-subrc EQ 0.
        gs_consumi-hsl = ls_grp_art_cons-co_megbtr * <fs_matactval>-dluttval.
      ENDIF.

      CASE  gs_consumi-racct.
        WHEN 'Z7550801'.
          gs_consumi-racct = 'Z7551801'.
        WHEN 'Z7600801'.
          gs_consumi-racct = 'Z7601801'.
        WHEN 'Z7450801'.
          gs_consumi-racct = 'Z7451801'.
        WHEN 'Z7400801'.
          gs_consumi-racct = 'Z7401801'.
        WHEN 'Z7550702'.
          gs_consumi-racct = 'Z7551702'.
        WHEN 'Z7600702'.
          gs_consumi-racct = 'Z7601702'.
        WHEN 'Z7450702'.
          gs_consumi-racct = 'Z7451702'.
        WHEN 'Z7400702'.
          gs_consumi-racct = 'Z7401702'.
        WHEN 'Z7550701'.
          gs_consumi-racct = 'Z7551701'.
        WHEN 'Z7600701'.
          gs_consumi-racct = 'Z7601701'.
        WHEN 'Z7450701'.
          gs_consumi-racct = 'Z7451701'.
        WHEN 'Z7400701'.
          gs_consumi-racct = 'Z7401701'.
        WHEN OTHERS.
      ENDCASE.

      APPEND gs_consumi TO lt_consumi.
      lv_hsl += gs_consumi-hsl.
      CLEAR: gs_consumi-hsl,
             gs_consumi-racct,
             gs_consumi-zcount,
             gs_consumi-matnr.
      IF lines( lt_consumi ) GE 998 OR lv_tabix = lv_count.
        gs_consumi-hsl   = - lv_hsl.
        gs_consumi-racct = co_acc_bal.
        gs_consumi-zcount   = lv_tabix + 1.
        READ TABLE lt_prctr ASSIGNING <fs_prctr> WITH KEY ls_grp_art_cons-werks.
        IF sy-subrc EQ 0.
          gs_consumi-prctr = <fs_prctr>-prctr.
        ENDIF.
        APPEND gs_consumi TO lt_consumi.
        CLEAR gs_consumi.
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_cns.
        APPEND LINES OF lt_consumi TO gt_consumi.
        lt_consumi_rev = VALUE #( FOR lcons IN lt_consumi
                                ( rbukrs    = lcons-rbukrs
                                  werks     = lcons-werks
                                  ryear     = gv_date_next(4)
                                  poper     = gv_date_next+4(2)
                                  matnr     = lcons-matnr
                                  rcntr     = lcons-rcntr
                                  prctr     = lcons-prctr
                                  rhcur      = lcons-rhcur
                                  racct     = lcons-racct
                                  budat     = gv_date_next
                                  hsl       = - lcons-hsl
                                  zcount    = lcons-zcount
                                  co_megbtr = lcons-co_megbtr ) ).
        PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi_rev co_cns.
        CLEAR: lt_consumi[],
               lv_hsl.
      ENDIF.
    ENDLOOP.
  ENDLOOP.
*Inizio modifiche Gabriele Giovannangeli 21/05/2026
  REFRESH gt_matactval_cdstot.
*  SELECT DISTINCT *
*    FROM zcds_actfredut_matactval( p_poper = @pa_poper,
*                                   p_ryear = @pa_ryear )
*      WHERE rbukrs IN @so_bukrs
*        AND werks IN @so_werks
*      INTO CORRESPONDING FIELDS OF TABLE @gt_matactval_cdstot.

  SELECT DISTINCT m~*,
                  c~racctmat,
                  c~racctfre,
                  c~racctdut,
                  c~racctmatr,
                  c~racctfrer,
                  c~racctdutr
    FROM zcds_actfredut_matactval( p_poper = @pa_poper,
                                   p_ryear = @pa_ryear ) AS m

    INNER JOIN zcds_actclosing AS c ON c~rbukrs = m~rbukrs
                                    AND c~werks = m~werks
      WHERE m~rbukrs IN @so_bukrs
        AND m~werks IN @so_werks
      INTO CORRESPONDING FIELDS OF TABLE @gt_combined.

  CLEAR:lt_matstock,
   lt_acdoca,
   lt_consumi_rev.

  LOOP AT gt_combined INTO gs_combined
  GROUP BY ( rbukrs = gs_combined-rbukrs ) INTO DATA(ls_group_bukrs).
    lv_tabix = 1.
    LOOP AT GROUP ls_group_bukrs INTO DATA(ls_grp).
      IF ls_grp-totstkvalmp IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = ls_grp-totstkvalmp.
        ls_matstock-racct    = ls_grp-racctmat.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvalfr IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = ls_grp-totstkvalfr.
        ls_matstock-racct    = ls_grp-racctfre.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvaldu IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = ls_grp-totstkvaldu.
        ls_matstock-racct    = ls_grp-racctdut.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvalmp IS NOT INITIAL.
        CLEAR ls_matstock.
        "---------------Valori Negativi------------------------
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = - ls_grp-totstkvalmp.
        ls_matstock-racct    = ls_grp-racctmatr.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvalfr IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = - ls_grp-totstkvalfr.
        ls_matstock-racct    = ls_grp-racctfrer.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-totstkvaldu IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-poper.
        ls_matstock-ryear    = ls_grp-ryear.
        ls_matstock-werks    = ls_grp-werks.
        ls_matstock-rbukrs   = ls_grp-rbukrs.
        ls_matstock-bldat    = gv_date_end.
        ls_matstock-budat    = gv_date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur      = ls_grp-rhcur.
        ls_matstock-dltttval = - ls_grp-totstkvaldu.
        ls_matstock-racct    = ls_grp-racctdutr.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      CLEAR ls_matstock.
    ENDLOOP.

    PERFORM bapi_acc_document USING lt_matstock lt_acdoca lt_consumi co_rep.
    CLEAR lt_matstock_rev.
    lt_matstock_rev = VALUE #( FOR lmat IN lt_matstock
                        ( rbukrs    = lmat-rbukrs
                          werks     = lmat-werks
                          ryear     = gv_date_next(4)
                          poper     = gv_date_next+4(2)
                          rhcur     = lmat-rhcur
                          racct     = lmat-racct
                          bldat     = gv_date_next
                          budat     = gv_date_next
                          dltttval  = - lmat-dltttval
                          zcount    = lmat-zcount ) ).
    PERFORM bapi_acc_document USING lt_matstock_rev lt_acdoca lt_consumi co_rep.
    CLEAR: lt_matstock,
           lt_matstock_rev.
  ENDLOOP.
*Fine modifiche Gabriele Giovannangeli 21/05/2026
ENDFORM.

*&---------------------------------------------------------------------*
*& Form bapi_acc_document
*&---------------------------------------------------------------------*
FORM bapi_acc_document USING lt_matstock TYPE tty_matstockpost
                             lt_acdoca   TYPE tty_actfredut_ac
                             lt_consumi  TYPE tty_actfredut_con
                             lv_costante.

  DATA: lt_accountgl      TYPE TABLE OF bapiacgl09,
        lt_currencyamount TYPE TABLE OF bapiaccr09,
        lt_extension2     TYPE TABLE OF bapiparex,
        lt_criteria       TYPE TABLE OF bapiackec9,
        lt_return         TYPE TABLE OF bapiret2,
        ls_documentheader TYPE bapiache09,
        ls_accountgl      TYPE bapiacgl09,
        ls_currencyamount TYPE bapiaccr09,
        ls_extension2     TYPE bapiparex,
        ls_criteria       TYPE bapiackec9,
        ls_return         TYPE bapiret2,
        lv_obj_type       TYPE  bapiache09-obj_type,
        lv_obj_key        TYPE  bapiache09-obj_key,
        lv_obj_sys        TYPE bapiache09-obj_sys,
        lv_tabix          TYPE sy-tabix,
        lv_count          TYPE sy-tabix,
        lv_reval(50)      TYPE c,
        lv_plant          TYPE werks_d.

  CLEAR: lv_tabix,
         lv_plant.
  CASE lv_costante.
    WHEN co_stk.
      lv_count = lines( lt_matstock ).
      lv_reval = co_stk_d.
      SORT lt_matstock BY zcount ASCENDING.
      LOOP AT lt_matstock ASSIGNING FIELD-SYMBOL(<fs_matstock>).
        lv_tabix = sy-tabix.
        IF <fs_matstock>-zcount EQ 1.
          CLEAR ls_documentheader.
          ls_documentheader-bus_act    = 'RFBU'.
          ls_documentheader-username   = sy-uname.
          ls_documentheader-header_txt = 'HEADER_TEXT'.
          ls_documentheader-comp_code  = <fs_matstock>-rbukrs.
          ls_documentheader-doc_date   = <fs_matstock>-bldat.
          ls_documentheader-pstng_date = <fs_matstock>-budat.
          ls_documentheader-fis_period = <fs_matstock>-poper.
          ls_documentheader-fisc_year  = <fs_matstock>-ryear.
          ls_documentheader-doc_type   = 'SA'.
          lv_plant = <fs_matstock>-werks.
        ENDIF.
        ls_accountgl-itemno_acc    = <fs_matstock>-zcount.
        ls_accountgl-gl_account    = <fs_matstock>-racct.
        ls_accountgl-item_text     = 'ITEM_TEXT'.
        ls_accountgl-fis_period    = <fs_matstock>-poper.
        ls_accountgl-fisc_year     = <fs_matstock>-ryear.
        ls_accountgl-comp_code     = <fs_matstock>-rbukrs.
        ls_accountgl-plant         = <fs_matstock>-werks.
        ls_accountgl-pstng_date    = <fs_matstock>-budat.
        ls_accountgl-costcenter    = <fs_matstock>-rcntr.
        ls_accountgl-profit_ctr    = <fs_matstock>-prctr.
        ls_accountgl-material_long = <fs_matstock>-matnr.
        IF lv_tabix = lines( lt_matstock ).
          READ TABLE gt_matactval ASSIGNING FIELD-SYMBOL(<fs_mat>) WITH KEY poper  = <fs_matstock>-poper
                                                                            ryear  = <fs_matstock>-ryear
                                                                            rbukrs = <fs_matstock>-rbukrs
                                                                            werks  = <fs_matstock>-werks
                                                                            matnr  = <fs_matstock>-matnr.
          IF sy-subrc EQ 0.
            ls_accountgl-quantity = <fs_mat>-lbkum.
            ls_accountgl-base_uom = 'EA'.
          ENDIF.
        ENDIF.
        ls_currencyamount-itemno_acc = <fs_matstock>-zcount.
        ls_currencyamount-currency   = <fs_matstock>-rhcur.
        ls_currencyamount-amt_doccur = <fs_matstock>-dltttval.
*        IF <fs_matstock>-rhcur = 'TWD'.
*          ls_currencyamount-amt_doccur = ls_currencyamount-amt_doccur * 100.
*        ENDIF.
        APPEND ls_accountgl TO lt_accountgl.
        APPEND ls_currencyamount TO lt_currencyamount.
        CLEAR: ls_accountgl,
               ls_currencyamount.
      ENDLOOP.

    WHEN co_cgs.
      lv_count = lines( lt_acdoca ).
      lv_reval = co_cgs_d.
      SORT lt_acdoca BY zcount ASCENDING.
      LOOP AT lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).
        lv_tabix = sy-tabix.
        IF <fs_acdoca>-zcount EQ 1.
          CLEAR ls_documentheader.
          ls_documentheader-bus_act    = 'RFBU'.
          ls_documentheader-username   = sy-uname.
          ls_documentheader-header_txt = 'HEADER_TEXT'.
          ls_documentheader-comp_code  = <fs_acdoca>-rbukrs.
          ls_documentheader-doc_date   = <fs_acdoca>-budat.
          ls_documentheader-pstng_date = <fs_acdoca>-budat.
          ls_documentheader-fis_period = <fs_acdoca>-poper.
          ls_documentheader-fisc_year  = <fs_acdoca>-ryear.
          ls_documentheader-doc_type   = 'SA'.
          lv_plant = <fs_acdoca>-werks.
        ENDIF.
        ls_accountgl-itemno_acc    = <fs_acdoca>-zcount.
        ls_accountgl-gl_account    = <fs_acdoca>-racct.
        ls_accountgl-item_text     = 'ITEM_TEXT'.
        ls_accountgl-fis_period    = <fs_acdoca>-poper.
        ls_accountgl-fisc_year     = <fs_acdoca>-ryear.
        ls_accountgl-comp_code     = <fs_acdoca>-rbukrs.
        ls_accountgl-plant         = <fs_acdoca>-werks.
        ls_accountgl-pstng_date    = <fs_acdoca>-budat.
        ls_accountgl-costcenter    = <fs_acdoca>-rcntr.
        ls_accountgl-material_long = <fs_acdoca>-matnr.
        IF lv_tabix = lines( lt_acdoca ).
          READ TABLE gt_matactval ASSIGNING <fs_mat> WITH KEY poper  = <fs_acdoca>-poper
                                                              ryear  = <fs_acdoca>-ryear
                                                              rbukrs = <fs_acdoca>-rbukrs
                                                              werks  = <fs_acdoca>-werks
                                                              matnr  = <fs_acdoca>-matnr.
          IF sy-subrc EQ 0.
            ls_accountgl-quantity = <fs_mat>-lbkum.
            ls_accountgl-base_uom = 'EA'.
          ENDIF.
        ENDIF.
        ls_currencyamount-itemno_acc = <fs_acdoca>-zcount.
        ls_currencyamount-currency   = <fs_acdoca>-rhcur.
        ls_currencyamount-amt_doccur = <fs_acdoca>-hsl.

        CONCATENATE <fs_acdoca>-zcount
                    <fs_acdoca>-zzline
                    <fs_acdoca>-zzchannel
                    <fs_acdoca>-zzseason
                    <fs_acdoca>-zzsalestyp
                    <fs_acdoca>-zzmarket
                    <fs_acdoca>-zzbrand
                    <fs_acdoca>-paobjnr
*                    <fs_acdoca>-zzlifnr
*                    <fs_acdoca>-kunnr
                    INTO ls_extension2-valuepart1 RESPECTING BLANKS.
        ls_extension2-structure = 'CI_COBL'.

        APPEND ls_extension2 TO lt_extension2.
        APPEND ls_accountgl TO lt_accountgl.
        APPEND ls_currencyamount TO lt_currencyamount.
        CLEAR: ls_accountgl,
               ls_currencyamount,
               ls_extension2.
*               ls_criteria.
      ENDLOOP.
    WHEN co_cns.
      lv_count = lines( lt_consumi ).
      lv_reval = co_cns_d.
      SORT lt_consumi BY zcount ASCENDING.
      LOOP AT lt_consumi ASSIGNING FIELD-SYMBOL(<fs_consumi>).
        lv_tabix = sy-tabix.
        IF <fs_consumi>-zcount EQ 1.
          CLEAR ls_documentheader.
          ls_documentheader-bus_act    = 'RFBU'.
          ls_documentheader-username   = sy-uname.
          ls_documentheader-header_txt = 'HEADER_TEXT'.
          ls_documentheader-comp_code  = <fs_consumi>-rbukrs.
          ls_documentheader-pstng_date = <fs_consumi>-budat.
          ls_documentheader-doc_date   = <fs_consumi>-budat.
          ls_documentheader-fis_period = <fs_consumi>-poper.
          ls_documentheader-fisc_year  = <fs_consumi>-ryear.
          ls_documentheader-doc_type   = 'SA'.
          lv_plant = <fs_consumi>-werks.
        ENDIF.
        ls_accountgl-itemno_acc    = <fs_consumi>-zcount.
        ls_accountgl-gl_account    = <fs_consumi>-racct.
        ls_accountgl-item_text     = 'ITEM_TEXT'.
        ls_accountgl-fis_period    = <fs_consumi>-poper.
        ls_accountgl-fisc_year     = <fs_consumi>-ryear.
        ls_accountgl-comp_code     = <fs_consumi>-rbukrs.
        ls_accountgl-plant         = <fs_consumi>-werks.
        ls_accountgl-pstng_date    = <fs_consumi>-budat.
        ls_accountgl-value_date    = <fs_consumi>-budat.
        ls_accountgl-costcenter    = <fs_consumi>-rcntr.
        ls_accountgl-profit_ctr    = <fs_consumi>-prctr.
        ls_accountgl-material_long = <fs_consumi>-matnr.
        IF lv_tabix = lines( lt_consumi ).
          READ TABLE gt_matactval ASSIGNING <fs_mat> WITH KEY poper  = <fs_consumi>-poper
                                                              ryear  = <fs_consumi>-ryear
                                                              rbukrs = <fs_consumi>-rbukrs
                                                              werks  = <fs_consumi>-werks
                                                              matnr  = <fs_consumi>-matnr.
          IF sy-subrc EQ 0.
            ls_accountgl-quantity = <fs_mat>-lbkum.
            ls_accountgl-base_uom = 'EA'.
          ENDIF.
        ENDIF.
        ls_currencyamount-itemno_acc = <fs_consumi>-zcount.
        ls_currencyamount-currency   = <fs_consumi>-rhcur.
        ls_currencyamount-amt_doccur = <fs_consumi>-hsl.
        APPEND ls_accountgl TO lt_accountgl.
        APPEND ls_currencyamount TO lt_currencyamount.
        CLEAR: ls_accountgl,
               ls_currencyamount.
      ENDLOOP.
*Inizio modifiche Gabriele Giovannangeli 22/05/2026
    WHEN co_rep.
      CLEAR: lv_tabix.
      SORT lt_matstock BY zcount ASCENDING.

      lv_count = lines( lt_matstock ).
      lv_reval = co_clo_d.

      SELECT DISTINCT z~*
      FROM zcds_actclosing AS z
      INNER JOIN @lt_matstock AS l ON z~rbukrs = l~rbukrs
                                 AND z~werks = l~werks
      INTO TABLE @DATA(lt_actclosing).

      " Conversione valute non-standard TCURX per posting REP
      SELECT currkey, currdec
        FROM tcurx
        INTO TABLE @DATA(lt_tcurx_rep).

      LOOP AT lt_matstock ASSIGNING <fs_matstock>.
        READ TABLE lt_actclosing ASSIGNING FIELD-SYMBOL(<fs_actclosing>) WITH KEY rbukrs = <fs_matstock>-rbukrs
                                                                                  werks = <fs_matstock>-werks.
        IF sy-subrc EQ 0.
          CLEAR gs_actclosing.
          IF <fs_matstock>-zcount EQ 1.
            CLEAR ls_documentheader.
            ls_documentheader-bus_act    = 'RFBU'.
            ls_documentheader-username   = sy-uname.
            ls_documentheader-header_txt = 'HEADER_TEXT'.
            ls_documentheader-comp_code  = <fs_matstock>-rbukrs.
            ls_documentheader-doc_date   = <fs_matstock>-bldat.
            ls_documentheader-pstng_date = <fs_matstock>-budat.
            ls_documentheader-fis_period = <fs_matstock>-poper.
            ls_documentheader-fisc_year  = <fs_matstock>-ryear.
            ls_documentheader-doc_type   = <fs_actclosing>-blart.
          ENDIF.
          ls_accountgl-itemno_acc    = <fs_matstock>-zcount.
          ls_accountgl-gl_account    = <fs_matstock>-racct.
          ls_accountgl-item_text     = 'ITEM_TEXT'.
          ls_accountgl-fis_period    = <fs_matstock>-poper.
          ls_accountgl-fisc_year     = <fs_matstock>-ryear.
          ls_accountgl-comp_code     = <fs_matstock>-rbukrs.
          ls_accountgl-plant         = <fs_matstock>-werks.
          ls_accountgl-pstng_date    = <fs_matstock>-budat.
          ls_accountgl-costcenter    = <fs_actclosing>-rcntr.
          ls_accountgl-profit_ctr    = <fs_actclosing>-prctr.
          ls_currencyamount-itemno_acc = <fs_matstock>-zcount.
          ls_currencyamount-currency   = <fs_matstock>-rhcur.
          ls_currencyamount-amt_doccur = <fs_matstock>-dltttval.
          DATA(lv_dec_rep) = 2.
          IF line_exists( lt_tcurx_rep[ currkey = <fs_matstock>-rhcur ] ).
            lv_dec_rep = lt_tcurx_rep[ currkey = <fs_matstock>-rhcur ]-currdec.
          ENDIF.
          IF lv_dec_rep <> 2.
            DATA(lv_fac_rep) = SWITCH decfloat34( lv_dec_rep
              WHEN 0 THEN 100 WHEN 1 THEN 10
              WHEN 3 THEN '0.1' WHEN 4 THEN '0.01' WHEN 5 THEN '0.001'
              ELSE 1 ).
            ls_currencyamount-amt_doccur = ls_currencyamount-amt_doccur * lv_fac_rep.
          ENDIF.

          <fs_matstock>-prctr          = <fs_actclosing>-prctr.
          <fs_matstock>-rcntr          = <fs_actclosing>-rcntr.
          <fs_matstock>-blart          = <fs_actclosing>-blart.
          MOVE-CORRESPONDING <fs_matstock> TO gs_actclosing.
          IF lv_dec_rep <> 2.
            gs_actclosing-dltttval = gs_actclosing-dltttval * lv_fac_rep.
          ENDIF.
          APPEND gs_actclosing TO gt_actclosing.

*          CONCATENATE <fs_matstock>-zcount
*                      <fs_actclosing>-zzline
**                    <fs_acdoca>-zzchannel
*                      <fs_actclosing>-zzseason
**                    <fs_acdoca>-zzsalestyp
**                    <fs_acdoca>-zzmarket
*                      <fs_actclosing>-zzbrand
**                    <fs_acdoca>-paobjnr
*              INTO ls_extension2-valuepart1 RESPECTING BLANKS.

          ls_extension2-valuepart1(10)   = <fs_matstock>-zcount.
          ls_extension2-valuepart1+10(8) = <fs_actclosing>-zzline.
          ls_extension2-valuepart1+18(7) = <fs_actclosing>-zzchannel.
          ls_extension2-valuepart1+25(5) = <fs_actclosing>-zzseason.
          ls_extension2-valuepart1+34(2) = <fs_actclosing>-zzbrand.
          ls_extension2-structure = 'CI_COBL'.
          APPEND ls_extension2 TO lt_extension2.
          APPEND ls_accountgl TO lt_accountgl.
          APPEND ls_currencyamount TO lt_currencyamount.
          CLEAR: ls_accountgl,
                 ls_currencyamount,
                 lv_tabix,
                 ls_extension2.
        ENDIF.
      ENDLOOP.

*Fine modifiche Gabriele Giovannangeli 22/05/2026
    WHEN OTHERS.
      "Do nothing
  ENDCASE.

**************************************************************
* Post data
**************************************************************

* Skip BAPI if no GL lines or all amounts are zero
  IF lt_accountgl[] IS INITIAL.
    RETURN.
  ENDIF.

  DATA(lv_total_amt) = REDUCE decfloat34( INIT sum = CONV decfloat34( 0 )
                                           FOR ls_curr IN lt_currencyamount
                                           NEXT sum += abs( ls_curr-amt_doccur ) ).
  IF lv_total_amt IS INITIAL.
    RETURN.
  ENDIF.


  IF lv_costante = co_cgs OR lv_costante = co_rep.
    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
        EXPORTING
          documentheader = ls_documentheader
        IMPORTING
          obj_type       = lv_obj_type
          obj_key        = lv_obj_key
          obj_sys        = lv_obj_sys
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          extension2     = lt_extension2
          return         = lt_return.
    ELSEIF p_sim = abap_true.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_CHECK'
        EXPORTING
          documentheader = ls_documentheader
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          extension2     = lt_extension2
          return         = lt_return.
    ENDIF.
  ELSE.
    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
        EXPORTING
          documentheader = ls_documentheader
        IMPORTING
          obj_type       = lv_obj_type
          obj_key        = lv_obj_key
          obj_sys        = lv_obj_sys
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          return         = lt_return.
    ELSEIF p_sim = abap_true.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_CHECK'
        EXPORTING
          documentheader = ls_documentheader
        TABLES
          accountgl      = lt_accountgl
          currencyamount = lt_currencyamount
          return         = lt_return.
    ENDIF.
  ENDIF.

*Begin L.A. - Fix: Detailed error feedback
* LOOP AT lt_return INTO ls_return WHERE type CA 'EAX'.
  LOOP AT lt_return INTO ls_return FROM 2 WHERE type CA 'EAX'.      "Salta direttamente la prima riga per avere un errore più specifico
*End L.A. - Fix: Detailed error feedback

    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
    ENDIF.
    PERFORM prepare_output USING 'E' lv_obj_key ls_return lv_count lv_plant ls_documentheader lv_reval.
    EXIT.
  ENDLOOP.

  IF sy-subrc <> 0.
    IF p_sim = abap_false.
      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        EXPORTING
          wait = 'X'.
    ENDIF.
    PERFORM prepare_output USING 'S' lv_obj_key ls_return lv_count lv_plant ls_documentheader lv_reval.

  ENDIF.

ENDFORM.
