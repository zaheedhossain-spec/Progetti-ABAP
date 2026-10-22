*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_SRV_PARAM..................................*
DATA:  BEGIN OF STATUS_ZAFC_SRV_PARAM                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_SRV_PARAM                .
CONTROLS: TCTRL_ZAFC_SRV_PARAM
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZAFC_SRV_PARAM                .
TABLES: ZAFC_SRV_PARAM                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
