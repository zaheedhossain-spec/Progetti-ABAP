@AbapCatalog.sqlViewName: 'ZV_REQ_DIMP'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction REQ_DIM PRIO'
define view ZCDS_REQ_DIM_PRIO
  with parameters
    p_bukrs : bukrs,
    p_racct : saknr
  as select from ZCDS_REQ_DIM_BASIC( p_bukrs: $parameters.p_bukrs,
                                     p_racct: $parameters.p_racct
                                    ) as c
{
  min( c.prio ) as min_prio
}

where
      c.HkontLow  <= $parameters.p_racct
  and c.HkontHigh >= $parameters.p_racct
