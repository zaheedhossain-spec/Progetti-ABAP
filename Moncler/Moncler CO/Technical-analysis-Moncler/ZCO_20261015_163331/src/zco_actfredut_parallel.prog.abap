*&---------------------------------------------------------------------*
*& Report Z_ACTFREDUT_PARALLEL
*&---------------------------------------------------------------------*
*& Versione parallelizzata di Z_ACTFREDUT per la modalità p_s2 (Posting)
*& Usa CL_ABAP_PARALLEL per eseguire STK/CGS/CNS per plant in parallelo.
*& REP (FP Closing) rimane sequenziale (è per bukrs, non per plant).
*& Le modalità p_s1, p_s3, p_s4 restano invariate (sequenziali).
*&---------------------------------------------------------------------*
REPORT zco_actfredut_parallel.

*======================================================================*
* INCLUDE standard (riutilizzate senza modifiche)
*======================================================================*
INCLUDE z_actfredut_top.
INCLUDE z_actfredut_f01.
INCLUDE z_actfredut_f02.
INCLUDE z_actfredut_f03.

*======================================================================*
* SELECTION-SCREEN aggiuntivo: parametri parallelismo
*======================================================================*
SELECTION-SCREEN BEGIN OF BLOCK bl_par WITH FRAME TITLE TEXT-par.
  PARAMETERS: pa_ntask TYPE i DEFAULT 8,
              pa_timeo TYPE i DEFAULT 600,
              pa_perce TYPE i DEFAULT 50.
SELECTION-SCREEN END OF BLOCK bl_par.

*======================================================================*
* TIPI per la parallelizzazione
*======================================================================*
CLASS lcl_par_types DEFINITION.
  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_range_bukrs,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE bukrs,
        high   TYPE bukrs,
      END OF ty_range_bukrs,
      tty_range_bukrs TYPE TABLE OF ty_range_bukrs WITH DEFAULT KEY,

      BEGIN OF ty_range_werks,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE werks_d,
        high   TYPE werks_d,
      END OF ty_range_werks,
      tty_range_werks TYPE TABLE OF ty_range_werks WITH DEFAULT KEY,

      BEGIN OF ty_range_bklas,
        sign   TYPE c LENGTH 1,
        option TYPE c LENGTH 2,
        low    TYPE bklas,
        high   TYPE bklas,
      END OF ty_range_bklas,
      tty_range_bklas TYPE TABLE OF ty_range_bklas WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_shared_data,
        poper     TYPE poper,
        ryear     TYPE ryear,
        date_end  TYPE sy-datum,
        date_next TYPE sy-datum,
        sim       TYPE xfeld,
        matactval TYPE TABLE OF ty_matactval WITH DEFAULT KEY,
        so_bukrs  TYPE tty_range_bukrs,
        so_werks  TYPE tty_range_werks,
        gr_bklas  TYPE tty_range_bklas,
      END OF ty_shared_data.

    TYPES:
      BEGIN OF ty_task_input,
        werks     TYPE werks_d,
        rbukrs    TYPE bukrs,
        task_type TYPE c LENGTH 3,
      END OF ty_task_input.

    TYPES:
      tty_werks TYPE STANDARD TABLE OF werks_d WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_task_result,
        werks        TYPE werks_d,
        output       TYPE TABLE OF ty_output WITH DEFAULT KEY,
        matstockpost TYPE TABLE OF ty_matstockpost WITH DEFAULT KEY,
        acdoca       TYPE TABLE OF zv_actfredut_ac WITH DEFAULT KEY,
        consumi      TYPE TABLE OF zv_actfredut_con WITH DEFAULT KEY,
        actclosing   TYPE TABLE OF ty_actclosing WITH DEFAULT KEY,
        errors       TYPE TABLE OF string WITH DEFAULT KEY,
      END OF ty_task_result.

ENDCLASS.

*======================================================================*
* WORKER: esegue UN singolo task (plant + tipo STK/CGS/CNS)
*----------------------------------------------------------------------*
* Architettura FLAT: l'orchestratore crea N_plants × 3 task
* e li lancia tutti con un'unica run() con p_num_tasks = pa_ntask.
* In qualsiasi istante, al massimo pa_ntask DIA WP sono occupati.
* Es: pa_ntask=4, 10 plant → 30 task totali, ma solo 4 girano alla volta.
*======================================================================*
CLASS lcl_par_subtask DEFINITION
  INHERITING FROM cl_abap_parallel.

  PUBLIC SECTION.
    METHODS do REDEFINITION.

  PRIVATE SECTION.
    DATA: ms_shared       TYPE lcl_par_types=>ty_shared_data,
          mv_werks        TYPE werks_d,
          mv_bukrs        TYPE bukrs,
          mv_task_type    TYPE c LENGTH 3,
          mt_matactval    TYPE TABLE OF ty_matactval,
          mt_output       TYPE TABLE OF ty_output,
          mt_matstockpost TYPE TABLE OF ty_matstockpost,
          mt_acdoca       TYPE TABLE OF zv_actfredut_ac,
          mt_consumi      TYPE TABLE OF zv_actfredut_con,
          mt_actclosing   TYPE TABLE OF ty_actclosing,
          mv_doc          TYPE int2.

    METHODS:
      process_stk,
      process_cgs,
      process_cns,
      process_rep,
      call_bapi
        IMPORTING
          it_matstock TYPE tty_matstockpost
          it_acdoca   TYPE tty_actfredut_ac
          it_consumi  TYPE tty_actfredut_con
          iv_costante TYPE clike.

ENDCLASS.

*======================================================================*
* IMPLEMENTATION: lcl_par_subtask (worker STK/CGS/CNS)
*----------------------------------------------------------------------*
* Ogni istanza di questo worker esegue UN tipo di posting (STK, CGS o CNS)
* per UN singolo plant. Gira in un DIA work process via aRFC.
*
* Il metodo run() dell'orchestratore lancia N×3 task con p_num_tasks=pa_ntask.
* Internamente CL_ABAP_PARALLEL fa:
*   CALL FUNCTION 'DO' STARTING NEW TASK (per i primi pa_ntask task)
*   WAIT FOR ASYNCHRONOUS TASKS UNTIL tutti completati
*   → appena un WP si libera, lancia il task successivo dalla coda
*
* Risultato: in qualsiasi istante, al massimo pa_ntask DIA WP sono occupati.
*======================================================================*

CLASS lcl_par_subtask IMPLEMENTATION.

  METHOD do.
    DATA: ls_result     TYPE lcl_par_types=>ty_task_result,
          ls_task_input TYPE lcl_par_types=>ty_task_input.

    "--- DESERIALIZZAZIONE ---
    " p_in_all: dati condivisi (periodo, anno, date, matactval, ranges)
    " p_in: input specifico (plant + tipo STK/CGS/CNS)
    IMPORT shared = ms_shared FROM DATA BUFFER p_in_all.
    IMPORT task_input = ls_task_input FROM DATA BUFFER p_in.

    mv_werks     = ls_task_input-werks.
    mv_bukrs     = ls_task_input-rbukrs.
    mv_task_type = ls_task_input-task_type.
    mt_matactval = ms_shared-matactval.

    TRY.
        CASE mv_task_type.
          WHEN 'STK'.
            process_stk( ).
          WHEN 'CGS'.
            process_cgs( ).
          WHEN 'CNS'.
            process_cns( ).
          WHEN 'REP'.
            process_rep( ).
        ENDCASE.

      CATCH cx_root INTO DATA(lx_err).
        APPEND lx_err->get_text( ) TO ls_result-errors.
    ENDTRY.

    ls_result-werks        = mv_werks.
    ls_result-output       = mt_output.
    ls_result-matstockpost = mt_matstockpost.
    ls_result-acdoca       = mt_acdoca.
    ls_result-consumi      = mt_consumi.
    ls_result-actclosing   = mt_actclosing.

*    WAIT UP TO 30 SECONDS.

    EXPORT result = ls_result TO DATA BUFFER p_out.
  ENDMETHOD.

  METHOD process_stk.
    DATA: lt_matstock      TYPE TABLE OF ty_matstockpost,
          lt_matstock_rev  TYPE TABLE OF ty_matstockpost,
          lt_acdoca_empty  TYPE TABLE OF zv_actfredut_ac,
          lt_consumi_empty TYPE TABLE OF zv_actfredut_con,
          ls_matstock      TYPE ty_matstockpost,
          lv_dluttval      TYPE acdoca-hsl,
          lv_dltttval      TYPE acdoca-hsl,
          lv_werks         TYPE werks_d,
          lv_tabix         TYPE sy-tabix,
          lv_iter          TYPE sy-tabix.

    SELECT DISTINCT werks, prctr
      FROM zco_mtrmst
      FOR ALL ENTRIES IN @mt_matactval
        WHERE werks = @mt_matactval-werks
          AND bklas = 'ZFNG'
            INTO TABLE @DATA(lt_prctr).

    SELECT DISTINCT werks, rcntr
      FROM ztco_rtlcogs
      FOR ALL ENTRIES IN @mt_matactval
        WHERE werks = @mt_matactval-werks
          INTO TABLE @DATA(lt_rcntr).

    SELECT DISTINCT werks, COUNT(*) AS count
      FROM zcds_actfredut_mldoc_union( p_poper = @ms_shared-poper,
                                    p_ryear = @ms_shared-ryear ) AS cds
        WHERE rbukrs IN @ms_shared-so_bukrs
          AND werks = @mv_werks
          AND bklas IN @ms_shared-gr_bklas
          GROUP BY werks
            INTO TABLE @DATA(lt_stk_count).

    SORT mt_matactval BY werks.
    LOOP AT mt_matactval INTO DATA(ls_rows)
      WHERE werks = mv_werks
      GROUP BY ( werks = ls_rows-werks ) INTO DATA(ls_group).
      CLEAR: lv_tabix, lv_iter.
      LOOP AT GROUP ls_group INTO DATA(ls_grp_art).
        IF lv_tabix >= 998.
          lv_iter += lv_tabix.
          READ TABLE lt_stk_count ASSIGNING FIELD-SYMBOL(<fs_stk_count>) WITH KEY werks = ls_grp_art-werks.
          IF sy-subrc = 0.
            DATA(lv_count) = <fs_stk_count>-count - lv_iter.
          ENDIF.
          lv_tabix = 1.
        ELSE.
          lv_tabix += 1.
        ENDIF.
        IF lv_werks <> ls_grp_art-werks.
          lv_werks = ls_grp_art-werks.
          lv_tabix = 1.
          READ TABLE lt_stk_count ASSIGNING <fs_stk_count> WITH KEY werks = ls_grp_art-werks.
          IF sy-subrc = 0.
            lv_count = <fs_stk_count>-count - lv_iter.
          ENDIF.
        ENDIF.
        CLEAR ls_matstock.
        MOVE-CORRESPONDING ls_grp_art TO ls_matstock.
        CASE ls_matstock-bklas.
          WHEN 'ZFNG'.
            ls_matstock-racct = co_account_zfng.
          WHEN 'ZUNF'.
            ls_matstock-racct = co_account_zunf.
          WHEN 'ZNS1'.
            ls_matstock-racct = co_account_zns1.
          WHEN OTHERS.
        ENDCASE.
        ls_matstock-blart  = co_blart.
        ls_matstock-bldat  = ms_shared-date_end.
        ls_matstock-budat  = ms_shared-date_end.
        ls_matstock-zcount = lv_tabix.
        READ TABLE lt_rcntr ASSIGNING FIELD-SYMBOL(<fs_rcntr>) WITH KEY werks = ls_grp_art-werks.
        IF sy-subrc = 0.
          ls_matstock-rcntr = <fs_rcntr>-rcntr.
        ENDIF.
        APPEND ls_matstock TO lt_matstock.
        lv_dluttval += ls_grp_art-dluttval.
        lv_dltttval += ls_grp_art-dltttval.
        CLEAR: ls_matstock-dluttval, ls_matstock-dltttval,
               ls_matstock-racct, ls_matstock-zcount, ls_matstock-matnr.
        IF lines( lt_matstock ) >= 998 OR lv_tabix = lv_count.
          ls_matstock-dluttval = - lv_dluttval.
          ls_matstock-dltttval = - lv_dltttval.
          ls_matstock-racct    = co_account_counter.
          ls_matstock-zcount   = lv_tabix + 1.
          READ TABLE lt_prctr ASSIGNING FIELD-SYMBOL(<fs_prctr>) WITH KEY werks = ls_grp_art-werks.
          IF sy-subrc = 0.
            ls_matstock-prctr = <fs_prctr>-prctr.
          ENDIF.
          APPEND ls_matstock TO lt_matstock.
          CLEAR ls_matstock.
          call_bapi( it_matstock = lt_matstock it_acdoca = lt_acdoca_empty it_consumi = lt_consumi_empty iv_costante = co_stk ).
          APPEND LINES OF lt_matstock TO mt_matstockpost.
          lt_matstock_rev = VALUE #( FOR ls IN lt_matstock
                                 ( poper    = ms_shared-date_next+4(2)
                                   ryear    = ms_shared-date_next(4)
                                   rbukrs   = ls-rbukrs
                                   rhcur    = ls-rhcur
                                   werks    = ls-werks
                                   matnr    = ls-matnr
                                   racct    = ls-racct
                                   dluttval = - ls-dluttval
                                   dltttval = - ls-dltttval
                                   bldat    = ms_shared-date_next
                                   budat    = ms_shared-date_next
                                   zcount   = ls-zcount
                                   prctr    = ls-prctr
                                   rcntr    = ls-rcntr
                                   blart    = ls-blart ) ).
          call_bapi( it_matstock = lt_matstock_rev it_acdoca = lt_acdoca_empty it_consumi = lt_consumi_empty iv_costante = co_stk ).
          CLEAR: lt_matstock[], lv_dluttval, lv_dltttval, lv_count.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD process_cgs.
    DATA: lt_acdoca         TYPE TABLE OF zv_actfredut_ac,
          lt_acdoca_rev     TYPE TABLE OF zv_actfredut_ac,
          lt_matstock_empty TYPE TABLE OF ty_matstockpost,
          lt_consumi_empty  TYPE TABLE OF zv_actfredut_con,
          lv_hsl            TYPE acdoca-hsl,
          lv_werks          TYPE werks_d,
          lv_tabix          TYPE sy-tabix,
          lv_iter           TYPE sy-tabix.

    DATA gs_acdoca_loc TYPE zv_actfredut_ac.

    SELECT DISTINCT werks, prctr
      FROM zco_mtrmst
      FOR ALL ENTRIES IN @mt_matactval
        WHERE werks = @mt_matactval-werks
          AND bklas = 'ZFNG'
            INTO TABLE @DATA(lt_prctr).

    SELECT DISTINCT werks, rcntr
      FROM ztco_rtlcogs
      FOR ALL ENTRIES IN @mt_matactval
        WHERE werks = @mt_matactval-werks
          INTO TABLE @DATA(lt_rcntr).

    SELECT DISTINCT *
        FROM zcds_actfredut_acdoca( p_poper = @ms_shared-poper,
                                    p_ryear = @ms_shared-ryear )
          WHERE rbukrs IN @ms_shared-so_bukrs
            AND werks = @mv_werks
            INTO TABLE @DATA(lt_acdoca_init).

    IF lt_acdoca_init[] IS INITIAL.
      RETURN.
    ENDIF.

    SELECT DISTINCT werks, COUNT(*) * 3 AS count
      FROM zcds_actfredut_acdoca( p_poper = @ms_shared-poper,
                                  p_ryear = @ms_shared-ryear )
        WHERE rbukrs IN @ms_shared-so_bukrs
          AND werks = @mv_werks
          GROUP BY werks
            INTO TABLE @DATA(lt_cgs_count).

    DATA(lv_count) = 0.
    SORT lt_acdoca_init BY werks.
    CLEAR: lv_iter, lv_tabix.
    LOOP AT lt_acdoca_init INTO DATA(ls_rows_ac)
      GROUP BY ( werks = ls_rows_ac-werks ) INTO DATA(ls_group_ac).
      CLEAR: lv_tabix, lv_iter.
      LOOP AT GROUP ls_group_ac INTO DATA(ls_grp_art_ac).
        IF lv_tabix >= 996.
          lv_iter += lv_tabix.
          READ TABLE lt_cgs_count ASSIGNING FIELD-SYMBOL(<fs_cgs_count>) WITH KEY werks = ls_grp_art_ac-werks.
          IF sy-subrc = 0.
            lv_count = <fs_cgs_count>-count - lv_iter.
          ENDIF.
          lv_tabix = 1.
        ELSE.
          lv_tabix += 1.
        ENDIF.
        IF lv_werks <> ls_grp_art_ac-werks.
          lv_werks = ls_grp_art_ac-werks.
          lv_tabix = 1.
          READ TABLE lt_cgs_count ASSIGNING <fs_cgs_count> WITH KEY werks = ls_grp_art_ac-werks.
          IF sy-subrc = 0.
            lv_count = <fs_cgs_count>-count - lv_iter.
          ENDIF.
        ENDIF.
        CLEAR gs_acdoca_loc.
        MOVE-CORRESPONDING ls_grp_art_ac TO gs_acdoca_loc.
        gs_acdoca_loc-racct  = co_mp_hk.
        gs_acdoca_loc-zcount = lv_tabix.
        gs_acdoca_loc-budat  = ms_shared-date_end.
        READ TABLE lt_rcntr ASSIGNING FIELD-SYMBOL(<fs_rcntr>) WITH KEY werks = ls_grp_art_ac-werks.
        IF sy-subrc = 0.
          gs_acdoca_loc-rcntr = <fs_rcntr>-rcntr.
        ENDIF.
        READ TABLE mt_matactval ASSIGNING FIELD-SYMBOL(<fs_matactval>) WITH KEY poper  = ms_shared-poper
                                                                                ryear  = ms_shared-ryear
                                                                                rbukrs = ls_grp_art_ac-rbukrs
                                                                                werks  = ls_grp_art_ac-werks
                                                                                matnr  = ls_grp_art_ac-matnr.
        IF sy-subrc = 0.
          gs_acdoca_loc-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dlmpval.
        ENDIF.
        APPEND gs_acdoca_loc TO lt_acdoca.
        lv_hsl += gs_acdoca_loc-hsl.
        gs_acdoca_loc-zcount += 1.
        lv_tabix += 1.
        gs_acdoca_loc-racct = co_freight_hk.
        READ TABLE mt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = ms_shared-poper
                                                                  ryear  = ms_shared-ryear
                                                                  rbukrs = ls_grp_art_ac-rbukrs
                                                                  werks  = ls_grp_art_ac-werks
                                                                  matnr  = ls_grp_art_ac-matnr.
        IF sy-subrc = 0.
          gs_acdoca_loc-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dltfrval.
        ENDIF.
        APPEND gs_acdoca_loc TO lt_acdoca.
        lv_hsl += gs_acdoca_loc-hsl.
        gs_acdoca_loc-zcount += 1.
        lv_tabix += 1.
        gs_acdoca_loc-racct = co_duty_hk.
        READ TABLE mt_matactval ASSIGNING <fs_matactval> WITH KEY poper  = ms_shared-poper
                                                                  ryear  = ms_shared-ryear
                                                                  rbukrs = ls_grp_art_ac-rbukrs
                                                                  werks  = ls_grp_art_ac-werks
                                                                  matnr  = ls_grp_art_ac-matnr.
        IF sy-subrc = 0.
          gs_acdoca_loc-hsl = ls_grp_art_ac-co_megbtr * <fs_matactval>-dltduval.
        ENDIF.
        APPEND gs_acdoca_loc TO lt_acdoca.
        lv_hsl += gs_acdoca_loc-hsl.
        CLEAR: gs_acdoca_loc-hsl, gs_acdoca_loc-racct, gs_acdoca_loc-zcount, gs_acdoca_loc-matnr.
        IF lines( lt_acdoca ) >= 996 OR lv_tabix = lv_count.
          gs_acdoca_loc-hsl = - lv_hsl.
          gs_acdoca_loc-racct    = co_acc_count.
          gs_acdoca_loc-zcount   = lv_tabix + 1.
          READ TABLE lt_prctr ASSIGNING FIELD-SYMBOL(<fs_prctr>) WITH KEY werks = ls_grp_art_ac-werks.
          IF sy-subrc = 0.
            gs_acdoca_loc-prctr = <fs_prctr>-prctr.
          ENDIF.
          APPEND gs_acdoca_loc TO lt_acdoca.
          CLEAR gs_acdoca_loc.
          call_bapi( it_matstock = lt_matstock_empty it_acdoca = lt_acdoca it_consumi = lt_consumi_empty iv_costante = co_cgs ).
          APPEND LINES OF lt_acdoca TO mt_acdoca.
          lt_acdoca_rev = VALUE #( FOR lac IN lt_acdoca
                                 ( rbukrs                    = lac-rbukrs
                                   werks                     = lac-werks
                                   ryear                     = ms_shared-date_next(4)
                                   poper                     = ms_shared-date_next+4(2)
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
                                   budat                     = ms_shared-date_next
                                   racct                     = lac-racct
                                   zcount                    = lac-zcount
                                   hsl                       = - lac-hsl
                                   co_megbtr                 = lac-co_megbtr ) ).
          call_bapi( it_matstock = lt_matstock_empty it_acdoca = lt_acdoca_rev it_consumi = lt_consumi_empty iv_costante = co_cgs ).
          CLEAR: lt_acdoca[], lv_hsl.
        ENDIF.
      ENDLOOP.
      IF lt_acdoca[] IS NOT INITIAL.
        CLEAR gs_acdoca_loc.
        gs_acdoca_loc-hsl      = - lv_hsl.
        gs_acdoca_loc-racct    = co_acc_count.
        gs_acdoca_loc-zcount   = lv_tabix + 1.
        gs_acdoca_loc-werks    = lv_werks.
        gs_acdoca_loc-budat    = ms_shared-date_end.
        READ TABLE lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_ac>) INDEX 1.
        IF sy-subrc = 0.
          gs_acdoca_loc-rhcur  = <fs_ac>-rhcur.
        ENDIF.
        READ TABLE lt_prctr ASSIGNING <fs_prctr> WITH KEY werks = lv_werks.
        IF sy-subrc = 0.
          gs_acdoca_loc-prctr  = <fs_prctr>-prctr.
        ENDIF.
        READ TABLE lt_rcntr ASSIGNING <fs_rcntr> WITH KEY werks = lv_werks.
        IF sy-subrc = 0.
          gs_acdoca_loc-rcntr  = <fs_rcntr>-rcntr.
        ENDIF.
        APPEND gs_acdoca_loc TO lt_acdoca.
        CLEAR gs_acdoca_loc.
        call_bapi( it_matstock = lt_matstock_empty it_acdoca = lt_acdoca it_consumi = lt_consumi_empty iv_costante = co_cgs ).
        APPEND LINES OF lt_acdoca TO mt_acdoca.
        lt_acdoca_rev = VALUE #( FOR lac IN lt_acdoca
                               ( rbukrs                    = lac-rbukrs
                                 werks                     = lac-werks
                                 ryear                     = ms_shared-date_next(4)
                                 poper                     = ms_shared-date_next+4(2)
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
                                 budat                     = ms_shared-date_next
                                 racct                     = lac-racct
                                 zcount                    = lac-zcount
                                 hsl                       = - lac-hsl
                                 co_megbtr                 = lac-co_megbtr ) ).
        call_bapi( it_matstock = lt_matstock_empty it_acdoca = lt_acdoca_rev it_consumi = lt_consumi_empty iv_costante = co_cgs ).
        CLEAR: lt_acdoca[], lv_hsl.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD process_cns.
    DATA: lt_consumi        TYPE TABLE OF zv_actfredut_con,
          lt_consumi_rev    TYPE TABLE OF zv_actfredut_con,
          lt_matstock_empty TYPE TABLE OF ty_matstockpost,
          lt_acdoca_empty   TYPE TABLE OF zv_actfredut_ac,
          lv_hsl            TYPE acdoca-hsl,
          lv_werks          TYPE werks_d,
          lv_tabix          TYPE sy-tabix,
          lv_iter           TYPE sy-tabix.

    DATA gs_consumi_loc TYPE zv_actfredut_con.

    SELECT DISTINCT werks, prctr
      FROM zco_mtrmst
      FOR ALL ENTRIES IN @mt_matactval
        WHERE werks = @mt_matactval-werks
          AND bklas = 'ZFNG'
            INTO TABLE @DATA(lt_prctr).

    SELECT DISTINCT werks, rcntr
      FROM ztco_rtlcogs
      FOR ALL ENTRIES IN @mt_matactval
        WHERE werks = @mt_matactval-werks
          INTO TABLE @DATA(lt_rcntr).

    SELECT DISTINCT *
      FROM zcds_actfredut_acdoca_cons( p_poper = @ms_shared-poper,
                                       p_ryear = @ms_shared-ryear )
        WHERE rbukrs IN @ms_shared-so_bukrs
          AND werks = @mv_werks
          AND bklas IN @ms_shared-gr_bklas
          INTO TABLE @DATA(lt_acdoca_cons_init).

    IF lt_acdoca_cons_init[] IS INITIAL.
      RETURN.
    ENDIF.

    SELECT DISTINCT werks, COUNT(*) AS count
      FROM zcds_actfredut_acdoca_cons( p_poper = @ms_shared-poper,
                                       p_ryear = @ms_shared-ryear )
        WHERE rbukrs IN @ms_shared-so_bukrs
          AND werks = @mv_werks
          AND bklas IN @ms_shared-gr_bklas
          GROUP BY werks
            INTO TABLE @DATA(lt_cns_count).

    DATA(lv_count) = 0.
    SORT lt_acdoca_cons_init BY werks.
    CLEAR: lv_iter, lv_tabix.
    LOOP AT lt_acdoca_cons_init INTO DATA(ls_rows_cons)
    GROUP BY ( werks = ls_rows_cons-werks ) INTO DATA(ls_group_cons).
      CLEAR: lv_tabix, lv_iter.
      LOOP AT GROUP ls_group_cons INTO DATA(ls_grp_art_cons).
        IF lv_tabix >= 998.
          lv_iter += lv_tabix.
          READ TABLE lt_cns_count ASSIGNING FIELD-SYMBOL(<fs_cns_count>) WITH KEY werks = ls_grp_art_cons-werks.
          IF sy-subrc = 0.
            lv_count = <fs_cns_count>-count - lv_iter.
          ENDIF.
          lv_tabix = 1.
        ELSE.
          lv_tabix += 1.
        ENDIF.
        IF lv_werks <> ls_grp_art_cons-werks.
          lv_werks = ls_grp_art_cons-werks.
          lv_tabix = 1.
          READ TABLE lt_cns_count ASSIGNING <fs_cns_count> WITH KEY werks = ls_grp_art_cons-werks.
          IF sy-subrc = 0.
            lv_count = <fs_cns_count>-count - lv_iter.
          ENDIF.
        ENDIF.
        CLEAR gs_consumi_loc.
        MOVE-CORRESPONDING ls_grp_art_cons TO gs_consumi_loc.
        gs_consumi_loc-zcount = lv_tabix.
        gs_consumi_loc-budat = ms_shared-date_end.
        READ TABLE lt_rcntr ASSIGNING FIELD-SYMBOL(<fs_rcntr>) WITH KEY werks = ls_grp_art_cons-werks.
        IF sy-subrc = 0.
          gs_consumi_loc-rcntr = <fs_rcntr>-rcntr.
        ENDIF.
        READ TABLE mt_matactval ASSIGNING FIELD-SYMBOL(<fs_matactval>) WITH KEY poper  = ms_shared-poper
                                                                                ryear  = ms_shared-ryear
                                                                                rbukrs = ls_grp_art_cons-rbukrs
                                                                                werks  = ls_grp_art_cons-werks
                                                                                matnr  = ls_grp_art_cons-matnr.
        IF sy-subrc = 0.
          gs_consumi_loc-hsl = ls_grp_art_cons-co_megbtr * <fs_matactval>-dluttval.
        ENDIF.

        CASE gs_consumi_loc-racct.
          WHEN 'Z7550801'. gs_consumi_loc-racct = 'Z7551801'.
          WHEN 'Z7600801'. gs_consumi_loc-racct = 'Z7601801'.
          WHEN 'Z7450801'. gs_consumi_loc-racct = 'Z7451801'.
          WHEN 'Z7400801'. gs_consumi_loc-racct = 'Z7401801'.
          WHEN 'Z7550702'. gs_consumi_loc-racct = 'Z7551702'.
          WHEN 'Z7600702'. gs_consumi_loc-racct = 'Z7601702'.
          WHEN 'Z7450702'. gs_consumi_loc-racct = 'Z7451702'.
          WHEN 'Z7400702'. gs_consumi_loc-racct = 'Z7401702'.
          WHEN 'Z7550701'. gs_consumi_loc-racct = 'Z7551701'.
          WHEN 'Z7600701'. gs_consumi_loc-racct = 'Z7601701'.
          WHEN 'Z7450701'. gs_consumi_loc-racct = 'Z7451701'.
          WHEN 'Z7400701'. gs_consumi_loc-racct = 'Z7401701'.
          WHEN OTHERS.
        ENDCASE.

        APPEND gs_consumi_loc TO lt_consumi.
        lv_hsl += gs_consumi_loc-hsl.
        CLEAR: gs_consumi_loc-hsl, gs_consumi_loc-racct, gs_consumi_loc-zcount, gs_consumi_loc-matnr.
        IF lines( lt_consumi ) >= 998 OR lv_tabix = lv_count.
          gs_consumi_loc-hsl   = - lv_hsl.
          gs_consumi_loc-racct = co_acc_bal.
          gs_consumi_loc-zcount = lv_tabix + 1.
          READ TABLE lt_prctr ASSIGNING FIELD-SYMBOL(<fs_prctr>) WITH KEY werks = ls_grp_art_cons-werks.
          IF sy-subrc = 0.
            gs_consumi_loc-prctr = <fs_prctr>-prctr.
          ENDIF.
          APPEND gs_consumi_loc TO lt_consumi.
          CLEAR gs_consumi_loc.
          call_bapi( it_matstock = lt_matstock_empty it_acdoca = lt_acdoca_empty it_consumi = lt_consumi iv_costante = co_cns ).
          APPEND LINES OF lt_consumi TO mt_consumi.
          lt_consumi_rev = VALUE #( FOR lcons IN lt_consumi
                                  ( rbukrs    = lcons-rbukrs
                                    werks     = lcons-werks
                                    ryear     = ms_shared-date_next(4)
                                    poper     = ms_shared-date_next+4(2)
                                    matnr     = lcons-matnr
                                    rcntr     = lcons-rcntr
                                    prctr     = lcons-prctr
                                    rhcur     = lcons-rhcur
                                    racct     = lcons-racct
                                    budat     = ms_shared-date_next
                                    hsl       = - lcons-hsl
                                    zcount    = lcons-zcount
                                    co_megbtr = lcons-co_megbtr ) ).
          call_bapi( it_matstock = lt_matstock_empty it_acdoca = lt_acdoca_empty it_consumi = lt_consumi_rev iv_costante = co_cns ).
          CLEAR: lt_consumi[], lv_hsl.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD process_rep.
    DATA: lt_matstock      TYPE TABLE OF ty_matstockpost,
          lt_matstock_rev  TYPE TABLE OF ty_matstockpost,
          lt_acdoca_empty  TYPE TABLE OF zv_actfredut_ac,
          lt_consumi_empty TYPE TABLE OF zv_actfredut_con,
          ls_matstock      TYPE ty_matstockpost,
          lv_tabix         TYPE sy-tabix.

    SELECT DISTINCT m~*,
                    c~racctmat,
                    c~racctfre,
                    c~racctdut,
                    c~racctmatr,
                    c~racctfrer,
                    c~racctdutr
      FROM zcds_actfredut_matactval( p_poper = @ms_shared-poper,
                                     p_ryear = @ms_shared-ryear ) AS m
      INNER JOIN zcds_actclosing AS c ON c~rbukrs = m~rbukrs
                                      AND c~werks = m~werks
        WHERE m~rbukrs = @mv_bukrs
          AND m~werks IN @ms_shared-so_werks
        INTO TABLE @DATA(lt_combined).

    IF lt_combined IS INITIAL.
      RETURN.
    ENDIF.

    lv_tabix = 1.
    LOOP AT lt_combined INTO DATA(ls_grp).
      IF ls_grp-m-totstkvalmp IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-m-poper.
        ls_matstock-ryear    = ls_grp-m-ryear.
        ls_matstock-werks    = ls_grp-m-werks.
        ls_matstock-rbukrs   = ls_grp-m-rbukrs.
        ls_matstock-bldat    = ms_shared-date_end.
        ls_matstock-budat    = ms_shared-date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur    = ls_grp-m-rhcur.
        ls_matstock-dltttval = ls_grp-m-totstkvalmp.
        ls_matstock-racct    = ls_grp-racctmat.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-m-totstkvalfr IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-m-poper.
        ls_matstock-ryear    = ls_grp-m-ryear.
        ls_matstock-werks    = ls_grp-m-werks.
        ls_matstock-rbukrs   = ls_grp-m-rbukrs.
        ls_matstock-bldat    = ms_shared-date_end.
        ls_matstock-budat    = ms_shared-date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur    = ls_grp-m-rhcur.
        ls_matstock-dltttval = ls_grp-m-totstkvalfr.
        ls_matstock-racct    = ls_grp-racctfre.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-m-totstkvaldu IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-m-poper.
        ls_matstock-ryear    = ls_grp-m-ryear.
        ls_matstock-werks    = ls_grp-m-werks.
        ls_matstock-rbukrs   = ls_grp-m-rbukrs.
        ls_matstock-bldat    = ms_shared-date_end.
        ls_matstock-budat    = ms_shared-date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur    = ls_grp-m-rhcur.
        ls_matstock-dltttval = ls_grp-m-totstkvaldu.
        ls_matstock-racct    = ls_grp-racctdut.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-m-totstkvalmp IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-m-poper.
        ls_matstock-ryear    = ls_grp-m-ryear.
        ls_matstock-werks    = ls_grp-m-werks.
        ls_matstock-rbukrs   = ls_grp-m-rbukrs.
        ls_matstock-bldat    = ms_shared-date_end.
        ls_matstock-budat    = ms_shared-date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur    = ls_grp-m-rhcur.
        ls_matstock-dltttval = - ls_grp-m-totstkvalmp.
        ls_matstock-racct    = ls_grp-racctmatr.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-m-totstkvalfr IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-m-poper.
        ls_matstock-ryear    = ls_grp-m-ryear.
        ls_matstock-werks    = ls_grp-m-werks.
        ls_matstock-rbukrs   = ls_grp-m-rbukrs.
        ls_matstock-bldat    = ms_shared-date_end.
        ls_matstock-budat    = ms_shared-date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur    = ls_grp-m-rhcur.
        ls_matstock-dltttval = - ls_grp-m-totstkvalfr.
        ls_matstock-racct    = ls_grp-racctfrer.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
      IF ls_grp-m-totstkvaldu IS NOT INITIAL.
        CLEAR ls_matstock.
        ls_matstock-poper    = ls_grp-m-poper.
        ls_matstock-ryear    = ls_grp-m-ryear.
        ls_matstock-werks    = ls_grp-m-werks.
        ls_matstock-rbukrs   = ls_grp-m-rbukrs.
        ls_matstock-bldat    = ms_shared-date_end.
        ls_matstock-budat    = ms_shared-date_end.
        ls_matstock-zcount   = lv_tabix.
        ls_matstock-rhcur    = ls_grp-m-rhcur.
        ls_matstock-dltttval = - ls_grp-m-totstkvaldu.
        ls_matstock-racct    = ls_grp-racctdutr.
        APPEND ls_matstock TO lt_matstock.
        lv_tabix += 1.
      ENDIF.
    ENDLOOP.

    IF lt_matstock IS INITIAL.
      RETURN.
    ENDIF.

    call_bapi( it_matstock = lt_matstock it_acdoca = lt_acdoca_empty it_consumi = lt_consumi_empty iv_costante = co_rep ).

    lt_matstock_rev = VALUE #( FOR lmat IN lt_matstock
                        ( rbukrs   = lmat-rbukrs
                          werks    = lmat-werks
                          ryear    = ms_shared-date_next(4)
                          poper    = ms_shared-date_next+4(2)
                          rhcur    = lmat-rhcur
                          racct    = lmat-racct
                          bldat    = ms_shared-date_next
                          budat    = ms_shared-date_next
                          dltttval = - lmat-dltttval
                          zcount   = lmat-zcount ) ).

    call_bapi( it_matstock = lt_matstock_rev it_acdoca = lt_acdoca_empty it_consumi = lt_consumi_empty iv_costante = co_rep ).
  ENDMETHOD.

  METHOD call_bapi.
    DATA: lt_accountgl      TYPE TABLE OF bapiacgl09,
          lt_currencyamount TYPE TABLE OF bapiaccr09,
          lt_extension2     TYPE TABLE OF bapiparex,
          lt_return         TYPE TABLE OF bapiret2,
          ls_documentheader TYPE bapiache09,
          ls_accountgl      TYPE bapiacgl09,
          ls_currencyamount TYPE bapiaccr09,
          ls_extension2     TYPE bapiparex,
          ls_return         TYPE bapiret2,
          lv_obj_type       TYPE bapiache09-obj_type,
          lv_obj_key        TYPE bapiache09-obj_key,
          lv_obj_sys        TYPE bapiache09-obj_sys,
          lv_tabix          TYPE sy-tabix,
          lv_count          TYPE sy-tabix,
          lv_reval(50)      TYPE c,
          lv_plant          TYPE werks_d.

    CLEAR: lv_tabix, lv_plant.

    CASE iv_costante.
      WHEN co_stk.
        lv_count = lines( it_matstock ).
        lv_reval = co_stk_d.
        DATA(lt_matstock_sorted) = it_matstock.
        SORT lt_matstock_sorted BY zcount ASCENDING.
        LOOP AT lt_matstock_sorted ASSIGNING FIELD-SYMBOL(<fs_matstock>).
          lv_tabix = sy-tabix.
          IF <fs_matstock>-zcount = 1.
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
          IF lv_tabix = lines( lt_matstock_sorted ).
            READ TABLE mt_matactval ASSIGNING FIELD-SYMBOL(<fs_mat>) WITH KEY poper  = <fs_matstock>-poper
                                                                              ryear  = <fs_matstock>-ryear
                                                                              rbukrs = <fs_matstock>-rbukrs
                                                                              werks  = <fs_matstock>-werks
                                                                              matnr  = <fs_matstock>-matnr.
            IF sy-subrc = 0.
              ls_accountgl-quantity = <fs_mat>-lbkum.
              ls_accountgl-base_uom = 'EA'.
            ENDIF.
          ENDIF.
          ls_currencyamount-itemno_acc = <fs_matstock>-zcount.
          ls_currencyamount-currency   = <fs_matstock>-rhcur.
          ls_currencyamount-amt_doccur = <fs_matstock>-dltttval.
          APPEND ls_accountgl TO lt_accountgl.
          APPEND ls_currencyamount TO lt_currencyamount.
          CLEAR: ls_accountgl, ls_currencyamount.
        ENDLOOP.

      WHEN co_cgs.
        lv_count = lines( it_acdoca ).
        lv_reval = co_cgs_d.
        DATA(lt_acdoca_sorted) = it_acdoca.
        SORT lt_acdoca_sorted BY zcount ASCENDING.
        LOOP AT lt_acdoca_sorted ASSIGNING FIELD-SYMBOL(<fs_acdoca>).
          lv_tabix = sy-tabix.
          IF <fs_acdoca>-zcount = 1.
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
          IF lv_tabix = lines( lt_acdoca_sorted ).
            READ TABLE mt_matactval ASSIGNING <fs_mat> WITH KEY poper  = <fs_acdoca>-poper
                                                                ryear  = <fs_acdoca>-ryear
                                                                rbukrs = <fs_acdoca>-rbukrs
                                                                werks  = <fs_acdoca>-werks
                                                                matnr  = <fs_acdoca>-matnr.
            IF sy-subrc = 0.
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
                      INTO ls_extension2-valuepart1 RESPECTING BLANKS.
          ls_extension2-structure = 'CI_COBL'.
          APPEND ls_extension2 TO lt_extension2.
          APPEND ls_accountgl TO lt_accountgl.
          APPEND ls_currencyamount TO lt_currencyamount.
          CLEAR: ls_accountgl, ls_currencyamount, ls_extension2.
        ENDLOOP.

      WHEN co_cns.
        lv_count = lines( it_consumi ).
        lv_reval = co_cns_d.
        DATA(lt_consumi_sorted) = it_consumi.
        SORT lt_consumi_sorted BY zcount ASCENDING.
        LOOP AT lt_consumi_sorted ASSIGNING FIELD-SYMBOL(<fs_consumi>).
          lv_tabix = sy-tabix.
          IF <fs_consumi>-zcount = 1.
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
          IF lv_tabix = lines( lt_consumi_sorted ).
            READ TABLE mt_matactval ASSIGNING <fs_mat> WITH KEY poper  = <fs_consumi>-poper
                                                                ryear  = <fs_consumi>-ryear
                                                                rbukrs = <fs_consumi>-rbukrs
                                                                werks  = <fs_consumi>-werks
                                                                matnr  = <fs_consumi>-matnr.
            IF sy-subrc = 0.
              ls_accountgl-quantity = <fs_mat>-lbkum.
              ls_accountgl-base_uom = 'EA'.
            ENDIF.
          ENDIF.
          ls_currencyamount-itemno_acc = <fs_consumi>-zcount.
          ls_currencyamount-currency   = <fs_consumi>-rhcur.
          ls_currencyamount-amt_doccur = <fs_consumi>-hsl.
          APPEND ls_accountgl TO lt_accountgl.
          APPEND ls_currencyamount TO lt_currencyamount.
          CLEAR: ls_accountgl, ls_currencyamount.
        ENDLOOP.

      WHEN co_rep.
        lv_count = lines( it_matstock ).
        lv_reval = co_clo_d.
        DATA(lt_matstock_rep) = it_matstock.
        SORT lt_matstock_rep BY zcount ASCENDING.
        LOOP AT lt_matstock_rep ASSIGNING FIELD-SYMBOL(<fs_rep>).
          lv_tabix = sy-tabix.
          IF <fs_rep>-zcount = 1.
            CLEAR ls_documentheader.
            ls_documentheader-bus_act    = 'RFBU'.
            ls_documentheader-username   = sy-uname.
            ls_documentheader-header_txt = 'HEADER_TEXT'.
            ls_documentheader-comp_code  = <fs_rep>-rbukrs.
            ls_documentheader-doc_date   = <fs_rep>-bldat.
            ls_documentheader-pstng_date = <fs_rep>-budat.
            ls_documentheader-fis_period = <fs_rep>-poper.
            ls_documentheader-fisc_year  = <fs_rep>-ryear.
            ls_documentheader-doc_type   = <fs_rep>-blart.
            lv_plant = <fs_rep>-werks.
          ENDIF.
          ls_accountgl-itemno_acc  = <fs_rep>-zcount.
          ls_accountgl-gl_account  = <fs_rep>-racct.
          ls_accountgl-item_text   = 'ITEM_TEXT'.
          ls_accountgl-fis_period  = <fs_rep>-poper.
          ls_accountgl-fisc_year   = <fs_rep>-ryear.
          ls_accountgl-comp_code   = <fs_rep>-rbukrs.
          ls_accountgl-plant       = <fs_rep>-werks.
          ls_accountgl-pstng_date  = <fs_rep>-budat.
          ls_accountgl-costcenter  = <fs_rep>-rcntr.
          ls_accountgl-profit_ctr  = <fs_rep>-prctr.
          ls_currencyamount-itemno_acc = <fs_rep>-zcount.
          ls_currencyamount-currency   = <fs_rep>-rhcur.
          ls_currencyamount-amt_doccur = <fs_rep>-dltttval.
          IF <fs_rep>-rhcur = 'TWD'.
            ls_currencyamount-amt_doccur = ls_currencyamount-amt_doccur * 100.
          ENDIF.
          APPEND ls_accountgl TO lt_accountgl.
          APPEND ls_currencyamount TO lt_currencyamount.
          CLEAR: ls_accountgl, ls_currencyamount.
        ENDLOOP.

      WHEN OTHERS.
        RETURN.
    ENDCASE.

    IF lt_accountgl IS INITIAL.
      RETURN.
    ENDIF.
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
    IF iv_costante = co_cgs OR iv_costante = co_rep.
      IF ms_shared-sim = abap_false.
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
      ELSE.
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
      IF ms_shared-sim = abap_false.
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
      ELSE.
        CALL FUNCTION 'BAPI_ACC_DOCUMENT_CHECK'
          EXPORTING
            documentheader = ls_documentheader
          TABLES
            accountgl      = lt_accountgl
            currencyamount = lt_currencyamount
            return         = lt_return.
      ENDIF.
    ENDIF.

    LOOP AT lt_return INTO ls_return FROM 2 WHERE type CA 'EAX'.
      IF ms_shared-sim = abap_false.
        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
      ENDIF.
      DATA: ls_output TYPE ty_output.
      CLEAR ls_output.
      MESSAGE ID ls_return-id TYPE ls_return-type NUMBER ls_return-number
           WITH ls_return-message_v1 ls_return-message_v2 ls_return-message_v3 ls_return-message_v4 INTO ls_output-message.
      ls_output-icon   = '@0A@'.
      ls_output-poper  = ls_documentheader-fis_period.
      ls_output-ryear  = ls_documentheader-fisc_year.
      ls_output-rbukrs = ls_documentheader-comp_code.
      ls_output-werks  = lv_plant.
      ls_output-posnr  = lv_count.
      ls_output-type   = lv_reval.
      mv_doc += 1.
      ls_output-belnr  = |Doc.test{ mv_doc }|.
      APPEND ls_output TO mt_output.
      RETURN.
    ENDLOOP.

    IF sy-subrc <> 0.
      IF ms_shared-sim = abap_false.
        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
          EXPORTING
            wait = 'X'.
      ENDIF.
      DATA ls_output_s TYPE ty_output.
      CLEAR ls_output_s.
      ls_output_s-icon    = '@08@'.
      ls_output_s-message = 'Accounting registration successfully completed'.
      ls_output_s-belnr   = lv_obj_key(10).
      ls_output_s-poper   = ls_documentheader-fis_period.
      ls_output_s-ryear   = ls_documentheader-fisc_year.
      ls_output_s-rbukrs  = ls_documentheader-comp_code.
      ls_output_s-werks   = lv_plant.
      ls_output_s-posnr   = lv_count.
      ls_output_s-type    = lv_reval.
      IF ls_output_s-belnr IS INITIAL.
        mv_doc += 1.
        ls_output_s-belnr = |Doc.test{ mv_doc }|.
      ENDIF.
      APPEND ls_output_s TO mt_output.
    ENDIF.

  ENDMETHOD.

ENDCLASS.

*======================================================================*
* ORCHESTRATORE: gestisce la parallelizzazione per p_s2
*======================================================================*
CLASS lcl_parallel_orchestrator DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS:
      run_parallel_post.

  PRIVATE SECTION.
    CLASS-METHODS:
      run_parallel_tasks.
ENDCLASS.

CLASS lcl_parallel_orchestrator IMPLEMENTATION.

  METHOD run_parallel_post.
    run_parallel_tasks( ).
  ENDMETHOD.

  METHOD run_parallel_tasks.
    DATA: lt_tasks_input       TYPE cl_abap_parallel=>t_in_tab,
          lv_task_input_single TYPE xstring,
          lv_tasks_shared      TYPE xstring,
          ls_shared            TYPE lcl_par_types=>ty_shared_data,
          ls_task_input        TYPE lcl_par_types=>ty_task_input.

    "--- A) PREPARAZIONE DATI CONDIVISI (p_in_all) ---
    ls_shared-poper     = pa_poper.
    ls_shared-ryear     = pa_ryear.
    ls_shared-date_end  = gv_date_end.
    ls_shared-date_next = gv_date_next.
    ls_shared-sim       = p_sim.
    ls_shared-matactval = gt_matactval.

    ls_shared-so_bukrs = VALUE #( FOR ls IN so_bukrs[]
                                  ( sign   = ls-sign
                                    option = ls-option
                                    low    = ls-low
                                    high   = ls-high ) ).
    ls_shared-so_werks = VALUE #( FOR lw IN so_werks[]
                                  ( sign   = lw-sign
                                    option = lw-option
                                    low    = lw-low
                                    high   = lw-high ) ).
    ls_shared-gr_bklas = VALUE #( FOR lb IN gr_bklas[]
                                  ( sign   = lb-sign
                                    option = lb-option
                                    low    = lb-low
                                    high   = lb-high ) ).

    EXPORT shared = ls_shared TO DATA BUFFER lv_tasks_shared.

    "--- B) FASE 1: task per PLANT (STK, CGS, CNS) ---
    " Per ogni plant si creano 3 task. Totale = N_plants × 3.
    " Tutti devono completare PRIMA di lanciare REP.
    LOOP AT gt_matactval ASSIGNING FIELD-SYMBOL(<fs_plant>)
         GROUP BY <fs_plant>-werks INTO DATA(lv_plant).
      CLEAR ls_task_input.
      ls_task_input-werks = lv_plant.

      ls_task_input-task_type = 'STK'.
      CLEAR lv_task_input_single.
      EXPORT task_input = ls_task_input TO DATA BUFFER lv_task_input_single.
      INSERT lv_task_input_single INTO TABLE lt_tasks_input.

      ls_task_input-task_type = 'CGS'.
      CLEAR lv_task_input_single.
      EXPORT task_input = ls_task_input TO DATA BUFFER lv_task_input_single.
      INSERT lv_task_input_single INTO TABLE lt_tasks_input.

      ls_task_input-task_type = 'CNS'.
      CLEAR lv_task_input_single.
      EXPORT task_input = ls_task_input TO DATA BUFFER lv_task_input_single.
      INSERT lv_task_input_single INTO TABLE lt_tasks_input.
    ENDLOOP.

    IF lt_tasks_input IS INITIAL.
      RETURN.
    ENDIF.

    "--- C) LANCIO PARALLELO FASE 1 (STK/CGS/CNS per plant) ---
    " pa_ntask: max DIA WP contemporanei
    " run() è SINCRONA: ritorna solo quando TUTTI i task plant sono completati.
    DATA(lo_parallel) = NEW lcl_par_subtask(
      p_num_tasks  = pa_ntask
      p_timeout    = pa_timeo
      p_percentage = pa_perce
    ).

    lo_parallel->run(
      EXPORTING
        p_in_tab  = lt_tasks_input
        p_in_all  = lv_tasks_shared
      IMPORTING
        p_out_tab = DATA(lt_tasks_output)
    ).
    " ← TUTTI i task STK/CGS/CNS completati

    "--- D) RACCOLTA RISULTATI FASE 1 ---
    DATA: ls_err_output TYPE ty_output,
          ls_err_out2   TYPE ty_output.
    LOOP AT lt_tasks_output ASSIGNING FIELD-SYMBOL(<fs_out>).
      IF <fs_out>-message IS NOT INITIAL.
        CLEAR ls_err_output.
        ls_err_output-icon    = '@0A@'.
        ls_err_output-message = <fs_out>-message.
        ls_err_output-poper   = pa_poper.
        ls_err_output-ryear   = pa_ryear.
        ls_err_output-type    = 'Task Error'.
        APPEND ls_err_output TO gt_output.
        CONTINUE.
      ENDIF.
      IF <fs_out>-result IS NOT INITIAL.
        DATA(ls_result) = VALUE lcl_par_types=>ty_task_result( ).
        IMPORT result = ls_result FROM DATA BUFFER <fs_out>-result.
        APPEND LINES OF ls_result-output       TO gt_output.
        APPEND LINES OF ls_result-matstockpost TO gt_matstockpost.
        APPEND LINES OF ls_result-acdoca       TO gt_acdoca.
        APPEND LINES OF ls_result-consumi      TO gt_consumi.
        APPEND LINES OF ls_result-actclosing   TO gt_actclosing.
        LOOP AT ls_result-errors INTO DATA(lv_err).
          CLEAR ls_err_out2.
          ls_err_out2-icon    = '@0A@'.
          ls_err_out2-message = lv_err.
          ls_err_out2-werks   = ls_result-werks.
          ls_err_out2-poper   = pa_poper.
          ls_err_out2-ryear   = pa_ryear.
          ls_err_out2-type    = 'Worker Error'.
          APPEND ls_err_out2 TO gt_output.
        ENDLOOP.
      ENDIF.
    ENDLOOP.

    "--- E) FASE 2: task REP per BUKRS ---
    " Eseguiti DOPO che tutti i plant hanno completato.
    " Un task per ogni company code distinta.
    CLEAR: lt_tasks_input, lt_tasks_output.
    LOOP AT gt_matactval ASSIGNING FIELD-SYMBOL(<fs_bukrs>)
         GROUP BY <fs_bukrs>-rbukrs INTO DATA(lv_bukrs).
      CLEAR ls_task_input.
      ls_task_input-rbukrs    = lv_bukrs.
      ls_task_input-task_type = 'REP'.
      CLEAR lv_task_input_single.
      EXPORT task_input = ls_task_input TO DATA BUFFER lv_task_input_single.
      INSERT lv_task_input_single INTO TABLE lt_tasks_input.
    ENDLOOP.

    IF lt_tasks_input IS INITIAL.
      RETURN.
    ENDIF.

    "--- F) LANCIO PARALLELO FASE 2 (REP per bukrs) ---
    " Stessi parametri pa_ntask/pa_timeo/pa_perce.
    " Riusa la stessa istanza lo_parallel.
    lo_parallel->run(
      EXPORTING
        p_in_tab  = lt_tasks_input
        p_in_all  = lv_tasks_shared
      IMPORTING
        p_out_tab = lt_tasks_output
    ).
    " ← TUTTI i task REP completati

    "--- G) RACCOLTA RISULTATI FASE 2 ---
    LOOP AT lt_tasks_output ASSIGNING <fs_out>.
      IF <fs_out>-message IS NOT INITIAL.
        CLEAR ls_err_output.
        ls_err_output-icon    = '@0A@'.
        ls_err_output-message = <fs_out>-message.
        ls_err_output-poper   = pa_poper.
        ls_err_output-ryear   = pa_ryear.
        ls_err_output-type    = 'Task Error'.
        APPEND ls_err_output TO gt_output.
        CONTINUE.
      ENDIF.
      IF <fs_out>-result IS NOT INITIAL.
        CLEAR ls_result.
        IMPORT result = ls_result FROM DATA BUFFER <fs_out>-result.
        APPEND LINES OF ls_result-output       TO gt_output.
        APPEND LINES OF ls_result-matstockpost TO gt_matstockpost.
        APPEND LINES OF ls_result-actclosing   TO gt_actclosing.
        LOOP AT ls_result-errors INTO lv_err.
          CLEAR ls_err_out2.
          ls_err_out2-icon    = '@0A@'.
          ls_err_out2-message = lv_err.
          ls_err_out2-poper   = pa_poper.
          ls_err_out2-ryear   = pa_ryear.
          ls_err_out2-type    = 'Worker Error'.
          APPEND ls_err_out2 TO gt_output.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

*======================================================================*
* EVENTS
*======================================================================*
INITIALIZATION.
  PERFORM set_init_data.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    IF screen-group1 = 'SIM'.
      IF p_s2 = 'X'.
        screen-active = 1.
      ELSE.
        screen-active = 0.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_layo.
  PERFORM salv_layout.

START-OF-SELECTION.
  PERFORM auth_check.

  CASE 'X'.
    WHEN p_s1.
      PERFORM get_data.
      PERFORM print_data.

    WHEN p_s2.
      PERFORM get_data.
      lcl_parallel_orchestrator=>run_parallel_post( ).
      PERFORM save_db.

      SORT gt_output BY poper werks ASCENDING.
      PERFORM print_table USING gt_output
                                'X'
                                TEXT-c99.

    WHEN p_s3.
      PERFORM retrieve_data.

    WHEN p_s4.
      PERFORM get_data_matactval.
      IF gt_matactval_cds[] IS NOT INITIAL.
        PERFORM print_table USING gt_matactval_cds
                                  'X'
                                  TEXT-c08.
      ENDIF.

    WHEN OTHERS.
  ENDCASE.
