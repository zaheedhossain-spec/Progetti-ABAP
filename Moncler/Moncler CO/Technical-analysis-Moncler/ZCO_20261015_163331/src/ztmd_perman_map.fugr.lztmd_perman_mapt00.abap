*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMD_PERMAN_MAP.................................*
DATA:  BEGIN OF STATUS_ZTMD_PERMAN_MAP               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMD_PERMAN_MAP               .
CONTROLS: TCTRL_ZTMD_PERMAN_MAP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMD_PERMAN_MAP               .
TABLES: ZTMD_PERMAN_MAP                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
