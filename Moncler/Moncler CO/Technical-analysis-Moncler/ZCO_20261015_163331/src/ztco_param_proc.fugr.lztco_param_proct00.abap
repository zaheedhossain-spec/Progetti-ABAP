*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_PARAM_PROC.................................*
DATA:  BEGIN OF STATUS_ZTCO_PARAM_PROC               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_PARAM_PROC               .
CONTROLS: TCTRL_ZTCO_PARAM_PROC
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_PARAM_PROC               .
TABLES: ZTCO_PARAM_PROC                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
