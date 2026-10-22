*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZAFC_SRV_JOBDEF.................................*
DATA:  BEGIN OF STATUS_ZAFC_SRV_JOBDEF               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZAFC_SRV_JOBDEF               .
CONTROLS: TCTRL_ZAFC_SRV_JOBDEF
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZAFC_SRV_JOBDEF               .
TABLES: ZAFC_SRV_JOBDEF                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
