*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_QUERY_DEF..................................*
DATA:  BEGIN OF STATUS_ZAFC_QUERY_DEF                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_QUERY_DEF                .
CONTROLS: TCTRL_ZAFC_QUERY_DEF
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZAFC_QUERY_DEF                .
TABLES: ZAFC_QUERY_DEF                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
