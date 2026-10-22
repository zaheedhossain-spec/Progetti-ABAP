*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMD_CHANNEL_MAP................................*
DATA:  BEGIN OF STATUS_ZTMD_CHANNEL_MAP              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMD_CHANNEL_MAP              .
CONTROLS: TCTRL_ZTMD_CHANNEL_MAP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMD_CHANNEL_MAP              .
TABLES: ZTMD_CHANNEL_MAP               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
