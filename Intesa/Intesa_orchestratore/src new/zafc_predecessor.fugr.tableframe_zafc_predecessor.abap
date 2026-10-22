*---------------------------------------------------------------------*
*    program for:   TABLEFRAME_ZAFC_PREDECESSOR
*---------------------------------------------------------------------*
FUNCTION TABLEFRAME_ZAFC_PREDECESSOR   .

  PERFORM TABLEFRAME TABLES X_HEADER X_NAMTAB DBA_SELLIST DPL_SELLIST
                            EXCL_CUA_FUNCT
                     USING  CORR_NUMBER VIEW_ACTION VIEW_NAME.

ENDFUNCTION.
