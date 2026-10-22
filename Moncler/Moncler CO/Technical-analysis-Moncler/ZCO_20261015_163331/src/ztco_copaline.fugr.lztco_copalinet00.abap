*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_COPALINE...................................*
DATA:  BEGIN OF STATUS_ZTCO_COPALINE                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_COPALINE                 .
CONTROLS: TCTRL_ZTCO_COPALINE
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_COPALINE                 .
TABLES: ZTCO_COPALINE                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
