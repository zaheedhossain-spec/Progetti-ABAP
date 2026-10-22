@AbapCatalog.sqlViewName: 'ZV_DEF_DIMB'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction REQ_DIM'
define view ZCDS_DEF_DIM_BASIC
  with parameters
    p_bukrs : bukrs,
    p_racct : saknr
  as select from zgl_def_dim as def
{
  def.bukrs      as Bukrs,
  def.hkont_low  as HkontLow,
  def.hkont_high as HkontHigh,
  def.zzline     as Zzline,
  def.zzchannel  as Zzchannel,
  def.zzseason   as Zzseason,
  def.zzsalestyp as Zzsalestyp,
  def.zzmarket   as Zzmarket,
  def.zzbrand    as Zzbrand,
  // Priorità: 1 = specifico per BUKRS,, 2 = con BUKRS blank, 3 = generico
  case when def.bukrs = $parameters.p_bukrs then 1
    when def.bukrs = '' or def.bukrs is initial then 2
  else 3 end     as prio
}
where
      def.hkont_low  <= $parameters.p_racct
  and def.hkont_high >= $parameters.p_racct
