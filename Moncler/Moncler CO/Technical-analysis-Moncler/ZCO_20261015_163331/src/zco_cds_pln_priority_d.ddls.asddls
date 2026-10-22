@AbapCatalog.sqlViewName: 'ZCO_DDLS_PRIO_D'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'a920 u a921'
@Metadata.ignorePropagatedAnnotations: true

define view ZCO_CDS_PLN_PRIORITY_D

  as select from ZCO_CDS_pln_priority

{
//  min( priority ) as priority,
  max( datab ) as datab,
  kschl,
  kappl,
  pltyp,
  fsh_season_year,
  fsh_season,
  zz1_model_pci,
  zz1_parte_pci,
  zz1_fpr_pci,
  zz1_color_pci,
  datbi,
  knumh
}
group by
  kschl,
  kappl,
  pltyp,
  fsh_season_year,
  fsh_season,
  zz1_model_pci,
  zz1_parte_pci,
  zz1_fpr_pci,
  zz1_color_pci,
  datbi,
  knumh
