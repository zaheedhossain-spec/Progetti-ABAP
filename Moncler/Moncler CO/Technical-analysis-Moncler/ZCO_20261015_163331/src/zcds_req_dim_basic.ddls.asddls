@AbapCatalog.sqlViewName: 'ZV_REQ_DIMB'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction REQ_DIM'
define view ZCDS_REQ_DIM_BASIC
  with parameters
    p_bukrs : bukrs,
    p_racct : saknr
  as select from zgl_req_dim as req
{
  req.bukrs      as Bukrs,
  req.hkont_low  as HkontLow,
  req.hkont_high as HkontHigh,
  req.zzname     as Zzname,
  req.zzline     as Zzline,
  req.zzchannel  as Zzchannel,
  req.zzseason   as Zzseason,
  req.zzsalestyp as Zzsalestyp,
  req.zzmarket   as Zzmarket,
  req.zzbrand    as Zzbrand,
  // Priorità: 1 = specifico per BUKRS, 2 = con BUKRS blank, 3 = generico
  case when req.bukrs = $parameters.p_bukrs then 1
  when req.bukrs = '' or req.bukrs is initial then 2
  else 3 end     as prio
}
where
      req.hkont_low  <= $parameters.p_racct
  and req.hkont_high >= $parameters.p_racct
