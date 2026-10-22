function zfmco_cogs_ds_deriv.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(IS_REQ_DIM) TYPE  ZGL_REQ_DIM
*"     REFERENCE(IS_DEF_DIM) TYPE  ZGL_DEF_DIM
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"----------------------------------------------------------------------

* ----------------------   MARKET --------------------------------------------------------
  if is_req_dim-zzmarket is not initial.
    cs_acdoca-zzmarket = is_def_dim-zzmarket.
  endif.

* ----------------------   BRAND --------------------------------------------------------
  if is_req_dim-zzbrand is not initial.
    cs_acdoca-zzbrand = is_def_dim-zzbrand.
  endif.

* ----------------------   SALES TYPE --------------------------------------------------------
  if is_req_dim-zzsalestyp is not initial.
*    SELECT SINGLE kunnr, land1, katr3
*    FROM kna1
*    WHERE kunnr = @cs_acdoca-werks
*    INTO @DATA(ls_salestyp).
*
*    MOVE ls_salestyp-katr3 TO cs_acdoca-zzsalestyp.
*
*    DATA: ls_kna1 TYPE kna1.
*    CALL FUNCTION 'KNA1_SINGLE_READ'
*      EXPORTING
*        kna1_kunnr    = CONV kunnr( cs_acdoca-werks )
*      IMPORTING
*        wkna1         = ls_kna1
*      EXCEPTIONS
*        not_found     = 1
*        kunnr_blocked = 2
*        OTHERS        = 3.
*
*    MOVE ls_kna1-katr3 TO cs_acdoca-zzsalestyp.
*
*    IF cs_acdoca-zzsalestyp IS INITIAL.
*      cs_acdoca-zzsalestyp = is_def_dim-zzsalestyp.
*    ENDIF.
    cs_acdoca-zzsalestyp = '30'.
  endif.


* ----------------------   SEASON --------------------------------------------------------
  if is_req_dim-zzseason is not initial.

    call function 'ZFMCO_GET_SEASON'
      changing
        cs_acdoca = cs_acdoca.


    if cs_acdoca-zzseason is initial.
      cs_acdoca-zzseason = is_def_dim-zzseason.
    endif.
  endif.



*    -------------------------------   ZZLINE    -----------------------------------------
  if is_req_dim-zzline is not initial.
    select single mara~matnr, mara~brand_id, fg1~zzprodivcode, fg1~zzbusiarea, fg1~zzmcrline, fg2~zzgender, fg1~zzeleline
      from mara
      inner join ztmd_marafg1 as fg1 on fg1~matnr = mara~matnr
      inner join ztmd_marafg2 as fg2 on fg2~matnr = mara~matnr
      into @data(ls_line)
      where mara~matnr = @cs_acdoca-matnr.

    if sy-subrc = 0.

      select single *
        from ztmd_gender_map
        into @data(ls_gender_map)
        where zzgender = @ls_line-zzgender.

      if ls_line-zzprodivcode is initial.
        ls_line-zzprodivcode = 'Z'.
      endif.

      if ls_line-zzbusiarea is initial.
        ls_line-zzbusiarea = 'Z'.
      endif.

      if ls_line-zzmcrline is initial.
        ls_line-zzmcrline = 'Z'.
      endif.

      if ls_gender_map-zzgender_cp is initial.
        ls_gender_map-zzgender_cp = 'Z'.
      endif.

      if ls_line-zzeleline is initial.
        ls_line-zzeleline = 'Z'.
      endif.

      concatenate ls_line-zzprodivcode ls_line-zzbusiarea ls_line-zzmcrline ls_gender_map-zzgender_cp ls_line-zzeleline into cs_acdoca-zzline.

      select single *
        from zca_line
        where zzline = @cs_acdoca-zzline
        into @data(ls_zzline).

    endif.
  endif.


*    -------------------------------   ZZCHANNEL    -----------------------------------------
  if is_req_dim-zzchannel is not initial.
*    SELECT SINGLE *
*      FROM ztco_chnl_purch
*      WHERE werks = @cs_acdoca-werks
*      INTO @DATA(ls_chnl).
*
*    CONCATENATE ls_chnl-zzchannel cs_acdoca-werks into cs_acdoca-zzchannel.
*
*    IF cs_acdoca-zzchannel IS INITIAL.
*      cs_acdoca-zzchannel = is_def_dim-zzchannel.
*    ENDIF.

    call function 'ZFMCO_GET_CHANNEL'
      exporting
        iv_type   = 'COGS_DS'
      changing
        cs_acdoca = cs_acdoca.

    if cs_acdoca-zzchannel is initial.
      cs_acdoca-zzchannel = is_def_dim-zzchannel.
    endif.
  endif.

endfunction.
