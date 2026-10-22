FUNCTION zfmco_cogs_ic_deriv.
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

* ----------------------   SALES TYPE --------------------------------------------------------
  IF is_req_dim-zzsalestyp IS NOT INITIAL.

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
  ENDIF.


* ----------------------   SEASON --------------------------------------------------------
  IF is_req_dim-zzseason IS NOT INITIAL.


    CALL FUNCTION 'ZFMCO_GET_SEASON'
      CHANGING
        cs_acdoca = cs_acdoca.

    IF cs_acdoca-zzseason IS INITIAL.
      cs_acdoca-zzseason = is_def_dim-zzseason.
    ENDIF.
  ENDIF.



*    -------------------------------   ZZLINE    -----------------------------------------
  IF is_req_dim-zzline IS NOT INITIAL.
    SELECT SINGLE mara~matnr, mara~brand_id, fg1~zzprodivcode, fg1~zzbusiarea, fg1~zzmcrline, fg2~zzgender, fg1~zzeleline
      FROM mara
      INNER JOIN ztmd_marafg1 AS fg1 ON fg1~matnr = mara~matnr
      INNER JOIN ztmd_marafg2 AS fg2 ON fg2~matnr = mara~matnr
      INTO @DATA(ls_line)
      WHERE mara~matnr = @cs_acdoca-matnr.

    IF sy-subrc = 0.

      SELECT SINGLE *
        FROM ztmd_gender_map
        INTO @DATA(ls_gender_map)
        WHERE zzgender = @ls_line-zzgender.

      IF ls_line-zzprodivcode IS INITIAL.
        ls_line-zzprodivcode = 'Z'.
      ENDIF.

      IF ls_line-zzbusiarea IS INITIAL.
        ls_line-zzbusiarea = 'Z'.
      ENDIF.

      IF ls_line-zzmcrline IS INITIAL.
        ls_line-zzmcrline = 'Z'.
      ENDIF.

      IF ls_gender_map-zzgender_cp IS INITIAL.
        ls_gender_map-zzgender_cp = 'Z'.
      ENDIF.

      IF ls_line-zzeleline IS INITIAL.
        ls_line-zzeleline = 'Z'.
      ENDIF.

      CONCATENATE ls_line-zzprodivcode ls_line-zzbusiarea ls_line-zzmcrline ls_gender_map-zzgender_cp ls_line-zzeleline INTO cs_acdoca-zzline.

      SELECT SINGLE *
        FROM zca_line
        WHERE zzline = @cs_acdoca-zzline
        INTO @DATA(ls_zzline).

    ENDIF.
  ENDIF.


*    -------------------------------   ZZCHANNEL    -----------------------------------------
  IF is_req_dim-zzchannel IS NOT INITIAL.

*    SELECT SINGLE zzchannel
*      FROM ztco_channel_ic
*      INTO @cs_acdoca-zzchannel
*      WHERE bukrs = @cs_acdoca-rbukrs
*      AND rassc = @cs_acdoca-rassc.



*    IF cs_acdoca-rassc = 'C001'.
*      CONCATENATE 'I21' cs_acdoca-kunnr INTO cs_acdoca-zzchannel.
*    ELSE.
*      CONCATENATE 'I11' cs_acdoca-kunnr INTO cs_acdoca-zzchannel.
*    ENDIF.

    CALL FUNCTION 'ZFMCO_GET_CHANNEL'
      EXPORTING
        iv_type   = 'COGS_IC'
      CHANGING
        cs_acdoca = cs_acdoca.

    IF cs_acdoca-zzchannel IS INITIAL.
      cs_acdoca-zzchannel = is_def_dim-zzchannel.
    ENDIF.
  ENDIF.

ENDFUNCTION.
