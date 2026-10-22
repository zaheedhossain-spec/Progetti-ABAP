@AbapCatalog.sqlViewName: 'ZV_COPA_DIM'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Copa custom fields mapping'
@Metadata.ignorePropagatedAnnotations: true
define view zcd_copa_dimensions
  as select from    mara
    left outer join ztmd_brandmap    as zbrand     on zbrand.brand_id = mara.brand_id
    left outer join fsh_seasons_mat  as seas_mat   on seas_mat.matnr = mara.matnr
    left outer join ztmd_seasonmap   as seas_map   on seas_map.fsh_season = seas_mat.fsh_season
    left outer join ztmd_origseasmap as orseas_map on orseas_map.fsh_season = concat( seas_mat.fsh_season, seas_mat.fsh_season_year )
{
  key mara.matnr,
      zbrand.brand_id,
      zbrand.zz1_brand_mse,
      seas_mat.fsh_season,
      seas_mat.fsh_season_year,
      seas_map.zz1_product_season_mse,
      concat( seas_mat.fsh_season, seas_mat.fsh_season_year ) as origin_season_key,
      // Qui puoi anche estrarre direttamente la Season COPA dell’origine
      orseas_map.zz1_product_season_mse                       as orig_season_copa
}
