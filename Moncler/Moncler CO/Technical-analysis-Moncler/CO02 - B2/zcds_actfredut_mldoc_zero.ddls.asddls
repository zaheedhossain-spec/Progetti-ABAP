@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_ZE'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination relevant'
define view ZCDS_ACTFREDUT_MLDOC_ZERO
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select from mldoc as m
{
  m.kalnr,
  sum( m.quant ) as quant
}
where
      m.curtp   =  '10'
  and m.jahrper =  concat(
                   $parameters.p_ryear, $parameters.p_poper )
  and m.quant   <> 0
group by
  m.kalnr
