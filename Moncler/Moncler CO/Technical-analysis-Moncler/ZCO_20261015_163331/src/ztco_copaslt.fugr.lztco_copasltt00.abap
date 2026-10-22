*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_COPASLT....................................*
DATA:  BEGIN OF STATUS_ZTCO_COPASLT                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_COPASLT                  .
CONTROLS: TCTRL_ZTCO_COPASLT
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_COPASLT                  .
TABLES: ZTCO_COPASLT                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
