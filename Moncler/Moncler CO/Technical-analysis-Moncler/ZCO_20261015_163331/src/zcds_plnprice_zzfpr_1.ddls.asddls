@AbapCatalog.sqlViewName: 'ZV_ZZFPR1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Price range for gen article'
define view ZCDS_PLNPRICE_ZZFPR_1
  as select distinct from mara as sku
{
  key sku.satnr,
 count( distinct sku.matnr ) as zzfpr_not_1
    

}
where sku.zzfpr <> '01'
group by sku.satnr
