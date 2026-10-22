@AbapCatalog.sqlViewName: 'ZCO_DDLS_A921_D'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'a921 extraction'
@Metadata.ignorePropagatedAnnotations: true

define view ZCO_CDS_A921_D
  as select from a921
{
  2          as priority,
  kschl,
  kappl,
  pltyp,
  fsh_season_year,
  fsh_season,
  zz1_model_pci,
  zz1_parte_pci,
  zz1_fpr_pci,
  datbi,
  max(datab) as datab

}
where
      kappl = 'M'
  and kschl = 'ZIC1'
group by
  kschl,
  kappl,
  pltyp,
  fsh_season_year,
  fsh_season,
  zz1_model_pci,
  zz1_parte_pci,
  zz1_fpr_pci,
  datbi
