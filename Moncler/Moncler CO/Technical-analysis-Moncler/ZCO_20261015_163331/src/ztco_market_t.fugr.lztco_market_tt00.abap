*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_MARKET_T...................................*
DATA:  BEGIN OF STATUS_ZTCO_MARKET_T                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_MARKET_T                 .
CONTROLS: TCTRL_ZTCO_MARKET_T
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_MARKET_T                 .
TABLES: ZTCO_MARKET_T                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
