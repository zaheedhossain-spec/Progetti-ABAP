*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMD_DISTAREA...................................*
DATA:  BEGIN OF STATUS_ZTMD_DISTAREA                 .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMD_DISTAREA                 .
CONTROLS: TCTRL_ZTMD_DISTAREA
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMD_DISTAREA                 .
TABLES: ZTMD_DISTAREA                  .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
