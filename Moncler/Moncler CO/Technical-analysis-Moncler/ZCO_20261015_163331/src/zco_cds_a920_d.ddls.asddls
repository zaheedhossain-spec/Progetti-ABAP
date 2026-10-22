@AbapCatalog.sqlViewName: 'ZCO_DDLS_A920_D'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'a920 extraction'
@Metadata.ignorePropagatedAnnotations: true

define view ZCO_CDS_A920_D

  as select from a920
{
  1          as priority,
  kschl,
  kappl,
  pltyp,
  fsh_season_year,
  fsh_season,
  zz1_model_pci,
  zz1_parte_pci,
  zz1_color_pci,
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
  zz1_color_pci,
  zz1_fpr_pci,
  datbi
