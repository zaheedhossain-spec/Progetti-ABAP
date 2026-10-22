*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_PREDECESSOR................................*
DATA:  BEGIN OF STATUS_ZAFC_PREDECESSOR              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_PREDECESSOR              .
CONTROLS: TCTRL_ZAFC_PREDECESSOR
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZAFC_PREDECESSOR              .
TABLES: ZAFC_PREDECESSOR               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
