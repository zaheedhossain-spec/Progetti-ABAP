*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMD_BRANDMAP...................................*
DATA:  BEGIN OF STATUS_ZTMD_BRANDMAP                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMD_BRANDMAP                 .
CONTROLS: TCTRL_ZTMD_BRANDMAP
            TYPE TABLEVIEW USING SCREEN '0002'.
*.........table declarations:.................................*
TABLES: *ZTMD_BRANDMAP                 .
TABLES: ZTMD_BRANDMAP                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
