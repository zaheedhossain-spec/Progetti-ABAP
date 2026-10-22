*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_CHNL_PURCH.................................*
DATA:  BEGIN OF STATUS_ZTCO_CHNL_PURCH               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_CHNL_PURCH               .
CONTROLS: TCTRL_ZTCO_CHNL_PURCH
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_CHNL_PURCH               .
TABLES: ZTCO_CHNL_PURCH                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
