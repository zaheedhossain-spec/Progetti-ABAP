@AbapCatalog.sqlViewName: 'ZCO_DDLS_A920'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'a920 extraction'
@Metadata.ignorePropagatedAnnotations: true

define view zco_cds_a920_ext

  as select from a920
    inner join   ZCO_CDS_A920_D on  ZCO_CDS_A920_D.kschl           = a920.kschl
                                and ZCO_CDS_A920_D.kappl           = a920.kappl
                                and ZCO_CDS_A920_D.pltyp           = a920.pltyp
                                and ZCO_CDS_A920_D.fsh_season_year = a920.fsh_season_year
                                and ZCO_CDS_A920_D.fsh_season      = a920.fsh_season
                                and ZCO_CDS_A920_D.zz1_model_pci   = a920.zz1_model_pci
                                and ZCO_CDS_A920_D.zz1_parte_pci   = a920.zz1_parte_pci
                                and ZCO_CDS_A920_D.zz1_color_pci   = a920.zz1_color_pci
                                and ZCO_CDS_A920_D.zz1_fpr_pci     = a920.zz1_fpr_pci
                                and ZCO_CDS_A920_D.datbi           = a920.datbi
                                and ZCO_CDS_A920_D.datab           = a920.datab
{
  1 as priority,
  a920.kschl,
  a920.kappl,
  a920.pltyp,
  a920.fsh_season_year,
  a920.fsh_season,
  a920.zz1_model_pci,
  a920.zz1_parte_pci,
  a920.zz1_color_pci,
  a920.zz1_fpr_pci,
  a920.datbi,
  a920.datab,
  a920.knumh

}
where
      a920.kappl = 'M'
  and a920.kschl = 'ZIC1'
