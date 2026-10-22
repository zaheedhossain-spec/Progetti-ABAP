*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZCO_NEGSTOCK....................................*
DATA:  BEGIN OF STATUS_ZCO_NEGSTOCK                  .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZCO_NEGSTOCK                  .
CONTROLS: TCTRL_ZCO_NEGSTOCK
            TYPE TABLEVIEW USING SCREEN '0002'.
*.........table declarations:.................................*
TABLES: *ZCO_NEGSTOCK                  .
TABLES: ZCO_NEGSTOCK                   .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
