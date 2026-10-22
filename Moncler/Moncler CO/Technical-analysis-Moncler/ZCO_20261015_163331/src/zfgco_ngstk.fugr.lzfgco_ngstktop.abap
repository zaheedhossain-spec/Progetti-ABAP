FUNCTION-POOL ZFGCO_NGSTK.                  "MESSAGE-ID ..

* INCLUDE LZFGCO_NGSTKD...                   " Local class definition
TYPES: BEGIN OF ty_stock,
         matnr    TYPE matnr,
         maktx    TYPE maktx,
         bukrs    TYPE bukrs,
         butxt    TYPE butxt,
         bwkey    TYPE werks_d,
         name1    TYPE name1_gp,
         ref_year TYPE gjahr,
         period   TYPE poper,
         quantity TYPE menge_d,
       END OF ty_stock,

       BEGIN OF ty_temp_qty,
         material_neg TYPE matnr,
         material_pos TYPE matnr,
         qty_par      TYPE menge_d,
         qty_mov      TYPE menge_d,
         bwkey        TYPE werks_d,
       END OF ty_temp_qty,

       BEGIN OF ty_stock_adj,
         matnr          TYPE matnr,
         maktx          TYPE maktx,
         bukrs          TYPE bukrs,
         butxt          TYPE butxt,
         bwkey          TYPE werks_d,
         name1          TYPE name1_gp,
         ref_year       TYPE gjahr,
         period         TYPE poper,
         quantity_start TYPE menge_d,
         matnr_de       TYPE matnr,
         bwkey_de       TYPE werks_d,
         quantity_end   TYPE menge_d,
         zzmodel        TYPE zemd_model,
         zzparte        TYPE zemd_parte,
         zzcodcolor     TYPE zemd_codcolor,
         lgort          TYPE lgort_d,
         mblnr_n        TYPE mblnr,
         stdprice       TYPE mbew-stprs,
       END OF ty_stock_adj,

       tty_stock_adj TYPE TABLE OF ty_stock_adj WITH DEFAULT KEY,
       tty_cds_stock TYPE TABLE OF zcds_neg_stock_st.

DATA: gt_neg      TYPE TABLE OF ty_stock,
      gt_neg_adj  TYPE TABLE OF ty_stock_adj,
      gs_neg      TYPE ty_stock,
      gs_neg_adj  TYPE ty_stock_adj,
      gt_pos_adj  TYPE TABLE OF ty_stock_adj,
      gt_salv_adj TYPE TABLE OF zco_negstock,
      gs_pos_adj  TYPE ty_stock_adj,
      gv_adj      TYPE c,
      gv_pos      TYPE c.

DATA: gv_werks TYPE werks_d,
      gv_bukrs TYPE bukrs,
      gv_year  TYPE mbewh-lfgja,
      gv_monat TYPE mbewh-lfmon,
      gv_test  TYPE xfeld.

DATA: gr_matnr      TYPE RANGE OF matnr,
      gr_bklas_incl TYPE RANGE OF bklas,
      gr_bwkey_excl TYPE RANGE OF bwkey.

DATA: gt_all_stock  TYPE tty_cds_stock,
      gt_mbew_bulk  TYPE tty_cds_stock,
      gt_ccst_bulk  TYPE TABLE OF zcds_ccst_stock_mbew.


**Begin of Mod. A.Scotti 28.09.2026 ***
* Unità di misura base materiali per controllo compensazione
TYPES: BEGIN OF ty_mat_meins,
         matnr TYPE mara-matnr,
         meins TYPE mara-meins,
       END OF ty_mat_meins.

DATA gt_mat_meins TYPE HASHED TABLE OF ty_mat_meins
                  WITH UNIQUE KEY matnr.
**End of Mod. A.Scotti 28.09.2026 ***
