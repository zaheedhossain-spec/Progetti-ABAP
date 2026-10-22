@AbapCatalog.sqlViewName: 'ZV_REQ_DIM'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction REQ_DIM'

define view ZCDS_REQ_DIM
  with parameters
    p_bukrs : bukrs,
    p_racct : saknr
  as select from ZCDS_REQ_DIM_BASIC( p_bukrs: $parameters.p_bukrs,
                                     p_racct: $parameters.p_racct
                                   ) as c
    inner join   ZCDS_REQ_DIM_PRIO( p_bukrs: $parameters.p_bukrs,
                                    p_racct: $parameters.p_racct
                                   ) as m on c.prio = m.min_prio
{
  c.Bukrs,
  c.HkontLow  as hkont_low,
  c.HkontHigh as hkont_high,
  c.Zzname,
  c.Zzline,
  c.Zzchannel,
  c.Zzseason,
  c.Zzsalestyp,
  c.Zzmarket,
  c.Zzbrand
}
where
  // Vincolo per garantire UNA riga: coerente con la priorità
  (
        m.min_prio = 1
    and c.Bukrs    = $parameters.p_bukrs
  )
  or(
        m.min_prio = 2
    and c.Bukrs    <> $parameters.p_bukrs
  )
