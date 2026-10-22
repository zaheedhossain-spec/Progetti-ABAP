@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_KEP'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination relevant'
define view ZCDS_ACTFREDUT_PLNACT_KEPH
  with parameters
    p_poper : poper,
    p_ryear : gjahr,
    p_date  : ck_kadky
  as select distinct from ZCDS_ACTFREDUT_PLNACT_RELEV
                          ( p_poper: $parameters.p_poper,
                          p_ryear: $parameters.p_ryear ) as z
    inner join            keph                           as k on k.kalnr = z.kalnr
{
  key $parameters.p_poper as Poper,
  key z.Ryear             as Ryear,
  key z.Rbukrs            as Rbukrs,
  key z.Werks             as Werks,
  key z.Matnr             as Matnr,
  key z.kalnr             as Kalnr,
      max(k.kadky)        as Kadky
}
where
  k.kadky <= $parameters.p_date
group by
  Poper,
  z.Ryear,
  z.Rbukrs,
  z.Werks,
  z.Matnr,
  z.kalnr
