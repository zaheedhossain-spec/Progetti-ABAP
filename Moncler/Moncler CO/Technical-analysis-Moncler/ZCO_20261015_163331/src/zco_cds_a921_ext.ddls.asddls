@AbapCatalog.sqlViewName: 'ZCO_DDLS_A921'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'a921 extraction'
@Metadata.ignorePropagatedAnnotations: true

define view ZCO_CDS_A921_EXT
  as select from a921
    inner join   ZCO_CDS_A921_D on  ZCO_CDS_A921_D.kschl           = a921.kschl
                                and ZCO_CDS_A921_D.kappl           = a921.kappl
                                and ZCO_CDS_A921_D.pltyp           = a921.pltyp
                                and ZCO_CDS_A921_D.fsh_season_year = a921.fsh_season_year
                                and ZCO_CDS_A921_D.fsh_season      = a921.fsh_season
                                and ZCO_CDS_A921_D.zz1_model_pci   = a921.zz1_model_pci
                                and ZCO_CDS_A921_D.zz1_parte_pci   = a921.zz1_parte_pci
                                and ZCO_CDS_A921_D.zz1_fpr_pci     = a921.zz1_fpr_pci
                                and ZCO_CDS_A921_D.datbi           = a921.datbi
                                and ZCO_CDS_A921_D.datab           = a921.datab
{
  2 as priority,
  a921.kschl,
  a921.kappl,
  a921.pltyp,
  a921.fsh_season_year,
  a921.fsh_season,
  a921.zz1_model_pci,
  a921.zz1_parte_pci,
  a921.zz1_fpr_pci,
  a921.datbi,
  a921.datab,
  a921.knumh

}
where
      a921.kappl = 'M'
  and a921.kschl = 'ZIC1'
