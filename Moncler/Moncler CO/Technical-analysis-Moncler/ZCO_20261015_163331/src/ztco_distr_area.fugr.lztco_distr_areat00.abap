*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_DISTR_AREA.................................*
DATA:  BEGIN OF STATUS_ZTCO_DISTR_AREA               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_DISTR_AREA               .
CONTROLS: TCTRL_ZTCO_DISTR_AREA
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_DISTR_AREA               .
TABLES: ZTCO_DISTR_AREA                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
