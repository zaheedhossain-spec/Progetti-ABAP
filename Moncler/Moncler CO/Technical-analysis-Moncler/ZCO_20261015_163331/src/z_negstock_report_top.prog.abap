*&---------------------------------------------------------------------*
*& Include          Z_NEGSTOCK_REPORT_TOP
*&---------------------------------------------------------------------*
TABLES: t001k, bkpf, mara, mbewh.

TYPES: BEGIN OF ty_stock,
         matnr    TYPE acdoca-matnr,
         maktx    TYPE makt-maktx,
         bukrs    TYPE acdoca-rbukrs,
         butxt    TYPE t001-butxt,
         bwkey    TYPE acdoca-werks,
         name1    TYPE t001w-name1,
         ref_year TYPE acdoca-gjahr,
         period   TYPE acdoca-poper,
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
         matnr          TYPE acdoca-matnr,
         maktx          TYPE makt-maktx,
         bukrs          TYPE acdoca-rbukrs,
         butxt          TYPE t001-butxt,
         bwkey          TYPE acdoca-werks,
         name1          TYPE t001w-name1,
         ref_year       TYPE acdoca-gjahr,
         period         TYPE acdoca-poper,
         quantity_start TYPE menge_d,
         matnr_de       TYPE acdoca-matnr,
         bwkey_de       TYPE acdoca-werks,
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
      gt_mbew_curr        TYPE TABLE OF zcds_neg_stock_curr,
      gv_adj              TYPE c,
      gv_pos              TYPE c,
      gv_is_current_period TYPE abap_bool.


RANGES: gr_bklas_incl FOR mbew-bklas,
        gr_bwkey_excl FOR mbew-bwkey.


DATA: gv_free_tasks TYPE i.

DATA gv_default_loaded TYPE abap_bool VALUE abap_false. "Variante DEFAULT
