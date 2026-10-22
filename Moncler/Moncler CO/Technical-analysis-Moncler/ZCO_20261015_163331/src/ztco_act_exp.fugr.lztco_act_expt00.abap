*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_ACT_EXP....................................*
DATA:  BEGIN OF STATUS_ZTCO_ACT_EXP                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_ACT_EXP                  .
CONTROLS: TCTRL_ZTCO_ACT_EXP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_ACT_EXP                  .
TABLES: ZTCO_ACT_EXP                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
