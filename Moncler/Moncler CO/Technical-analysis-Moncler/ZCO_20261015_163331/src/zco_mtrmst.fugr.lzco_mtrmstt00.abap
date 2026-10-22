*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCO_MTRMST......................................*
DATA:  BEGIN OF STATUS_ZCO_MTRMST                    .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCO_MTRMST                    .
CONTROLS: TCTRL_ZCO_MTRMST
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZCO_MTRMST                    .
TABLES: ZCO_MTRMST                     .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
