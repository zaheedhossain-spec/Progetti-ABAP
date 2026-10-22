@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_UN'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination relevant'
define view ZCDS_ACTFREDUT_MLDOC_UNION
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select distinct from ZCDS_ACTFREDUT_PLNACT_MLDOC ( p_poper: $parameters.p_poper,
                            p_ryear: $parameters.p_ryear ) as m

{
  m.Poper,
  m.Ryear,
  m.Rbukrs,
  m.Werks,
  m.Matnr,
  m.Kalnr,
  m.bklas
}
union select distinct from ZCDS_ACTFREDUT_PLNACT_MLDOC_N( p_poper: $parameters.p_poper,
                            p_ryear: $parameters.p_ryear ) as n
{
  n.Poper,
  n.Ryear,
  n.Rbukrs,
  n.Werks,
  n.Matnr,
  n.Kalnr,
  n.bklas
}
