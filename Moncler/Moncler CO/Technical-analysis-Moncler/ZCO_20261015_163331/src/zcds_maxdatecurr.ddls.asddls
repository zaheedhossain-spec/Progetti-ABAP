@AbapCatalog.sqlViewName: 'ZCO_DDLS_DCURR'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Max curr data'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_MAXDATECURR
  as select from tcurr
{
  key kurst,
  key fcurr as tcurr,
  key tcurr as fcurr,
      min( gdatu ) as gdatu
}
group by kurst, fcurr, tcurr;
