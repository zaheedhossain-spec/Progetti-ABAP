*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_CONN.......................................*
DATA:  BEGIN OF STATUS_ZAFC_CONN                     .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_CONN                     .
CONTROLS: TCTRL_ZAFC_CONN
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZAFC_CONN                     .
TABLES: ZAFC_CONN                      .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
