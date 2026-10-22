*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_FREDUT_POST................................*
DATA:  BEGIN OF STATUS_ZTCO_FREDUT_POST              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_FREDUT_POST              .
CONTROLS: TCTRL_ZTCO_FREDUT_POST
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_FREDUT_POST              .
TABLES: ZTCO_FREDUT_POST               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
