FUNCTION ZFMCO_HK_6.
*"--------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_REQ_DIM) TYPE  ZGL_REQ_DIM
*"     REFERENCE(IS_DEF_DIM) TYPE  ZGL_DEF_DIM
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"--------------------------------------------------------------------


*    -------------------------------   ZZCHANNEL    -----------------------------------------
  IF is_req_dim-zzchannel IS NOT INITIAL.
*    SELECT SINGLE *
*        FROM ztco_chnl_purch
*        WHERE werks = @cs_acdoca-werks
*        INTO @DATA(ls_chnl).
*
*    CONCATENATE ls_chnl-zzchannel cs_acdoca-werks into cs_acdoca-zzchannel.
*
*    IF cs_acdoca-zzchannel IS INITIAL.
*      cs_acdoca-zzchannel = is_def_dim-zzchannel.
*    ENDIF.

  CALL FUNCTION 'ZFMCO_GET_CHANNEL'
      EXPORTING
        iv_type   = 'HK_6'
    CHANGING
      cs_acdoca = cs_acdoca.

    IF cs_acdoca-zzchannel IS INITIAL.
      cs_acdoca-zzchannel = is_def_dim-zzchannel.
    ENDIF.
  ENDIF.

ENDFUNCTION.
