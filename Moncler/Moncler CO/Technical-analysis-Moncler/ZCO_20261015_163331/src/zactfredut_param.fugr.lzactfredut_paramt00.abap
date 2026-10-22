*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZACTFREDUT_PARAM................................*
DATA:  BEGIN OF STATUS_ZACTFREDUT_PARAM              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZACTFREDUT_PARAM              .
CONTROLS: TCTRL_ZACTFREDUT_PARAM
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZACTFREDUT_PARAM              .
TABLES: ZACTFREDUT_PARAM               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
