@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_MAX'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination relevant'
define view ZCDS_ACTFREDUT_PLNACT_KEPH_MAX
  with parameters
    p_poper : poper,
    p_ryear : gjahr,
    p_date  : ck_kadky
  as select distinct from ZCDS_ACTFREDUT_PLNACT_KEPH
                          ( p_poper: $parameters.p_poper,
                            p_ryear: $parameters.p_ryear,
                            p_date  : $parameters.p_date ) as z
    inner join            keph                             as k on  k.kalnr = z.Kalnr
                                                                and k.kadky = z.Kadky
    inner join            marc                             as m on  m.matnr = z.Matnr
                                                                and m.werks = z.Werks
{
  key $parameters.p_poper                       as Poper,
  key z.Ryear                                   as Ryear,
  key z.Rbukrs                                  as Rbukrs,
  key z.Werks                                   as Werks,
  key z.Matnr                                   as Matnr,
  key z.Kalnr                                   as Kalnr,
      case
      when m.losgr is initial or m.losgr = 0
      then       k.kst001
      else division( k.kst001, m.losgr, 2 ) end as Kst001,
      case
      when m.losgr is initial or m.losgr = 0
      then       k.kst004
      else division( k.kst004, m.losgr, 2 ) end as Kst004,
      case
      when m.losgr is initial or m.losgr = 0
      then       k.kst006
      else division( k.kst006, m.losgr, 2 ) end as Kst006,
      k.kadky                                   as Kadky
}
where
  k.kadky <= $parameters.p_date
