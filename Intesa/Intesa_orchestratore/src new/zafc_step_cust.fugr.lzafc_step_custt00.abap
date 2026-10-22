*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_STEP_CUST..................................*
DATA:  BEGIN OF STATUS_ZAFC_STEP_CUST                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_STEP_CUST                .
CONTROLS: TCTRL_ZAFC_STEP_CUST
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZAFC_STEP_CUST                .
TABLES: ZAFC_STEP_CUST                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
