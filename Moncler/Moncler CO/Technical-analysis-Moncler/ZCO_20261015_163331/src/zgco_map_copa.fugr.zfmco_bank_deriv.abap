FUNCTION zfmco_bank_deriv.
*"--------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_REQ_DIM) TYPE  ZGL_REQ_DIM
*"     REFERENCE(IS_DEF_DIM) TYPE  ZGL_DEF_DIM
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"--------------------------------------------------------------------


*    -------------------------------   ZZCHANNEL    -----------------------------------------

*    SELECT SINGLE *
*      FROM ztco_chnl_purch
*      WHERE werks = @cs_acdoca-werks
*      INTO @DATA(ls_chnl).
*
*    CONCATENATE ls_chnl-zzchannel cs_acdoca-werks into cs_acdoca-zzchannel.
*

  CALL FUNCTION 'ZFMCO_GET_CHANNEL'
      EXPORTING
        iv_type   = 'BK'
    CHANGING
      cs_acdoca = cs_acdoca.

    IF cs_acdoca-zzchannel IS INITIAL.
      cs_acdoca-zzchannel = is_def_dim-zzchannel.
    ENDIF.

ENDFUNCTION.
