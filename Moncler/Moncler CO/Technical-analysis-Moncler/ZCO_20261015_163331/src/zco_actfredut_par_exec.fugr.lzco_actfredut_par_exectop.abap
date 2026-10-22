FUNCTION-POOL zco_actfredut_par_exec.       "MESSAGE-ID ..

* INCLUDE LZCO_ACTFREDUT_PAR_EXECD...        " Local class definition

TABLES: acdoca, mbew, ztco_act_perc. "Modifica Gabriele Giovannangeli 18/05/2026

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
