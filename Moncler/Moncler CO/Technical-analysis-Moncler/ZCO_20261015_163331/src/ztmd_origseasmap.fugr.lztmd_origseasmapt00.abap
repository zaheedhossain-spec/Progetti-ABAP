*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMD_ORIGSEASMAP................................*
DATA:  BEGIN OF STATUS_ZTMD_ORIGSEASMAP              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMD_ORIGSEASMAP              .
CONTROLS: TCTRL_ZTMD_ORIGSEASMAP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMD_ORIGSEASMAP              .
TABLES: ZTMD_ORIGSEASMAP               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
