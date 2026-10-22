*&---------------------------------------------------------------------*
*& Include          ZCO_PLNPRICE_TOP
*&---------------------------------------------------------------------*
TABLES: t001k, t001w, ztmd_cond_vend, mara, ztfi_intrastat.
"--------------------------------------------------------------
" Structure for output / saving in table Z_PLNPRICE
"--------------------------------------------------------------
TYPES: BEGIN OF ty_plnprice,
         " --- Keys / Identifiers ---
         id_run      TYPE timestamp,
         bukrs       TYPE bukrs,        " Company code (T001K-BUKRS)
         bwkey       TYPE t001k-bwkey,      " Valuation area / Plant (T001K-BWKEY)
         matnr       TYPE matnr,        " Material number (MBEW-MATNR)
         season      TYPE ztmd_cond_vend-fsh_season,
         gjahr       TYPE ztmd_cond_vend-fsh_season_year,

         " --- Product classification ---
         zzmodel     TYPE mara-zzmodel,    " Product model (MARA-ZZMODEL)
         zzproyear   TYPE ztmd_marafg1-zzproyear, " Production year (ZTMD_MARAFG1-ZZPROYEAR)
         zzenasea    TYPE ztmd_marafg1-zzenasea,  " Production season (ZTMD_MARAFG1-ZZENASEA)
         zzeline     TYPE ztmd_marafg1-zzeleline, " Product line (ZTMD_MARAFG1-ZZELELINE)
         zzparte     TYPE mara-zzparte,    " Part (MARA-ZZPARTE)
         zzfpr       TYPE mara-zzfpr,      " Price area (MARA-ZZFPR)
         zzcodcolor  TYPE mara-zzcodcolor, " Color code (MARA-ZZCODCOLOR)

         " --- Pricing info from ZCOND / A920/A921 ---
         zzcustbill  TYPE ztmd_cond_vend-zzcustbill, " Customer billing code (ZCOND-ZZCUSTBILL)
         zpltyp      TYPE a920-pltyp,                " Price list type (ZCOND-PLTYP)
         zprclist    TYPE knumh,                     " Price list condition number (A920/A921-KNUMH)

         " --- Cost and currency info ---
         zlotccst    TYPE marc-losgr,      " Lot cost (MARC-LOSGR)
         zzcurcc     TYPE t001-waers,      " Company currency (T001-WAERS)

         " --- Fields not present in CDS but required in the process ---
*  zziccust    TYPE ztmd_dest_sped-zziccust, " Intercompany customer code (from ZDEST)
         knuhm       TYPE knumh,                   " Fallback condition record (A921-KNUMH)
         kschl       TYPE kschl,                   " Condition type (constant 'ZIC1')
         kbetr       TYPE konv-kbetr,              " Condition amount (KONV-KBETR)
         konwa       TYPE konv-waers,             " Condition currency (KONV-KONWA)
         kpein       TYPE konv-kpein,              " Price unit (KONV-KPEIN)
         zcurconv    TYPE tcurr-ukurs,             " Conversion rate (TCURR-UKURS)
         zplnprc     TYPE konv-kbetr,              " Calculated planned price (final result)
         zpld1       TYPE dats,                    " Load date (for MBEW-ZPLD1)
         source_flag TYPE char1,                   " Optional trace/debug flag
         stprs       TYPE stprs,
         laepr       TYPE laepr,
       END OF ty_plnprice,
       BEGIN OF ty_output,
         bukrs   TYPE bukrs,
         bwkey   TYPE t001k-bwkey,
         matnr   TYPE matnr,
         zzfpr   TYPE mara-zzfpr,
         zplnprc TYPE konv-kbetr,
         konwa   TYPE konv-waers,
         zpld1   TYPE dats,
         stprs   TYPE stprs,
         laepr   TYPE laepr,
       END OF ty_output,
       BEGIN OF ty_null,
         bukrs   TYPE bukrs,
         bwkey   TYPE t001k-bwkey,
         matnr   TYPE matnr,
         season  TYPE fsh_saiso,
         gjahr   TYPE fsh_saisj,
         zplnprc TYPE konv-kbetr,
         konwa   TYPE konv-waers,
         zpld1   TYPE dats,
       END OF ty_null,
       tty_plnprice TYPE TABLE OF  ty_plnprice,
       tty_logtable TYPE TABLE OF  ztco_plnpricelog,
       tty_output   TYPE TABLE OF  ty_output,
       tty_null     TYPE TABLE OF  ty_null,
       tty_generic  TYPE  ztco_pln_generic.

DATA: gt_salv_tab   TYPE tty_plnprice,
      gt_sku        TYPE tty_plnprice,
      gt_salv_out   TYPE tty_output,
      gt_csv_tab    TYPE TABLE OF ztco_csv_plnprc,
      gt_std_out    TYPE TABLE OF ztco_std_price_0,
      go_print_alv  TYPE REF TO cl_salv_table,
      gt_out        TYPE tty_output,
      gt_generic    TYPE tty_generic,
      gv_free_tasks TYPE i.

CONSTANTS: cs_lim_foreground TYPE i VALUE 500, "MAX RECORDS FOR CSV EXECUTION IN FOREGROUND
           cs_preview_limit  TYPE i VALUE 1000. "MAX RECORDS FOR PREVIEW MODE DISPLAY
