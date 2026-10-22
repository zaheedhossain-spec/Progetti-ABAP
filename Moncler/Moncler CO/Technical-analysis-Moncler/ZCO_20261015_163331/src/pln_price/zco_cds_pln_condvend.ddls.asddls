@AbapCatalog.sqlViewName: 'ZCO_DDLS_PLNCNDV'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ztmd_cond_vend for Planned Price'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_PLN_CONDVEND
  as select distinct from ztmd_cond_vend as zcond
{
  key zzsocsped,
      //    key zzcustord,
  key fsh_season_year,
  key fsh_season,
  key zzeleline,
  key zzsaletype,

      zcond.zzcustbill,
      zcond.pltyp
}
