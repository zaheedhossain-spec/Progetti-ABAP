@AbapCatalog.sqlViewName: 'ZCO_DDLS_PRIO'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'a920 u a921'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_pln_priority

  as select from ZCO_CDS_a920u921

{
  min( priority ) as priority,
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
  datab,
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
  datab,
  knumh

