FUNCTION ZFMCO_HK_35.
*"--------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_REQ_DIM) TYPE  ZGL_REQ_DIM
*"     REFERENCE(IS_DEF_DIM) TYPE  ZGL_DEF_DIM
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"--------------------------------------------------------------------

* ----------------------   MARKET --------------------------------------------------------
  IF is_req_dim-zzmarket IS NOT INITIAL.
    cs_acdoca-zzmarket = is_def_dim-zzmarket.
  ENDIF.

* ----------------------   BRAND --------------------------------------------------------
  IF is_req_dim-zzbrand IS NOT INITIAL.
    cs_acdoca-zzbrand = is_def_dim-zzbrand.
  ENDIF.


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
        iv_type   = 'HK_35'
    CHANGING
      cs_acdoca = cs_acdoca.

    IF cs_acdoca-zzchannel IS INITIAL.
      cs_acdoca-zzchannel = is_def_dim-zzchannel.
    ENDIF.
  ENDIF.

ENDFUNCTION.
