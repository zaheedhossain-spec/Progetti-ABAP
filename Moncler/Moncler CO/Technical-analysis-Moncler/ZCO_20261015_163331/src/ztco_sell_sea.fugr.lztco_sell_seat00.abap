*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_SELL_SEA...................................*
DATA:  BEGIN OF STATUS_ZTCO_SELL_SEA                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_SELL_SEA                 .
CONTROLS: TCTRL_ZTCO_SELL_SEA
            TYPE TABLEVIEW USING SCREEN '0002'.
*.........table declarations:.................................*
TABLES: *ZTCO_SELL_SEA                 .
TABLES: ZTCO_SELL_SEA                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
