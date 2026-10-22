*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_BALSHEET...................................*
DATA:  BEGIN OF STATUS_ZTCO_BALSHEET                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_BALSHEET                 .
CONTROLS: TCTRL_ZTCO_BALSHEET
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_BALSHEET                 .
TABLES: ZTCO_BALSHEET                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
