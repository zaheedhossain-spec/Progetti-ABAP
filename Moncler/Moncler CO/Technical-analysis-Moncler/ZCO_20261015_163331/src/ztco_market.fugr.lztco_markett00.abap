*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_MARKET.....................................*
DATA:  BEGIN OF STATUS_ZTCO_MARKET                   .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_MARKET                   .
CONTROLS: TCTRL_ZTCO_MARKET
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_MARKET                   .
TABLES: *ZTCO_MARKET_T                 .
TABLES: ZTCO_MARKET                    .
TABLES: ZTCO_MARKET_T                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
