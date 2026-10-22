@AbapCatalog.sqlViewName: 'ZCO_DDLS_A92021'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'A920-A921 for Planned Price'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_A920_A921_PLNPR
  as select from ZCO_CDS_pln_priority as a920
    inner join   konp on  konp.kschl = 'ZIC1'
                      and konp.kappl = 'M'
                      and konp.kopos = '01'
                      and konp.knumh = a920.knumh
                      and konp.loevm_ko <> 'X'
                      

  //    left outer  join   ZCDS_MAXCURR         as maxc on  maxc.kurst = 'M'
  //                                              and maxc.fcurr = konp.konwa
{
  key a920.zz1_model_pci,
  key a920.zz1_parte_pci,
  key a920.zz1_color_pci,
  key a920.fsh_season_year,
  key a920.fsh_season,
  key a920.pltyp,

      a920.kschl,
      a920.kappl,
      a920.zz1_fpr_pci,
      a920.datbi,
      a920.knumh as zprclist,
      a920.datab as datab,

      konp.kbetr,
      konp.kpein,
      konp.konwa
      //  maxc.ukurs as zcurconv
}

where
      a920.datbi > $session.system_date
  and a920.datab <= $session.system_date
