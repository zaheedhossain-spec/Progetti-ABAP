*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_SALES_ORG..................................*
DATA:  BEGIN OF STATUS_ZTCO_SALES_ORG                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_SALES_ORG                .
CONTROLS: TCTRL_ZTCO_SALES_ORG
            TYPE TABLEVIEW USING SCREEN '0002'.
*.........table declarations:.................................*
TABLES: *ZTCO_SALES_ORG                .
TABLES: ZTCO_SALES_ORG                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
