*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_CHANNEL_IC.................................*
DATA:  BEGIN OF STATUS_ZTCO_CHANNEL_IC               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_CHANNEL_IC               .
CONTROLS: TCTRL_ZTCO_CHANNEL_IC
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_CHANNEL_IC               .
TABLES: ZTCO_CHANNEL_IC                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
