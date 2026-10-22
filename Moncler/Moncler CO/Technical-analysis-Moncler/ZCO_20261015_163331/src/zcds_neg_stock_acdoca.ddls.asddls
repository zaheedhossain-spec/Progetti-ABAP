@AbapCatalog.sqlViewName: 'ZV_NEGSTOCK_AC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Negative Stock'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_NEG_STOCK_ACDOCA
  with parameters
    p_year   : gjahr,
    p_period : poper,
    p_bukrs  : bukrs
  as select from    acdoca as a
    inner join      t001k  as b on  b.bukrs = $parameters.p_bukrs
                                and b.bwkey = a.bwkey
    inner join mara   as f on f.matnr = a.matnr
{
  key a.matnr,
  key a.bwkey,
  key poper      as period,
  key gjahr      as ref_year,
  key f.zzmodel,
  key f.zzparte,
      sum( msl ) as quantity
}
where
       gjahr  = $parameters.p_year
  and  poper  = $parameters.p_period
  and  rbukrs = $parameters.p_bukrs
  and  rldnr  =  '0L'
  and  bttype <> 'TBCS'
  and(
       racct  =  'Z7650701'
    or racct  =  'Z7400701'
    or racct  =  'Z7550701'
    or racct  =  'Z7600701'
  )
group by
  a.matnr,
  a.bwkey,
  poper,
  gjahr,
  zzmodel,
  zzparte
