*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_STD_PRICE_0................................*
DATA:  BEGIN OF STATUS_ZTCO_STD_PRICE_0              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_STD_PRICE_0              .
CONTROLS: TCTRL_ZTCO_STD_PRICE_0
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_STD_PRICE_0              .
TABLES: ZTCO_STD_PRICE_0               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
