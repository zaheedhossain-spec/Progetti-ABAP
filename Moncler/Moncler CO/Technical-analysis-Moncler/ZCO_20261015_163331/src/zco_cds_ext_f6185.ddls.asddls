extend view entity C_StockOnIntervalBoundaries with
association to fsh_seasons_mat as seas    on seas.matnr = $projection.Material
association to ztmd_marafg1    as marafg1 on marafg1.matnr = $projection.Material
{
  @UI.lineItem: [{ position: 90, importance: #HIGH}]
  seas.fsh_season,

  @UI.lineItem: [{ position: 95, importance: #HIGH}]
  marafg1.zzenasea

}
