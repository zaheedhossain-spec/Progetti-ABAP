*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_MATACTVAL..................................*
DATA:  BEGIN OF STATUS_ZTCO_MATACTVAL                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_MATACTVAL                .
CONTROLS: TCTRL_ZTCO_MATACTVAL
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_MATACTVAL                .
TABLES: ZTCO_MATACTVAL                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
