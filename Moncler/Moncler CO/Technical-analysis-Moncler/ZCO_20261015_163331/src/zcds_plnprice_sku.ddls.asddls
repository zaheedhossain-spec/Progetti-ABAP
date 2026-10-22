@AbapCatalog.sqlViewName: 'ZV_PLNPRICE_SKU'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of listed material/plant combination'
define view ZCDS_PLNPRICE_SKU
  as select distinct from mara as a
    inner join            marc as c on a.matnr = c.matnr
{
  key a.satnr,
  key c.matnr,
  key c.werks
}
