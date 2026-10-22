*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_RL_CONTRACT................................*
DATA:  BEGIN OF STATUS_ZTCO_RL_CONTRACT              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_RL_CONTRACT              .
CONTROLS: TCTRL_ZTCO_RL_CONTRACT
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_RL_CONTRACT              .
TABLES: ZTCO_RL_CONTRACT               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
