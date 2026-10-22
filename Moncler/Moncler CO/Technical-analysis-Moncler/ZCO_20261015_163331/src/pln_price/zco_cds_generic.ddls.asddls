@AbapCatalog.sqlViewName: 'ZCO_DDLS_PLNGEN'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cds View for Generic Extraction'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_GENERIC
  as select distinct from ZCO_CDS_PLN_MARA
{
  key satnr,
  key bukrs,
  key bwkey,
  key fsh_season_year,
  key season


}
where
  attyp = '02'
