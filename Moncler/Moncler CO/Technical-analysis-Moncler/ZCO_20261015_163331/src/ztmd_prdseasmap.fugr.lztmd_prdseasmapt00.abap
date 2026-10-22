*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMD_PRDSEASMAP.................................*
DATA:  BEGIN OF STATUS_ZTMD_PRDSEASMAP               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMD_PRDSEASMAP               .
CONTROLS: TCTRL_ZTMD_PRDSEASMAP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMD_PRDSEASMAP               .
TABLES: ZTMD_PRDSEASMAP                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
