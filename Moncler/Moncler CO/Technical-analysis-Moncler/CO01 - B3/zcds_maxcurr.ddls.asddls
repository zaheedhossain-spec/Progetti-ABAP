@AbapCatalog.sqlViewName: 'ZCO_DDLS_MAXCUR'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Max curr data'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_MAXCURR
  as select from tcurr
  inner join ZCDS_MAXDATECURR as dcurr on dcurr.kurst = tcurr.kurst
                                      and dcurr.fcurr = tcurr.tcurr
                                      and dcurr.tcurr = tcurr.fcurr
                                      and dcurr.gdatu = tcurr.gdatu
{
  key tcurr.kurst,
  key tcurr.fcurr as tcurr,
  key tcurr.tcurr as fcurr,
  key tcurr.gdatu as gdatu,
  ukurs
}

