*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_ACTCLOSING.................................*
DATA:  BEGIN OF STATUS_ZTCO_ACTCLOSING               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_ACTCLOSING               .
CONTROLS: TCTRL_ZTCO_ACTCLOSING
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_ACTCLOSING               .
TABLES: ZTCO_ACTCLOSING                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
