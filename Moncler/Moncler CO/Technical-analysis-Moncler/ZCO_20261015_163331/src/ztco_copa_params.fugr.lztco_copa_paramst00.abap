*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_COPA_PARAMS................................*
DATA:  BEGIN OF STATUS_ZTCO_COPA_PARAMS              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_COPA_PARAMS              .
CONTROLS: TCTRL_ZTCO_COPA_PARAMS
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_COPA_PARAMS              .
TABLES: ZTCO_COPA_PARAMS               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
