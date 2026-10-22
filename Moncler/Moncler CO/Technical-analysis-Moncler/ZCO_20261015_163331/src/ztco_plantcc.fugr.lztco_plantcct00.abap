*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_PLANTCC....................................*
DATA:  BEGIN OF STATUS_ZTCO_PLANTCC                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_PLANTCC                  .
CONTROLS: TCTRL_ZTCO_PLANTCC
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_PLANTCC                  .
TABLES: ZTCO_PLANTCC                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
