FUNCTION zfmco_get_channel.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IV_TYPE) TYPE  CHAR10
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"----------------------------------------------------------------------

  DATA: ls_csks TYPE csks,
        ls_chnl TYPE ztco_chnl_purch.

  IF cs_acdoca-rcntr IS NOT INITIAL.

    SELECT SINGLE kostl, zzch_kostl
      FROM csks
      WHERE kostl = @cs_acdoca-rcntr
      INTO CORRESPONDING FIELDS OF @ls_csks.

    IF sy-subrc = 0.
      cs_acdoca-zzchannel = ls_csks-zzch_kostl.
    ENDIF.

  ELSEIF cs_acdoca-prctr IS NOT INITIAL.

    SELECT SINGLE kostl, zzch_kostl
      FROM csks
      WHERE prctr = @cs_acdoca-prctr
      INTO CORRESPONDING FIELDS OF @ls_csks.

    IF sy-subrc = 0.
      cs_acdoca-zzchannel = ls_csks-zzch_kostl.
    ENDIF.

  ELSE.

    IF iv_type EQ 'BK' OR iv_type EQ 'RIC_DS' OR iv_type EQ 'COGS_DS' OR iv_type EQ 'CP' OR iv_type EQ 'PO_TP' OR iv_type EQ 'HK_35' OR iv_type EQ 'HK_6' .

      SELECT SINGLE *
      FROM ztco_chnl_purch
      WHERE werks = @cs_acdoca-werks
      INTO CORRESPONDING FIELDS OF @ls_chnl.

      CONCATENATE ls_chnl-zzchannel cs_acdoca-werks INTO cs_acdoca-zzchannel.

    ELSEIF iv_type EQ 'RIC_IC' OR iv_type EQ 'COGS_IC' OR iv_type EQ 'PO_IC'.

      SELECT SINGLE zzchannel
        FROM ztco_channel_ic
        INTO @cs_acdoca-zzchannel
        WHERE bukrs = @cs_acdoca-rbukrs
        AND rassc = @cs_acdoca-rassc.

    ELSEIF iv_type EQ 'RIC'.

      SELECT SINGLE *
        FROM knvv
        WHERE kunnr = @cs_acdoca-werks
        AND vkorg = @cs_acdoca-vkorg
        AND vtweg = @cs_acdoca-vtweg
        AND spart = @cs_acdoca-spart
        INTO @DATA(ls_knvv).

      CONCATENATE ls_knvv-kvgr1 cs_acdoca-werks INTO cs_acdoca-zzchannel.

    ENDIF.
  ENDIF.

ENDFUNCTION.
