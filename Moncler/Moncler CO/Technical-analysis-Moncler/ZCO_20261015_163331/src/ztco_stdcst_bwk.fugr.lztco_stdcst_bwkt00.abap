*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTCO_STDCST_BWK.................................*
DATA:  BEGIN OF STATUS_ZTCO_STDCST_BWK               .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTCO_STDCST_BWK               .
CONTROLS: TCTRL_ZTCO_STDCST_BWK
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTCO_STDCST_BWK               .
TABLES: ZTCO_STDCST_BWK                .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
