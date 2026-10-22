*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_COPABRAND..................................*
DATA:  BEGIN OF STATUS_ZTCO_COPABRAND                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_COPABRAND                .
CONTROLS: TCTRL_ZTCO_COPABRAND
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_COPABRAND                .
TABLES: ZTCO_COPABRAND                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
