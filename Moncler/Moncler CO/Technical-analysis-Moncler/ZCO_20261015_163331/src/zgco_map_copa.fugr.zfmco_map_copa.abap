FUNCTION zfmco_map_copa.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"----------------------------------------------------------------------


  DATA: lv_type     TYPE char2,
        lv_set_name LIKE rgsbs-setnr,
        lv_from     TYPE setvalmin,
        ls_req      TYPE zgl_req_dim.

*  STEP 1: le derivazioni sono effettuate tramite questa procedura solo per i conti con company censita nel set

  lv_set_name = '0000ZCO_PLANT_TAB'.
  lv_from = cs_acdoca-pbukrs.

  CALL FUNCTION 'G_SET_SEARCH_FOR_INTERVAL'
    EXPORTING
      set              = lv_set_name
      from             = lv_from
    EXCEPTIONS
      value_not_found  = 1
      set_not_found    = 2
      conversion_error = 3
      wrong_settype    = 4
      wrong_interval   = 5
      OTHERS           = 6.

*  CHECK sy-subrc = 0.


*   -------------------- CONTI PO ----------------------------------------------------

  lv_set_name = '0000ZCO_PURCH_TAB'.
  lv_from = cs_acdoca-racct.
*** verifico se il conto sia compreso nel set
  CALL FUNCTION 'G_SET_SEARCH_FOR_INTERVAL'
    EXPORTING
      set              = lv_set_name
      from             = lv_from
    EXCEPTIONS
      value_not_found  = 1
      set_not_found    = 2
      conversion_error = 3
      wrong_settype    = 4
      wrong_interval   = 5
      OTHERS           = 6.

  IF sy-subrc = 0.
    lv_type = 'PO'.
  ENDIF.


*   -------------------- CONTI COGS ----------------------------------------------------

  lv_set_name = '0000ZCO_COGS_TAB'.
  lv_from = cs_acdoca-racct.
*** verifico se il conto sia compreso nel set
  CALL FUNCTION 'G_SET_SEARCH_FOR_INTERVAL'
    EXPORTING
      set              = lv_set_name
      from             = lv_from
    EXCEPTIONS
      value_not_found  = 1
      set_not_found    = 2
      conversion_error = 3
      wrong_settype    = 4
      wrong_interval   = 5
      OTHERS           = 6.

  IF sy-subrc EQ 0.
    lv_type = 'CG'.
  ENDIF.


*   -------------------- CONTI PL / BS ----------------------------------------------------

  SELECT SINGLE ska1~saknr, ska1~xbilk ", req~*
  FROM ska1
*  INNER JOIN zgl_req_dim AS req ON ska1~saknr BETWEEN req~hkont_low AND
*                                                      req~hkont_high
  WHERE ska1~saknr = @cs_acdoca-racct
  INTO @DATA(ls_ska1_pl).


  SELECT SINGLE *
    FROM  zgl_req_dim
    WHERE hkont_low <= @ls_ska1_pl-saknr
    AND hkont_high >= @ls_ska1_pl-saknr
    AND bukrs = @cs_acdoca-rbukrs
    INTO @ls_req.

  IF sy-subrc <> 0.
    SELECT SINGLE *
        FROM  zgl_req_dim
        WHERE hkont_low <= @ls_ska1_pl-saknr
        AND hkont_high >= @ls_ska1_pl-saknr
        INTO @ls_req.
  ENDIF.

*  DATA: ls_def_dim TYPE zgl_def_dim.
*
*  SELECT SINGLE *
*    FROM zgl_def_dim
*    WHERE bukrs = @cs_acdoca-rbukrs
*    AND hkont_low <= @cs_acdoca-racct
*    AND hkont_high >= @cs_acdoca-racct
*    INTO CORRESPONDING FIELDS OF @ls_def_dim.
*
*  IF sy-subrc <> 0.
*
*    SELECT SINGLE *
*      FROM zgl_def_dim
*      WHERE hkont_low <= @cs_acdoca-racct
*      AND hkont_high >= @cs_acdoca-racct
*      INTO CORRESPONDING FIELDS OF @ls_def_dim.
*
*  ENDIF.


  SELECT SINGLE racct
    FROM zco_recacc_tab
    INTO @DATA(lv_revacc)
    WHERE racct = @cs_acdoca-racct.


  IF lv_type IS NOT INITIAL.
  ELSEIF cs_acdoca-racct(1) <> 'Z' AND ls_ska1_pl-xbilk = '' AND lv_revacc IS NOT INITIAL. " AND cs_acdoca-bttype = 'RMWL' . "PL
    lv_type = 'PL'.
  ELSEIF cs_acdoca-racct(1) <> 'Z' AND ls_ska1_pl-xbilk = 'X'.                                                                                    "BS
    lv_type = 'BS'.
  ENDIF.

  CHECK lv_type IS NOT INITIAL.


*    --------------------------------------------------------------------------------------
*    ------------------------- INIZIO DERIVAZIONI -----------------------------------------
*    --------------------------------------------------------------------------------------


*    -------------------------------   ZZBRAND    -----------------------------------------
  IF ls_req-zzbrand IS NOT INITIAL.
    SELECT SINGLE matnr, zbrand~brand_id, zbrand~zz1_brand_mse
      FROM mara
      INNER JOIN ztmd_brandmap AS zbrand ON zbrand~brand_id = mara~brand_id
      INTO @DATA(ls_brand)
      WHERE matnr = @cs_acdoca-matnr.

    IF sy-subrc = 0.
      MOVE ls_brand-zz1_brand_mse TO cs_acdoca-zzbrand.
    ENDIF.
  ENDIF.


*    -------------------------------   ZZSEASON    -----------------------------------------
  IF ls_req-zzseason IS NOT INITIAL.
*        IF cs_acdoca-racct IN r_racct.
    SELECT SINGLE *
      FROM ztco_sell_sea
      WHERE start_date <= @cs_acdoca-budat
      AND end_date >= @cs_acdoca-budat
      INTO @DATA(ls_season).

    IF sy-subrc = 0.
      MOVE ls_season-zzseason_cb TO cs_acdoca-zzseason.
    ENDIF.
*        ENDIF.
  ENDIF.



*    -------------------------------   ZZMARKET && ZZSALESTYP   ------------------------------

  SELECT SINGLE kunnr, land1, katr3
    FROM kna1
    WHERE kunnr = @cs_acdoca-werks
    INTO @DATA(ls_salestyp).

  IF sy-subrc = 0.

    IF ls_req-zzmarket IS NOT INITIAL.
      IF ( lv_type = 'PL' OR lv_type = 'CG' OR lv_type = 'PO' ) OR ( lv_type = 'BS' AND cs_acdoca-racct(1) = 1 ).
        MOVE ls_salestyp-land1 TO cs_acdoca-zzmarket.
      ENDIF.
    ENDIF.

    IF ls_req-zzsalestyp IS NOT INITIAL.
      MOVE ls_salestyp-katr3 TO cs_acdoca-zzsalestyp.
    ENDIF.

  ENDIF.

*    -------------------------------   ZZLINE    -----------------------------------------
  IF ls_req-zzline IS NOT INITIAL.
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

*      IF sy-subrc <> 0.
*        CLEAR cs_acdoca-zzline.
*      ENDIF.

    ENDIF.
  ENDIF.


*    -------------------------------   ZZCHANNEL    -----------------------------------------

  IF ls_req-zzchannel IS NOT INITIAL.

    DATA: lv_subchannel1 TYPE char3,
          lv_subchannel2 TYPE char4,
          ls_knvv        TYPE knvv.

    SELECT SINGLE *
      FROM knvv
      WHERE kunnr = @cs_acdoca-werks
      AND vkorg = @cs_acdoca-vkorg
      AND vtweg = @cs_acdoca-vtweg
      AND spart = @cs_acdoca-spart
      INTO @ls_knvv.

    IF sy-subrc = 0.
      lv_subchannel1 = ls_knvv-kvgr1.
    ENDIF.

    IF lv_type = 'PO'.        " da rivedere per ordini 3 parti

*      nuova logica per i po da implementare:


      CLEAR ls_knvv.
      SELECT SINGLE likp~vbeln, likp~kunnr, likp~vkorg, likp~werks, lips~vtweg, lips~spart
        FROM likp
        INNER JOIN lips ON lips~vbeln = likp~vbeln
        WHERE likp~vbeln = @cs_acdoca-awref
        INTO @DATA(ls_likp).

      SELECT SINGLE *
        FROM knvv
        WHERE kunnr = @cs_acdoca-werks
        AND vkorg = @ls_likp-vkorg
        AND vtweg = @ls_likp-vtweg
        AND spart = @ls_likp-spart
        INTO @ls_knvv.

      IF sy-subrc = 0.
        lv_subchannel1 = ls_knvv-kvgr1.
      ENDIF.


      CASE ls_likp-vtweg.
        WHEN 'DE' OR 'DO' OR 'DR'.
          lv_set_name = '0000ZCO_SHOP_TYP_TAB'.
          lv_from = ls_salestyp-katr3.
          CALL FUNCTION 'G_SET_SEARCH_FOR_INTERVAL'
            EXPORTING
              set              = lv_set_name
              from             = lv_from
            EXCEPTIONS
              value_not_found  = 1
              set_not_found    = 2
              conversion_error = 3
              wrong_settype    = 4
              wrong_interval   = 5
              OTHERS           = 6.

          IF sy-subrc = 0.
            lv_subchannel2 = cs_acdoca-werks.
          ENDIF.
        WHEN 'IC'.
          lv_subchannel2 = ls_likp-kunnr.
        WHEN 'WH'.
          IF cs_acdoca-rbukrs = 'C001'.
            lv_subchannel2 = 'ZZZZ'.
          ELSE.
            lv_subchannel2 = '7000'.
          ENDIF.
        WHEN OTHERS.
      ENDCASE.

      IF lv_subchannel2 IS INITIAL.
        lv_subchannel2 = cs_acdoca-awref(4).
      ENDIF.
    ENDIF.

    lv_set_name = '0000ZCO_DC_TYPE'.
    lv_from = cs_acdoca-blart.

    CALL FUNCTION 'G_SET_SEARCH_FOR_INTERVAL'
      EXPORTING
        set              = lv_set_name
        from             = lv_from
      EXCEPTIONS
        value_not_found  = 1
        set_not_found    = 2
        conversion_error = 3
        wrong_settype    = 4
        wrong_interval   = 5
        OTHERS           = 6.

    IF sy-subrc = 0.
      lv_subchannel2 = cs_acdoca-werks.

    ELSEIF cs_acdoca-awtyp = 'VBRK'.

      SELECT SINGLE likp~vbeln, likp~kunnr, lips~vgbel
        FROM likp
        INNER JOIN lips ON lips~vbeln = likp~vbeln
        WHERE lips~vgbel = @cs_acdoca-ebeln
        AND likp~vkorg = @cs_acdoca-vkorg
        INTO @DATA(ls_lips).

      IF sy-subrc = 0.
        lv_subchannel2 = ls_lips-kunnr.
      ENDIF.


    ENDIF.

    CONCATENATE lv_subchannel1 lv_subchannel2 INTO cs_acdoca-zzchannel.

  ENDIF.


ENDFUNCTION.
