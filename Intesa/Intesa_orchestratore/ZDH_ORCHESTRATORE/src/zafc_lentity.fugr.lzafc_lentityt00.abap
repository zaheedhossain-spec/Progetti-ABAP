*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_LENTITY....................................*
DATA:  BEGIN OF STATUS_ZAFC_LENTITY                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_LENTITY                  .
CONTROLS: TCTRL_ZAFC_LENTITY
            TYPE TABLEVIEW USING SCREEN '0010'.
*.........table declarations:.................................*
TABLES: *ZAFC_LENTITY                  .
TABLES: ZAFC_LENTITY                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
