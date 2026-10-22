*&---------------------------------------------------------------------*
*& Include          ZXKKEU11
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------
*&---------------------------Copa dimensions---------------------
*&---------------------------------------------------------------

TYPES: BEGIN OF ty_copa,
         matnr                   TYPE matnr,
         subchannel2             TYPE zz1_zz1_subchn2_mse,
         fkart                   TYPE fkart,
         zz1_prodseasonyear_mse  TYPE zz1_prodseasonyear,
         zz1_prodseasonality_mse TYPE zz1_prodseasonality,
         zz1_org_s_y_prod_mse    TYPE zz1_org_s_y_prod,
         zz1_permanent_mse       TYPE zz1_permanent,
         zz1_item_status_mse     TYPE zz1_item_status,
         zz1_pln_seas_mse        TYPE zz1_pln_seas,
         zz1_zz1_subchn1_mse_mse TYPE zz1_zz1_subchn1_mse,
         zz1_channel_mse         TYPE zz1_channel,
         zz1_mc_subchannel_mse   TYPE zz1_mc_subchannel,
         zz1_sub_channel_mse     TYPE zz1_sub_channel,
         zz1_selling_sea_mse     TYPE zz1_selling_sea,
       END OF ty_copa.

DATA: BEGIN OF in_copa_item OCCURS 0.
        INCLUDE STRUCTURE ce0mgca.
DATA: END OF in_copa_item.

DATA: BEGIN OF out_copa_item OCCURS 0.
        INCLUDE STRUCTURE ce0mgca.
DATA: END OF out_copa_item.

DATA: lv_matnr       TYPE matnr,
      lv_subchannel2 TYPE zz1_zz1_subchn2_mse,
      lv_vkorg       TYPE vkorg,
      lv_vtweg       TYPE vtweg,
      lv_spart       TYPE spart,
      lv_fkart       TYPE fkart,
      ls_copa        TYPE ty_copa.

STATICS st_copa TYPE TABLE OF ty_copa.

in_copa_item = i_copa_item.
out_copa_item = in_copa_item.

FREE lv_matnr.
FREE lv_subchannel2.
FREE lv_fkart.

lv_matnr = in_copa_item-artnr.
lv_subchannel2 = in_copa_item-zz1_zz1_subchn2_mse_mse.
lv_fkart = in_copa_item-fkart.

READ TABLE st_copa ASSIGNING FIELD-SYMBOL(<fs_copa>) WITH KEY matnr       = lv_matnr
                                                              subchannel2 = lv_subchannel2
                                                              fkart       = lv_fkart.
IF sy-subrc EQ 0.
  MOVE <fs_copa>-zz1_prodseasonyear_mse  TO out_copa_item-zz1_prodseasonyear_mse.
  MOVE <fs_copa>-zz1_prodseasonality_mse TO out_copa_item-zz1_prodseasonality_mse.
  MOVE <fs_copa>-zz1_org_s_y_prod_mse    TO out_copa_item-zz1_org_s_y_prod_mse.
  MOVE <fs_copa>-zz1_org_s_y_prod_mse(2) TO out_copa_item-zz1_org_seas_prod_mse.
  MOVE <fs_copa>-zz1_permanent_mse       TO out_copa_item-zz1_permanent_mse.
  MOVE <fs_copa>-zz1_item_status_mse     TO out_copa_item-zz1_item_status_mse.
  MOVE <fs_copa>-zz1_pln_seas_mse        TO out_copa_item-zz1_pln_seas_mse.
  MOVE <fs_copa>-zz1_zz1_subchn1_mse_mse TO out_copa_item-zz1_zz1_subchn1_mse_mse.
  MOVE <fs_copa>-zz1_channel_mse         TO out_copa_item-zz1_channel_mse.
  MOVE <fs_copa>-zz1_mc_subchannel_mse   TO out_copa_item-zz1_mc_subchannel_mse.
  MOVE <fs_copa>-zz1_sub_channel_mse     TO out_copa_item-zz1_sub_channel_mse.
  MOVE <fs_copa>-zz1_selling_sea_mse     TO out_copa_item-zz1_selling_sea_mse.

ELSE.

  ls_copa-matnr       = lv_matnr.
  ls_copa-subchannel2 = lv_subchannel2.
  ls_copa-fkart       = lv_fkart.

  SPLIT lv_matnr AT '_' INTO DATA(lv_modello) DATA(lv_parte) DATA(lv_colore) DATA(lv_taglia).
*&--------------------------- zz1_prodseasonyear_mse // zz1_prodseasonality_mse ---------------------

  SELECT SINGLE ztmd_marafg1~matnr, ztmd_marafg1~zzproyear, ztmd_marafg1~zzenasea, ztmd_origseasmap~zz1_product_season_mse
  FROM ztmd_marafg1
  INNER JOIN ztmd_origseasmap
  ON ztmd_origseasmap~fsh_season = ztmd_marafg1~zzenasea
  AND ztmd_origseasmap~fsh_season_year = ztmd_marafg1~zzproyear
  WHERE ztmd_marafg1~matnr = @lv_matnr
  INTO @DATA(ls_pr_seas).

  IF sy-subrc = 0.
    IF ls_pr_seas-zzproyear IS NOT INITIAL.
      MOVE ls_pr_seas-zz1_product_season_mse TO out_copa_item-zz1_prodseasonyear_mse.
    ELSE.
      SELECT SINGLE ztmd_marafg1~matnr, ztmd_marafg1~zzproyear, ztmd_marafg1~zzenasea, ztmd_origseasmap~zz1_product_season_mse
       FROM ztmd_marafg1
       INNER JOIN ztmd_origseasmap
       ON ztmd_origseasmap~fsh_season = ztmd_marafg1~zzenasea
       WHERE ztmd_marafg1~matnr = @lv_matnr
       INTO @ls_pr_seas.
    ENDIF.

    MOVE ls_pr_seas-zz1_product_season_mse(2) TO out_copa_item-zz1_prodseasonality_mse.
  ENDIF.

*&--------------------------- zz1_org_seas_prod_mse // zz1_org_s_y_prod_mse ---------------------

  CONCATENATE lv_modello lv_parte lv_colore INTO lv_matnr SEPARATED BY '_'.

  DATA(lv_len_modello) = strlen( lv_modello ).
  IF lv_len_modello > 15.
    lv_modello = lv_modello(15).
  ENDIF.

  DATA(lv_len_parte) = strlen( lv_parte ).
  IF lv_len_parte > 15.
    lv_parte = lv_parte(15).
  ENDIF..

  DATA(lv_len_colore) = strlen( lv_colore ).
  IF lv_len_colore > 15.
    lv_colore = lv_colore(5).
  ENDIF.

  SELECT SINGLE fsh_seasons_mat~matnr, fsh_seasons_mat~fsh_season, fsh_seasons_mat~fsh_season_year, ztmd_origseasmap~zz1_product_season_mse
    FROM fsh_seasons_mat
    INNER JOIN ztmd_origseasmap
    ON ztmd_origseasmap~fsh_season = fsh_seasons_mat~fsh_season
    AND ztmd_origseasmap~fsh_season_year = fsh_seasons_mat~fsh_season_year
    WHERE fsh_seasons_mat~matnr = @lv_matnr
    INTO @DATA(ls_or_seas).

  IF sy-subrc = 0.
    MOVE ls_or_seas-zz1_product_season_mse TO out_copa_item-zz1_org_s_y_prod_mse.
    MOVE ls_or_seas-zz1_product_season_mse(2) TO out_copa_item-zz1_org_seas_prod_mse.
  ENDIF.

*&--------------------------- ZZ1_PERMANENT_MSE ---------------------

  SELECT SINGLE *
    FROM ztmd_poliogg
    INTO @DATA(ls_poliogg)
    WHERE zzmodel = @lv_modello
    AND zzparte = @lv_parte
    AND zzcodcolor = @lv_colore
    AND zzpoltype = '7'.

  SELECT SINGLE *
    FROM ztmd_perman_map
    INTO @DATA(ls_perm_txt)
    WHERE zzpermanent = @ls_poliogg-zzpermanent.

  out_copa_item-zz1_permanent_mse = ls_perm_txt-zzpermanent_copa.

*&--------------------------- ZZ1_ITEM_STATUS_MSE ---------------------
  DATA: lv_curr_fy TYPE gjahr,
        lv_next_fy TYPE gjahr.

*  DATA:
*    lt_params_is TYPE TABLE OF ztco_copa_params,
*    ls_params_is TYPE ztco_copa_params.
*
*  SELECT field_name, field_value
*    FROM ztco_copa_params
*    WHERE field_name LIKE 'ITEM_STATUS_%'
*    INTO CORRESPONDING FIELDS OF TABLE @lt_params_is.

  SELECT name, low
    FROM tvarvc
      WHERE name LIKE 'ITEM_STATUS_%'
        INTO TABLE @DATA(lt_params_is).

  lv_curr_fy = sy-datum(4).
  lv_next_fy = lv_curr_fy + 1.

  IF ls_poliogg IS INITIAL.
    CLEAR out_copa_item-zz1_item_status_mse.

  ELSEIF ls_poliogg-zzpermanent = 'X'.
*    CLEAR: lt_params_is.
    READ TABLE lt_params_is ASSIGNING FIELD-SYMBOL(<fs_params_is>) WITH KEY name = 'ITEM_STATUS_P'.
    IF sy-subrc EQ 0.
      out_copa_item-zz1_item_status_mse  = <fs_params_is>-low.
    ENDIF.

  ELSEIF ls_poliogg-zzcarryover = 1.
*    CLEAR: ls_params_is.
    READ TABLE lt_params_is ASSIGNING <fs_params_is> WITH KEY name = 'ITEM_STATUS_CO'.
    IF sy-subrc EQ 0.
      out_copa_item-zz1_item_status_mse  = <fs_params_is>-low.
    ENDIF.

  ELSEIF out_copa_item-zz1_org_seas_prod_mse = 'FW' AND ls_poliogg-zzlycarryover = lv_curr_fy.
*    CLEAR: ls_params_is.
    READ TABLE lt_params_is ASSIGNING <fs_params_is> WITH KEY name = 'ITEM_STATUS_CO'.
    IF sy-subrc EQ 0.
      out_copa_item-zz1_item_status_mse  = <fs_params_is>-low.
    ENDIF.

  ELSEIF out_copa_item-zz1_org_seas_prod_mse = 'SS' AND ls_poliogg-zzlycarryover = lv_next_fy.
*    CLEAR: ls_params_is.
    READ TABLE lt_params_is ASSIGNING <fs_params_is> WITH KEY name = 'ITEM_STATUS_CO'.
    IF sy-subrc EQ 0.
      out_copa_item-zz1_item_status_mse  = <fs_params_is>-low.
    ENDIF.

  ELSEIF ls_poliogg-zzpermanent IS INITIAL AND ls_poliogg-zzcarryover IS INITIAL AND ls_poliogg-zzlycarryover IS NOT INITIAL AND ls_poliogg-zzlycarryover <> ''.
*    CLEAR: ls_params_is.
    READ TABLE lt_params_is ASSIGNING <fs_params_is> WITH KEY name = 'ITEM_STATUS_CO'.
    IF sy-subrc EQ 0.
      out_copa_item-zz1_item_status_mse  = <fs_params_is>-low.
    ENDIF.

  ELSEIF ls_poliogg-zzcarryover = 4.
*    CLEAR: ls_params_is.
    READ TABLE lt_params_is ASSIGNING <fs_params_is> WITH KEY name = 'ITEM_STATUS_SV'.
    IF sy-subrc EQ 0.
      out_copa_item-zz1_item_status_mse  = <fs_params_is>-low.
    ENDIF.

  ELSE.
*    CLEAR: ls_params_is.
    READ TABLE lt_params_is ASSIGNING <fs_params_is> WITH KEY name = 'ITEM_STATUS_N'.
    IF sy-subrc EQ 0.
      out_copa_item-zz1_item_status_mse  = <fs_params_is>-low.
    ENDIF.
  ENDIF.

*&--------------------------- ZZ1_PLN_SEAS_MSE ---------------------

  CONCATENATE lv_modello lv_parte lv_colore INTO lv_matnr SEPARATED BY '_'.


  SELECT SINGLE fsh_seasons_mat~matnr, fsh_seasons_mat~fsh_season, fsh_seasons_mat~fsh_season_year
    FROM fsh_seasons_mat
    WHERE fsh_seasons_mat~matnr = @lv_matnr
    INTO @DATA(ls_pl_seas).

  IF out_copa_item-zz1_permanent_mse = 0 AND ls_poliogg IS NOT INITIAL.
    out_copa_item-zz1_pln_seas_mse  = ls_pl_seas-fsh_season_year.

  ENDIF.

*&--------------------------- ZZ1_ZZ1_SUBCHN2_MSE_MSE // ZZ1_ZZ1_SUBCHN1_MSE_MSE  // ZZ1_CHANNEL_MSE // ZZ1_SUB_CHANNEL_MSE  // ZZ1_MC_SUBCHANNEL_MSE ---------------------

*  IF lv_fkart IS NOT INITIAL.

  DATA: ls_tvfk         TYPE tvfk,
        ls_glacc_by_dty TYPE zfi_glacc_by_dty,
        ls_channel_map  TYPE ztmd_channel_map.
*    DATA:
*      lt_params_si TYPE TABLE OF ztco_copa_params,
*      ls_params_si TYPE ztco_copa_params.

*    SELECT SINGLE fkart, blart
*      FROM tvfk
*      WHERE fkart = @lv_fkart
*      INTO CORRESPONDING FIELDS OF @ls_tvfk.
*
*    SELECT SINGLE *
*      FROM zfi_glacc_by_dty
*      WHERE blart = @ls_tvfk-blart
*      INTO CORRESPONDING FIELDS OF @ls_glacc_by_dty.
*
** ------- AUTOFATTURE ----------------------
*    IF sy-subrc = 0.

*      SELECT field_name, field_value
*        FROM ztco_copa_params
*        WHERE field_name LIKE 'SELF_INVOICE_%'
*        INTO CORRESPONDING FIELDS OF TABLE @lt_params_si.

*      SELECT name, low
*        FROM tvarvc
*          WHERE name LIKE 'SELF_INVOICE_%'
*            INTO TABLE @DATA(lt_params_si).
*
*      IF sy-subrc = 0.
*
**        CLEAR: ls_params_si.
*        READ TABLE lt_params_si ASSIGNING FIELD-SYMBOL(<fs_params_si>) WITH KEY name = 'SELF_INVOICE_CODE'.
*        IF sy-subrc EQ 0.
*          out_copa_item-zz1_zz1_subchn1_mse_mse  = <fs_params_si>-low.
*          out_copa_item-zz1_channel_mse = <fs_params_si>-low.
*          out_copa_item-zz1_mc_subchannel_mse = <fs_params_si>-low.
*        ENDIF.
*
**        CLEAR: ls_params_si.
*        READ TABLE lt_params_si ASSIGNING <fs_params_si> WITH KEY name = 'SELF_INVOICE_VALUE'.
*        IF sy-subrc EQ 0.
*          out_copa_item-zz1_sub_channel_mse = <fs_params_si>-low.
*        ENDIF.
*
*      ELSE.
*
*    SELECT SINGLE *
*    FROM ztmd_channel_map
*    WHERE zz1_zz1_subchn2_mse_mse = @lv_subchannel2
*    INTO @ls_channel_map.
*
*    out_copa_item-zz1_zz1_subchn1_mse_mse  = ls_channel_map-zz1_zz1_subchn1_mse_mse.
*    out_copa_item-zz1_channel_mse = ls_channel_map-zz1_channel_mse.
*    out_copa_item-zz1_sub_channel_mse = ls_channel_map-zz1_sub_channel_mse.
*    out_copa_item-zz1_mc_subchannel_mse = ls_channel_map-zz1_mc_subchannel_mse.
*
*      ENDIF.
*
*  ELSE.

  SELECT SINGLE *
    FROM ztmd_channel_map
    WHERE zz1_zz1_subchn2_mse_mse = @lv_subchannel2
    INTO @ls_channel_map.

  out_copa_item-zz1_zz1_subchn1_mse_mse  = ls_channel_map-zz1_zz1_subchn1_mse_mse.
  out_copa_item-zz1_channel_mse = ls_channel_map-zz1_channel_mse.
  out_copa_item-zz1_sub_channel_mse = ls_channel_map-zz1_sub_channel_mse.
  out_copa_item-zz1_mc_subchannel_mse = ls_channel_map-zz1_mc_subchannel_mse.


*    ENDIF.
*  ENDIF.
*&------------------------------- ZZ1_SELLING_SEA_MSE ----------------------------------------

  CONCATENATE lv_modello lv_parte lv_colore INTO lv_matnr SEPARATED BY '_'.

  SELECT SINGLE ztco_sell_sea~start_date, ztco_sell_sea~end_date, ztco_sell_sea~zzseason_copa
    FROM ztco_sell_sea
    WHERE ztco_sell_sea~start_date <= @i_derivation_date
    AND ztco_sell_sea~end_date >= @i_derivation_date
    AND ztco_sell_sea~zzenasea = @ls_pl_seas-fsh_season
*  AND ztco_sell_sea~z_year_selling_season = @ls_pl_seas-fsh_season_year
    INTO @DATA(ls_sell_seas).

  out_copa_item-zz1_selling_sea_mse = ls_sell_seas-zzseason_copa.

  MOVE-CORRESPONDING out_copa_item TO ls_copa.
  APPEND ls_copa TO st_copa.

ENDIF.
*&-----------------------------------------------------------------------------------------------
e_copa_item = out_copa_item.

e_exit_is_active = 'X'.
