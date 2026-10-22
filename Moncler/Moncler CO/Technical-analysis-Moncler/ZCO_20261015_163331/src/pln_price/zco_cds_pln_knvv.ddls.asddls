@AbapCatalog.sqlViewName: 'ZCO_DDLS_KNVV'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ztmd_cond_vend for Planned Price'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_PLN_knvv
  as select distinct from knvv as knvv
{
  key kunnr,
  key vkorg,
  key vtweg,
  key spart,
  
  pltyp,
  waers

}
