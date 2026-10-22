*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTMD_SEASONMAP..................................*
DATA:  BEGIN OF STATUS_ZTMD_SEASONMAP                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTMD_SEASONMAP                .
CONTROLS: TCTRL_ZTMD_SEASONMAP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTMD_SEASONMAP                .
TABLES: ZTMD_SEASONMAP                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
