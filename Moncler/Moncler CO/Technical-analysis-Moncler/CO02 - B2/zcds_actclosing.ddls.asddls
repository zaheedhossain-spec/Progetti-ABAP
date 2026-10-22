@AbapCatalog.sqlViewName: 'ZV_ACTCLOSING'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for ACTFREDUT report'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_ACTCLOSING
  as select from ztco_actclosing
{
      key rbukrs as Rbukrs,
      key werks as Werks,
      blart as Blart,
      zzbrand as Zzbrand,
      zzline as Zzline,
      zzseason as Zzseason,
      zzchannel as Zzchannel,
      prctr as Prctr,
      rcntr as Rcntr,
      racctmat as Racctmat,
      racctfre as Racctfre,
      racctdut as Racctdut,
      racctmat_r as RacctmatR,
      racctfre_r as RacctfreR,
      racctdut_r as RacctdutR
      
}
