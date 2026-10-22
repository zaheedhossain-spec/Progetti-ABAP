@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_SE'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination relevant'
define view ZCDS_ACTFREDUT_PLNACT_ST_EB
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select distinct from mldoc as m
{
  m.kalnr,
  m.docref,
  m.curtp,
  m.posart,
  m.jahrper,
  m.lbkum,
  m.quant
}
where
      m.curtp   = '10'
  and m.jahrper = concat(
                  $parameters.p_ryear, $parameters.p_poper )
  and m.posart  = 'ST'
  and m.categ   = 'EB'
  and m.rldnr   = '0L'
  and m.runref  = 'ACT'
