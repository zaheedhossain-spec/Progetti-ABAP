@AbapCatalog.sqlViewName: 'ZV_ACT_MAT'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction from matactval in ACTFREDUT report'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_ACTFREDUT_MATACTVAL
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select from ztco_matactval
{
  key poper            as Poper,
  key ryear            as Ryear,
  key rbukrs           as Rbukrs,
  key werks            as Werks,
      rhcur            as Rhcur,
      sum ( stkvalmp ) as TotStkvalmp,
      sum ( stkvalfr ) as TotStkvalfr,
      sum ( stkvaldu ) as TotStkvaldu

}
where
      poper = $parameters.p_poper
  and ryear = $parameters.p_ryear
group by
  poper,
  ryear,
  rbukrs,
  werks,
  rhcur
