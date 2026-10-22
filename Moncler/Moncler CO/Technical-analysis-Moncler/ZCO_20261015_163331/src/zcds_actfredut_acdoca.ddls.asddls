@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_AC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Extraction from ACDOCA'
define view ZCDS_ACTFREDUT_ACDOCA
  with parameters
    p_ryear : gjahr,
    p_poper : poper
  as select from acdoca
{
  rbukrs,
  werks,
  ryear,
  poper,
  matnr,
  paobjnr,
  kunnr,
  rcntr,
  prctr,
  rhcur,
  vkorg,
  vtweg,
  spart,
  land1,
  kunre,
  kunwe,
  zz1_elementary_line_mse,
  zz1_prodseasonyear_mse,
  zz1_mcarea_mse,
  zz1_ship_to_country_mse,
  zz1_macro_line_mse,
  zz1_market_mse,
  zz1_rsub_class_mse,
  zz1_group_line_mse,
  zz1_retail_class_mse,
  zz1_region_mse,
  zz1_zz1_subchn1_mse_mse,
  zz1_merch_col_mse,
  zz1_material_group_mse,
  zz1_channel_mse,
  zz1_prodseasonality_mse,
  zz1_gender_mse,
  zz1_brand_mse,
  zz1_zz1_subchn2_mse_mse,
  zzline,
  zzchannel,
  zzseason,
  zzsalestyp,
  zzmarket,
  zzbrand,
  budat,
  '          '                            as racct,
  cast( '0000000000' as abap.numc( 10 ) ) as zcount,
  cast( 0 as abap.curr( 23, 2 ) )         as hsl,
  sum( co_megbtr )                        as co_megbtr
}
where
      ryear  = :p_ryear
  and poper  = :p_poper
//  and bttype = 'RMWL'
  and bttype <> 'TBCS'
  and racct  = 'Z7650701'
  and rldnr  = '0L'
group by
  rbukrs,
  werks,
  ryear,
  poper,
  matnr,
  paobjnr,
  kunnr,
  rcntr,
  prctr,
  rhcur,
  vkorg,
  vtweg,
  spart,
  land1,
  kunre,
  kunwe,
  zz1_elementary_line_mse,
  zz1_prodseasonyear_mse,
  zz1_mcarea_mse,
  zz1_ship_to_country_mse,
  zz1_macro_line_mse,
  zz1_market_mse,
  zz1_rsub_class_mse,
  zz1_group_line_mse,
  zz1_retail_class_mse,
  zz1_region_mse,
  zz1_zz1_subchn1_mse_mse,
  zz1_merch_col_mse,
  zz1_material_group_mse,
  zz1_channel_mse,
  zz1_prodseasonality_mse,
  zz1_gender_mse,
  zz1_brand_mse,
  zz1_zz1_subchn2_mse_mse,
  zzline,
  zzchannel,
  zzseason,
  zzsalestyp,
  zzmarket,
  zzbrand,
  budat,
  racct
