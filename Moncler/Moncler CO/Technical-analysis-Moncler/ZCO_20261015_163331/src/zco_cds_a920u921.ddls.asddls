@AbapCatalog.sqlViewName: 'ZCO_DDLS_A9U'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'a920 u a921'
@Metadata.ignorePropagatedAnnotations: true

define view ZCO_CDS_a920u921
        as select from zco_cds_a920_ext as a920
                                         
{   priority  as priority,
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
    datab,
    knumh
    
}

  union select from ZCO_CDS_A921_EXT as a921
 {
    priority  as priority,
    kschl,
    kappl,
    pltyp,
    fsh_season_year,
    fsh_season,
    zz1_model_pci,
    zz1_parte_pci,
    'DUMMY' as zz1_color_pci,
    zz1_fpr_pci,
    datbi,
    datab,
    knumh
 }
