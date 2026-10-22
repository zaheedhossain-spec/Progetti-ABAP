*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCO_REVCDC_PR...................................*
DATA:  BEGIN OF STATUS_ZCO_REVCDC_PR                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCO_REVCDC_PR                 .
CONTROLS: TCTRL_ZCO_REVCDC_PR
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCO_REVCDC_PR                 .
TABLES: ZCO_REVCDC_PR                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
