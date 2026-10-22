*&---------------------------------------------------------------------*
*& Include Z_ACTFREDUT_PARALLEL_TOP -- 07.10.2026 A.Scotti
*&---------------------------------------------------------------------*

TABLES: acdoca, mbew, bseg, ztco_act_perc, sscrfields.

TYPES: BEGIN OF ty_actfredut,
         poper         TYPE acdoca-poper,  "PERIODO
         ryear         TYPE acdoca-ryear,  "ANNO
         rbukrs        TYPE acdoca-rbukrs, "SOCIETA
         typeexp       TYPE char2,         "TIPO COSTO  (PM=Purchase Materials; FE=Freight; DU=Duties)
         typeexp_d(20) TYPE c,             "DESCRIZIONE TIPO COSTO  (PM=Purchase Materials; FE=Freight; DU=Duties)
         typeval       TYPE char2,         "TIPO VALORE (CM=Current Month; PM=Previous Month; CU=Cumulative)
         typeval_d(20) TYPE c,             "DESCRIZIONE TIPO VALORE  (CM=Current Month; PM=Previous Month; CU=Cumulative)
         racct         TYPE saknr,
         hsl           TYPE acdoca-hsl,    "IMPORTO
         rhcur         TYPE fins_currh,    "VALUTA
       END OF ty_actfredut,

       BEGIN OF ty_actfredut_collect,
         poper         TYPE acdoca-poper,  "PERIODO
         ryear         TYPE acdoca-ryear,  "ANNO
         rbukrs        TYPE acdoca-rbukrs, "SOCIETA
         typeexp       TYPE char2,         "TIPO COSTO  (PM=Purchase Materials; FE=Freight; DU=Duties)
         typeexp_d(20) TYPE c,             "DESCRIZIONE TIPO COSTO  (PM=Purchase Materials; FE=Freight; DU=Duties)
         hsl           TYPE acdoca-hsl,    "IMPORTO
       END OF ty_actfredut_collect,

       BEGIN OF ty_actcost_prc,
         poper         TYPE acdoca-poper,  "PERIODO
         ryear         TYPE acdoca-ryear,  "ANNO
         rbukrs        TYPE acdoca-rbukrs, "SOCIETA
         rhcur         TYPE fins_currh,    "VALUTA
         valtype       TYPE char1,         "TIPO VALUTAZIONE (S=Standard; M=Mensile; C=Cumulativa; D=Delta)
         valtype_d(10) TYPE c,             "DESCRIZIONE TIPO VALUTAZIONE (S=Standard; M=Mensile; C=Cumulativa; D=Delta)
         pmprc         TYPE acdoca-hsl,    "PERCENTUALE MATERIALE (sempre 100%)
         frprc         TYPE acdoca-hsl,    "PERCENTUALE FREIGHT
         duprc         TYPE acdoca-hsl,    "PERCENTUALE DUTIES
       END OF ty_actcost_prc,

       BEGIN OF ty_plnactval,
         poper  TYPE acdoca-poper,  "PERIODO
         ryear  TYPE acdoca-ryear,  "ANNO
         rbukrs TYPE acdoca-rbukrs, "SOCIETA
         werks  TYPE werks_d,       "DIVISIONE
         matnr  TYPE matnr,         "MATERIALE
         bklas  TYPE bklas,         "LASSE DI VALORIZZAZIONE
         kalnr  TYPE ck_kalnr,      "NUMERO CCST
         lbkum  TYPE lbkum,         "STOCK TOT. VALORIZZATO
       END OF ty_plnactval,

       BEGIN OF ty_matactval,
         mandt    TYPE mandt,
         poper    TYPE acdoca-poper,     "PERIODO
         ryear    TYPE acdoca-ryear,     "ANNO
         rbukrs   TYPE acdoca-rbukrs,    "SOCIETA
         butxt    TYPE butxt,
         rhcur    TYPE fins_currh,       "VALUTA
         werks    TYPE werks_d,          "DIVISIONE
         name1    TYPE name1,
         matnr    TYPE matnr,            "MATERIALE
         bklas    TYPE bklas,            "CLASSE DI VALORIZZAZIONE
         bkbez    TYPE bkbez,
         kalnr    TYPE ck_kalnr1,        "NUMERO CALCOLO COSTI
         lbkum    TYPE lbkum,            "STOCK TOT. VALORIZZATO
         stdfrprc TYPE acdoca-hsl,       "PERCENTUALE FREIGHT STANDARD
         cmlfrprc TYPE acdoca-hsl,       "PERCENTUALE FREIGHT CUMULATA
         dltfrprc TYPE acdoca-hsl,       "PERCENTUALE FREIGHT DELTA
         stdduprc TYPE acdoca-hsl,       "PERCENTUALE DUTIES STANDARD
         cmlduprc TYPE acdoca-hsl,       "PERCENTUALE DUTIES CUMULATA
         dltduprc TYPE acdoca-hsl,       "PERCENTUALE DUTIES DELTA
         kst001   TYPE kstel,            "CAMPO COSTI1
         kst004   TYPE kstel,            "CAMPO COSTI4
         kst006   TYPE kstel,            "CAMPO COSTI6
         cmlfrval TYPE acdoca-hsl,       "VALORE UNITARIO FREIGHT CUMULATO
         dltfrval TYPE acdoca-hsl,       "DELTA FREIGHT UNITARIO
         cmlduval TYPE acdoca-hsl,       "VALORE UNITARIO DUTIES CUMULATO
         dltduval TYPE acdoca-hsl,       "DELTA DUTIES UNITARIO
         cmlmpval TYPE acdoca-hsl,       "VALORE UNITARIO MATERIALE CUMULATO
         cmuttval TYPE acdoca-hsl,       "VALORE UNITARIO TOTALE CUMULATO
         cmtttval TYPE acdoca-hsl,       "VALORE TOTALE CUMULATO
         dlmpval  TYPE acdoca-hsl,       "DELTA PREZZO MATERIALE UNITARIO
         totmpval TYPE acdoca-hsl,       "VALORE TOTALE MATERIALE
         dluttval TYPE acdoca-hsl,       "DELTA UNITARIO TOTALE
         dlfrtot  TYPE acdoca-hsl,       "DELTA TOTALE FREIGHT
         dldutot  TYPE acdoca-hsl,       "DELTA TOTALE DUTIES
         dltttval TYPE acdoca-hsl,       "DELTA TOTALE
         docref   TYPE ml4h_docref,      "RIFERIMENTO DOCUMENTO
         curtp    TYPE fins_ext_curtype, "TIPO DIVISA ESTERNA E VIEW VALUTAZIONE
         posart   TYPE ml4h_posart,      "TIPO DI POSIZIONE NEL DOCUMENTO DEL LEDGER MATERIALE (ST=Priorità; RO=Fallback;
         jahrper  TYPE ml4h_jahrper,     "ANNO/PERIODO AAAAPPP DELLA REGISTRAZIONE
*         process  TYPE ckml_f_procnr,    "PROCESSO DI PRODUZIONE
         stkvalmp TYPE acdoca-hsl,
         stkvalfr TYPE acdoca-hsl,
         stkvaldu TYPE acdoca-hsl,
       END OF ty_matactval,

*Inizio modifiche Gabriele Giovannangeli 19/05/2026
       BEGIN OF ty_matactval_cds,
         poper      TYPE acdoca-poper,     "PERIODO
         ryear      TYPE acdoca-ryear,     "ANNO
         rbukrs     TYPE acdoca-rbukrs,    "SOCIETA
         butxt      TYPE butxt,
         rhcur      TYPE fins_currh,       "VALUTA
         werks      TYPE werks_d,          "DIVISIONE
         name1      TYPE name1,
         matnr      TYPE matnr,            "MATERIALE
         bklas      TYPE bklas,            "CLASSE DI VALORIZZAZIONE
         bkbez      TYPE bkbez,
         kalnr      TYPE ck_kalnr1,        "NUMERO CALCOLO COSTI
         lbkum      TYPE lbkum,            "STOCK TOT. VALORIZZATO
         stdfrprc   TYPE acdoca-hsl,       "PERCENTUALE FREIGHT STANDARD
         cmlfrprc   TYPE acdoca-hsl,       "PERCENTUALE FREIGHT CUMULATA
         dltfrprc   TYPE acdoca-hsl,       "PERCENTUALE FREIGHT DELTA
         stdduprc   TYPE acdoca-hsl,       "PERCENTUALE DUTIES STANDARD
         cmlduprc   TYPE acdoca-hsl,       "PERCENTUALE DUTIES CUMULATA
         dltduprc   TYPE acdoca-hsl,       "PERCENTUALE DUTIES DELTA
         kst001     TYPE kstel,            "CAMPO COSTI1
         kst004     TYPE kstel,            "CAMPO COSTI4
         kst006     TYPE kstel,            "CAMPO COSTI6
         cmlfrval   TYPE acdoca-hsl,       "VALORE UNITARIO FREIGHT CUMULATO
         dltfrval   TYPE acdoca-hsl,       "DELTA FREIGHT UNITARIO
         cmlduval   TYPE acdoca-hsl,       "VALORE UNITARIO DUTIES CUMULATO
         dltduval   TYPE acdoca-hsl,       "DELTA DUTIES UNITARIO
         cmlmpval   TYPE acdoca-hsl,       "VALORE UNITARIO MATERIALE CUMULATO
         cmuttval   TYPE acdoca-hsl,       "VALORE UNITARIO TOTALE CUMULATO
         cmtttval   TYPE acdoca-hsl,       "VALORE TOTALE CUMULATO
         dlmpval    TYPE acdoca-hsl,       "DELTA PREZZO MATERIALE UNITARIO
         totmpval   TYPE acdoca-hsl,       "VALORE TOTALE MATERIALE
         dluttval   TYPE acdoca-hsl,       "DELTA UNITARIO TOTALE
         dlfrtot    TYPE acdoca-hsl,       "DELTA TOTALE FREIGHT
         dldutot    TYPE acdoca-hsl,       "DELTA TOTALE DUTIES
         dltttval   TYPE acdoca-hsl,       "DELTA TOTALE
         docref     TYPE ml4h_docref,      "RIFERIMENTO DOCUMENTO
         curtp      TYPE fins_ext_curtype, "TIPO DIVISA ESTERNA E VIEW VALUTAZIONE
         posart     TYPE ml4h_posart,      "TIPO DI POSIZIONE NEL DOCUMENTO DEL LEDGER MATERIALE (ST=Priorità; RO=Fallback;
         jahrper    TYPE ml4h_jahrper,     "ANNO/PERIODO AAAAPPP DELLA REGISTRAZIONE
*         process  TYPE ckml_f_procnr,    "PROCESSO DI PRODUZIONE
         stkvalmp   TYPE acdoca-hsl,
         stkvalfr   TYPE acdoca-hsl,
         stkvaldu   TYPE acdoca-hsl,
         totstmat   TYPE acdoca-hsl,        "Total standard material (lbkum * kst001)
         totstfre   TYPE acdoca-hsl,        "Total standard fre (lbkum * kst004)
         totstdut   TYPE acdoca-hsl,        "Total standard dut (lbkum * kst006)
         totst      TYPE acdoca-hsl,        "Total standard (totstmat + totstfre + totstdut)
         totact     TYPE acdoca-hsl,        "Total actual (stkvalmp + stkvalfr + stkvaldu)
         matvarperc TYPE acdoca-hsl,        "Variance material
         frevarperc TYPE acdoca-hsl,        "Variance freight
         dutvarperc TYPE acdoca-hsl,        "Variance duties
         totvarperc TYPE acdoca-hsl,        "Total Actual Variance ( (totact-totst)/toact )
       END OF ty_matactval_cds,

       BEGIN OF ty_combined,
*        INCLUDE    TYPE zv_act_mat,
         poper       TYPE zv_act_mat-poper,
         ryear       TYPE zv_act_mat-ryear,
         rbukrs      TYPE zv_act_mat-rbukrs,
         werks       TYPE zv_act_mat-werks,
         rhcur       TYPE zv_act_mat-rhcur,
         totstkvalmp TYPE zv_act_mat-totstkvalmp,
         totstkvalfr TYPE zv_act_mat-totstkvalfr,
         totstkvaldu TYPE zv_act_mat-totstkvaldu,
         racctmat    TYPE zv_actclosing-racctmat,
         racctfre    TYPE zv_actclosing-racctfre,
         racctdut    TYPE zv_actclosing-racctdut,
         racctmatr   TYPE zv_actclosing-racctmatr,
         racctfrer   TYPE zv_actclosing-racctfrer,
         racctdutr   TYPE zv_actclosing-racctdutr,
       END OF ty_combined,
*Fine modifiche Gabriele Giovannangeli 19/05/2026

       BEGIN OF ty_matstockpost,
         poper    TYPE acdoca-poper,     "PERIODO
         ryear    TYPE acdoca-ryear,     "ANNO
         rbukrs   TYPE acdoca-rbukrs,    "SOCIETA
         rhcur    TYPE fins_currh,       "VALUTA
         werks    TYPE werks_d,          "DIVISIONE
         matnr    TYPE matnr,            "MATERIALE
         bklas    TYPE bklas,            "CLASSE DI VALORIZZAZIONE
         racct    TYPE saknr,            "NUMERO CONTO
         dluttval TYPE acdoca-hsl,       "DELTA UNITARIO TOTALE
         dltttval TYPE acdoca-hsl,       "DELTA TOTALE
         bldat    TYPE bldat,            "DATA DOCUMENTO NEL DOCUMENTO
         budat    TYPE budat,            "DATA DI REGISTRAZIONE NEL DOCUMENTO
         zcount   TYPE numc3,            "CONTATORE RIGHE ( <= 999 )
         prctr    TYPE prctr,            "PROFIT CENTER
         rcntr    TYPE kostl,            "COST CENTER
         blart    TYPE blart,            "TIPO DOCUMENTO
       END OF ty_matstockpost,

       BEGIN OF ty_actclosing,
         poper    TYPE acdoca-poper,     "PERIODO
         ryear    TYPE acdoca-ryear,     "ANNO
         rbukrs   TYPE acdoca-rbukrs,    "SOCIETA
         rhcur    TYPE fins_currh,       "VALUTA
         werks    TYPE werks_d,          "DIVISIONE
         racct    TYPE saknr,            "NUMERO CONTO
         dltttval TYPE acdoca-hsl,       "DELTA TOTALE
         bldat    TYPE bldat,            "DATA DOCUMENTO NEL DOCUMENTO
         budat    TYPE budat,            "DATA DI REGISTRAZIONE NEL DOCUMENTO
         zcount   TYPE numc3,            "CONTATORE RIGHE ( <= 999 )
         prctr    TYPE prctr,            "PROFIT CENTER
         rcntr    TYPE kostl,            "COST CENTER
         blart    TYPE blart,            "TIPO DOCUMENTO
       END OF ty_actclosing,

       BEGIN OF ty_output,
         icon     TYPE icon-id,
         poper    TYPE acdoca-poper,
         ryear    TYPE acdoca-ryear,
         rbukrs   TYPE acdoca-rbukrs,
         werks    TYPE werks_d,
         type(50) TYPE c,
         posnr    TYPE sy-tabix,
         belnr    TYPE belnr_d,
         message  TYPE text200,
       END OF ty_output.

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
TYPES: BEGIN OF ty_act_recap,
         poper      TYPE acdoca-poper,
         ryear      TYPE acdoca-ryear,
         rbukrs     TYPE acdoca-rbukrs,
         typeexp    TYPE char2,
         typeexp_d  TYPE char20,
         purch_perc TYPE acdoca-hsl,
         prev_value TYPE acdoca-hsl,
         curr_value TYPE acdoca-hsl,
         curr_perc  TYPE acdoca-hsl,
         cum_value  TYPE acdoca-hsl,
         cum_perc   TYPE acdoca-hsl,
         prev_perc  TYPE acdoca-hsl,
         rhcur      TYPE fins_currh,
       END OF ty_act_recap.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results

TYPES: tty_matstockpost  TYPE TABLE OF ty_matstockpost,
       tty_actfredut_ac  TYPE TABLE OF zv_actfredut_ac,
       tty_actfredut_con TYPE TABLE OF zv_actfredut_con.

DATA: gt_actfredut         TYPE TABLE OF ty_actfredut,
      gt_actfredut_collect TYPE TABLE OF ty_actfredut_collect,
      gt_actcost_prc       TYPE TABLE OF ty_actcost_prc,
      gt_plnactval         TYPE TABLE OF ty_plnactval,
      gt_matactval         TYPE TABLE OF ty_matactval,
      gt_matactval_cds     TYPE TABLE OF ty_matactval_cds,      "Modifica Gabriele Giovannangeli 19/05/2026
      gt_matactval_cdstot  TYPE TABLE OF zv_act_mat,            "Modifica Gabriele Giovannangeli 21/05/2026
      gt_combined          TYPE TABLE OF ty_combined,           "Modifica Gabriele Giovannangeli 26/05/2026
      gt_actclosing        TYPE TABLE OF ty_actclosing,       "Modifica Gabriele Giovannangeli 27/05/2026
      gt_matstockpost      TYPE TABLE OF ty_matstockpost,
      gt_acdoca            TYPE TABLE OF zv_actfredut_ac,
      gt_consumi           TYPE TABLE OF zv_actfredut_con,
      gt_output            TYPE TABLE OF ty_output,

      gs_actfredut         TYPE ty_actfredut,
      gs_actfredut_collect TYPE ty_actfredut_collect,
      gs_actcost_prc       TYPE ty_actcost_prc,
      gs_plnactval         TYPE ty_plnactval,
      gs_matactval         TYPE ty_matactval,
      gs_matactval_cdstot  TYPE zv_act_mat,                    "Modifica Gabriele Giovannangeli 21/05/2026
      gs_combined          TYPE ty_combined,                   "Modifica Gabriele Giovannangeli 26/05/2026
      gs_actclosing        TYPE ty_actclosing,               "Modifica Gabriele Giovannangeli 27/05/2026
      gs_matstockpost      TYPE ty_matstockpost,
      gs_consumi           TYPE zv_actfredut_con,
      gs_acdoca            TYPE zv_actfredut_ac,

      gv_poper_pm          TYPE poper,
      gv_ryear_pm          TYPE ryear,
      gv_date_end          TYPE sy-datum,
      gv_date_next         TYPE sy-datum,
      gv_doc               TYPE i.  " Diagnostic counter: avoid INT2 overflow


DATA: gt_act_recap TYPE TABLE OF ty_act_recap,
      gs_act_recap TYPE ty_act_recap.


RANGES: gr_hkont_fre FOR bseg-hkont,
        gr_hkont_dut FOR bseg-hkont,
        gr_hkont_pur FOR bseg-hkont,
        gr_hkont_inv FOR bseg-hkont, "mod. A.Scotti 30.09.2026
        gr_hkont_inv_ovh FOR bseg-hkont, "mod. A.Scotti 05.10.2026
        gr_bklas     FOR mbew-bklas.

CONSTANTS: co_pm                  TYPE char2 VALUE 'PM',
           co_pm_long(18)         TYPE c     VALUE 'INVENT.PURCHASE',
           co_du                  TYPE char2 VALUE 'DU',
           co_du_long(6)          TYPE c     VALUE 'DUTIES',
           co_fe                  TYPE char2 VALUE 'FE',
           co_fe_long(7)          TYPE c     VALUE 'FREIGHT',
           co_currmonth           TYPE char2 VALUE 'CR',
           co_currmonth_long(13)  TYPE c     VALUE 'YTD PURCHASE',
           co_prevmonth           TYPE char2 VALUE 'PM',
           co_prevmonth_long(14)  TYPE c     VALUE 'PREVIOUS FY',
           co_cumulative          TYPE char2 VALUE 'CM',
           co_cumulative_long(10) TYPE c     VALUE 'CUMULATIVE',
           co_s                   TYPE c     VALUE 'S',
           co_s_long(8)           TYPE c     VALUE 'STANDARD',
           co_m                   TYPE c     VALUE 'M',
           co_m_long(7)           TYPE c     VALUE 'YTD',
           co_c                   TYPE c     VALUE 'C',
           co_c_long(10)          TYPE c     VALUE 'CUMULATIVE',
           co_d                   TYPE c     VALUE 'D',
           co_d_long(5)           TYPE c     VALUE 'DELTA',
           co_fre(9)              TYPE c     VALUE 'Z_FREIGHT',
           co_dut(8)              TYPE c     VALUE 'Z_DUTIES',
           co_pur(10)             TYPE c     VALUE 'Z_PURCHASE',
           co_inv(13)             TYPE c     VALUE 'Z_INVENTORIES',  "mod. A.Scotti 30.09.2026
           co_inv_ovh(17)         TYPE c     VALUE 'Z_INVENTORIES_OVH',  "mod. A.Scotti 30.09.2026
           co_account_zfng(8)     TYPE c     VALUE 'Z1319701',
           co_account_zunf(8)     TYPE c     VALUE 'Z1319702',
           co_account_zns1(8)     TYPE c     VALUE 'Z1319801',
           co_account_counter(8)  TYPE c     VALUE 'Z1319999',
           co_duty_hk(8)          TYPE c     VALUE 'Z7659714',
           co_freight_hk(8)       TYPE c     VALUE 'Z7659713',
           co_mp_hk(8)            TYPE c     VALUE 'Z7659711',
           co_acc_count(8)        TYPE c     VALUE 'Z7659701',
           co_acc_bal(8)          TYPE c     VALUE 'Z7999701',
           co_acc_cons_zfng(8)    TYPE c     VALUE 'Z7651701',
           co_acc_cons_zunf(8)    TYPE c     VALUE 'Z7651702',
           co_acc_cons_zns1(8)    TYPE c     VALUE 'Z7651801',
           co_blart(4)            TYPE c     VALUE 'ZAST',
           co_stk(3)              TYPE c     VALUE 'STK',
           co_cgs(3)              TYPE c     VALUE 'CGS',
           co_cns(3)              TYPE c     VALUE 'CNS',
           co_rep(3)              TYPE c     VALUE 'REP',                 "Modifica Gabriele Giovannangeli 22/05/2026
           co_stk_d(50)           TYPE c     VALUE 'Stock Revaluation',
           co_cgs_d(50)           TYPE c     VALUE 'COGS Revaluation',
           co_cns_d(50)           TYPE c     VALUE 'Consumption Revaluation',
           co_clo_d(50)           TYPE c     VALUE 'FP Closing Inventory',
           co_rev_d(50)           TYPE c     VALUE 'FP Closing Inventory'.


SELECTION-SCREEN BEGIN OF BLOCK bl1 WITH FRAME TITLE TEXT-s01.

  PARAMETERS: pa_poper TYPE acdoca-poper OBLIGATORY, "DEFAULT sy-datum+4(2),
              pa_ryear TYPE acdoca-ryear OBLIGATORY. "DEFAULT sy-datum(4).


  SELECT-OPTIONS: so_bukrs FOR acdoca-rbukrs,
                  so_werks FOR mbew-bwkey.
SELECTION-SCREEN END OF BLOCK bl1.



SELECTION-SCREEN BEGIN OF BLOCK bl2 WITH FRAME TITLE TEXT-s02.

  PARAMETERS p_s1 RADIOBUTTON GROUP rb1 DEFAULT 'X'
                            MODIF ID mod
                            USER-COMMAND uc.
  "  PARAMETERS p_s4 RADIOBUTTON GROUP rb1 MODIF ID mod.
  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS p_s4 RADIOBUTTON GROUP rb1 MODIF ID mod.
    SELECTION-SCREEN COMMENT 10(70) TEXT-r03 FOR FIELD p_s4.
  SELECTION-SCREEN END OF LINE.
  SELECTION-SCREEN SKIP 1.
  PARAMETERS p_layo TYPE disvariant-variant. "MODIF ID lay.

  SELECTION-SCREEN SKIP 1.

  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS p_s2 RADIOBUTTON GROUP rb1 MODIF ID mod.
    SELECTION-SCREEN COMMENT 10(70) TEXT-r02 FOR FIELD p_s2.
  SELECTION-SCREEN END OF LINE.

*  SELECTION-SCREEN BEGIN OF LINE.
*    SELECTION-SCREEN POSITION 5.
*    PARAMETERS p_sim AS CHECKBOX DEFAULT 'X'
*                     MODIF ID sim
*                     USER-COMMAND uc2.
*    SELECTION-SCREEN COMMENT 10(30) TEXT-csm
*      FOR FIELD p_sim MODIF ID sim.
*  SELECTION-SCREEN END OF LINE.

  PARAMETERS p_s3 RADIOBUTTON GROUP rb1 MODIF ID mod.

    SELECTION-SCREEN BEGIN OF LINE.
    SELECTION-SCREEN COMMENT 5(20) TEXT-csm MODIF ID sim.
    PARAMETERS p_sim AS CHECKBOX DEFAULT 'X'
                       MODIF ID sim
                       USER-COMMAND uc2.
  SELECTION-SCREEN END OF LINE.

SELECTION-SCREEN END OF BLOCK bl2.


TYPES: BEGIN OF ty_ap_plant,
         bukrs TYPE bukrs,
         werks TYPE werks_d,
         bwkey TYPE bwkey,
       END OF ty_ap_plant,
       ty_ap_plants TYPE STANDARD TABLE OF ty_ap_plant WITH DEFAULT KEY,
       BEGIN OF ty_ap_context,
         bukrs   TYPE bukrs,
         payload TYPE xstring,
       END OF ty_ap_context,
       BEGIN OF ty_ap_meta,
         bukrs      TYPE bukrs,
         werks      TYPE werks_d,
         ryear      TYPE gjahr,
         poper      TYPE poper,
         materials  TYPE i,
         documents  TYPE i,
         cogs_lines TYPE i,
         cons_lines TYPE i,
       END OF ty_ap_meta,
       BEGIN OF ty_ap_task,
         taskname TYPE c LENGTH 32,
         bukrs    TYPE bukrs,
         werks    TYPE werks_d,
         state    TYPE c LENGTH 1,
         message  TYPE bapi_msg,
         meta     TYPE ty_ap_meta,
       END OF ty_ap_task.

DATA: gt_ap_plants  TYPE ty_ap_plants,
      gt_ap_context TYPE HASHED TABLE OF ty_ap_context
                          WITH UNIQUE KEY bukrs,
      gt_ap_tasks   TYPE STANDARD TABLE OF ty_ap_task WITH DEFAULT KEY,
      gt_ap_seltab  TYPE STANDARD TABLE OF rsparams WITH DEFAULT KEY,
      gv_ap_limit   TYPE i,
      gv_ap_free    TYPE i,
      gv_ap_active  TYPE i,
      gv_ap_failed  TYPE abap_bool,
      gv_ap_timeout TYPE abap_bool,
      gv_ap_detail  TYPE abap_bool,
      gv_ap_bapierr TYPE abap_bool,
      gv_ap_started TYPE timestamp,
      gv_ap_label   TYPE c LENGTH 50.

SELECTION-SCREEN BEGIN OF BLOCK bap WITH FRAME TITLE TEXT-s03.
  PARAMETERS: pa_par   TYPE abap_bool DEFAULT 'X', "NO-DISPLAY,
              pa_group TYPE rzlli_apcl,
              pa_lower TYPE i DEFAULT 15,
              pa_upper TYPE i DEFAULT 15,
              pa_tol   TYPE decfloat16 DEFAULT '1',
              pa_wait  TYPE i DEFAULT 21600 NO-DISPLAY,
              pa_retry TYPE i DEFAULT 30    NO-DISPLAY,
              pa_det   TYPE abap_bool DEFAULT space NO-DISPLAY.
SELECTION-SCREEN END OF BLOCK bap.

PARAMETERS: pa_wkr  TYPE abap_bool NO-DISPLAY,
            pa_wbuk TYPE bukrs NO-DISPLAY,
            pa_wwrk TYPE werks_d NO-DISPLAY.


DATA gv_default_loaded TYPE abap_bool VALUE abap_false. "Variante DEFAULT
