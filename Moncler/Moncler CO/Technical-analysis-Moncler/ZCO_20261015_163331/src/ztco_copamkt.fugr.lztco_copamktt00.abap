*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_COPAMKT....................................*
DATA:  BEGIN OF STATUS_ZTCO_COPAMKT                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_COPAMKT                  .
CONTROLS: TCTRL_ZTCO_COPAMKT
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_COPAMKT                  .
TABLES: ZTCO_COPAMKT                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
