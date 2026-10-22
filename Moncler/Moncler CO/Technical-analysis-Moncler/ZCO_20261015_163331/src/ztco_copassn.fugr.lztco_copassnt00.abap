*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_COPASSN....................................*
DATA:  BEGIN OF STATUS_ZTCO_COPASSN                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_COPASSN                  .
CONTROLS: TCTRL_ZTCO_COPASSN
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_COPASSN                  .
TABLES: ZTCO_COPASSN                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
