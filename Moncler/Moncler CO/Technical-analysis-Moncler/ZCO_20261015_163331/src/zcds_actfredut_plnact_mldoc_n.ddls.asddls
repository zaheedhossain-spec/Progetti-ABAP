@AbapCatalog.sqlViewName: 'ZV_ACT_ML_NEG'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination relevant'
define view ZCDS_ACTFREDUT_PLNACT_MLDOC_N
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select distinct from ZCDS_ACTFREDUT_PLNACT_RELEV
                          ( p_poper: $parameters.p_poper,
                            p_ryear: $parameters.p_ryear ) as z
    inner join            ZCDS_ACTFREDUT_PLNACT_RO_VN
               ( p_poper: $parameters.p_poper,
                            p_ryear: $parameters.p_ryear ) as m on  m.kalnr   = z.kalnr
                                                                and m.curtp   = '10'
                                                                and m.jahrper = concat(
      $parameters.p_ryear, $parameters.p_poper
    )
    left outer join       mldocccs                         as s on  s.docref  = m.docref
                                                                and s.curtp   = m.curtp
                                                                and s.element = '001'
{
  key $parameters.p_poper as Poper,
  key z.Ryear             as Ryear,
  key z.Rbukrs            as Rbukrs,
  key z.Werks             as Werks,
  key z.Matnr             as Matnr,
  key z.kalnr             as Kalnr,
      z.bklas,
      m.docref,
      m.curtp,
      m.posart,
      m.jahrper,
      m.lbkum,
      sum( s.totll )      as Totll,
      m.quant
}
where
  m.lbkum = 0
group by
  Poper,
  z.Ryear,
  z.Rbukrs,
  z.Werks,
  z.Matnr,
  z.kalnr,
  z.bklas,
  m.docref,
  m.curtp,
  m.posart,
  m.jahrper,
  m.lbkum,
  m.quant
