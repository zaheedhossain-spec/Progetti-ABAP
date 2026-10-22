*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCO_RECACC_TAB..................................*
DATA:  BEGIN OF STATUS_ZCO_RECACC_TAB                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCO_RECACC_TAB                .
CONTROLS: TCTRL_ZCO_RECACC_TAB
            TYPE TABLEVIEW USING SCREEN '0002'.
*.........table declarations:.................................*
TABLES: *ZCO_RECACC_TAB                .
TABLES: ZCO_RECACC_TAB                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
