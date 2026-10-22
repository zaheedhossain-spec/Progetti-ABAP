*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_PLNPRICELOG................................*
DATA:  BEGIN OF STATUS_ZTCO_PLNPRICELOG              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_PLNPRICELOG              .
CONTROLS: TCTRL_ZTCO_PLNPRICELOG
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_PLNPRICELOG              .
TABLES: ZTCO_PLNPRICELOG               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
