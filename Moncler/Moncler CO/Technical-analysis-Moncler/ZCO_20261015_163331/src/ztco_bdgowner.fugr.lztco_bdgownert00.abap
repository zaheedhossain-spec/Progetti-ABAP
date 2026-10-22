*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_BDGOWNER...................................*
DATA:  BEGIN OF STATUS_ZTCO_BDGOWNER                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_BDGOWNER                 .
CONTROLS: TCTRL_ZTCO_BDGOWNER
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_BDGOWNER                 .
TABLES: ZTCO_BDGOWNER                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
