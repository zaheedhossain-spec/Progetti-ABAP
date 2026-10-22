*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_QUERY_MAP..................................*
DATA:  BEGIN OF STATUS_ZAFC_QUERY_MAP                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_QUERY_MAP                .
CONTROLS: TCTRL_ZAFC_QUERY_MAP
            TYPE TABLEVIEW USING SCREEN '0010'.
*.........table declarations:.................................*
TABLES: *ZAFC_QUERY_MAP                .
TABLES: ZAFC_QUERY_MAP                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
