@AbapCatalog.sqlViewName: 'ZV_SKA1'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction SKA1'
define view ZCDS_SKA1
  with parameters
    p_bukrs : bukrs,
    p_racct : saknr
  as select from    ZCDS_REQ_DIM( p_bukrs: $parameters.p_bukrs,
                                  p_racct: $parameters.p_racct
                                      ) as c
    left outer join ska1                as s on s.saknr = $parameters.p_racct
{
  c.hkont_low as hkont_low,
  s.xbilk
}
