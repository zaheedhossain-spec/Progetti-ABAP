@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_PLR'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination relevant'
define view ZCDS_ACTFREDUT_PLNACT_RELEV
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select distinct from ZCDS_ACTFREDUT_PLNACT
                          ( p_poper: $parameters.p_poper,
                          p_ryear: $parameters.p_ryear ) as z
    left outer join       ckmlhd                         as c on  c.matnr = z.Matnr
                                                              and c.bwkey = z.Werks
    left outer join       Mbv_Mbewh                      as h on  h.matnr = z.Matnr
                                                              and h.bwkey = z.Werks
                                                              and h.lfgja = $parameters.p_ryear
                                                              and h.lfmon = right(
      $parameters.p_poper, 2
    )
{
  key $parameters.p_poper as Poper,
  key z.Ryear             as Ryear,
  key z.Rbukrs            as Rbukrs,
  key z.Werks             as Werks,
  key z.Matnr             as Matnr,
      c.kalnr,
      h.lbkum,
      h.bklas
}
