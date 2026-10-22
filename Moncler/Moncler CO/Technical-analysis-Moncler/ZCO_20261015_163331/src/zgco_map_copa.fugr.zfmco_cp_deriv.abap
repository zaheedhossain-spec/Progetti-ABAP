FUNCTION zfmco_cp_deriv.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_REQ_DIM) TYPE  ZGL_REQ_DIM
*"     REFERENCE(IS_DEF_DIM) TYPE  ZGL_DEF_DIM
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"----------------------------------------------------------------------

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

  CALL FUNCTION 'ZFMCO_GET_CHANNEL'
      EXPORTING
        iv_type   = 'CP'
    CHANGING
      cs_acdoca = cs_acdoca.


    IF cs_acdoca-zzchannel IS INITIAL.
      cs_acdoca-zzchannel = is_def_dim-zzchannel.
    ENDIF.
  ENDIF.
ENDFUNCTION.
