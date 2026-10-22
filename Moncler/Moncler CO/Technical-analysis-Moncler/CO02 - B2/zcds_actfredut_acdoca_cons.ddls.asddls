@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_CON'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Extraction from ACDOCA'
define view ZCDS_ACTFREDUT_ACDOCA_CONS
  with parameters
    p_ryear : gjahr,
    p_poper : poper
  as select from    acdoca    as z
    left outer join Mbv_Mbewh as h on  h.matnr = z.matnr
                                   and h.bwkey = z.werks
                                   and h.lfgja = $parameters.p_ryear
                                   and h.lfmon = right(
      $parameters.p_poper, 2
    )
{
  rbukrs,
  werks,
  ryear,
  poper,
  z.matnr,
  rcntr,
  cast( '          ' as abap.char( 10 ) ) as prctr,
  rhcur,
  racct,
  budat,
  h.bklas,
  cast( 0 as abap.curr( 23, 2 ) )         as hsl,
  cast( '0000000000' as abap.numc( 10 ) ) as zcount,
  sum( msl )                              as co_megbtr
}
where
       ryear = :p_ryear
  and  poper = :p_poper
  and(
       racct = 'Z7550801'
    or racct = 'Z7600801'
    or racct = 'Z7450801'
    or racct = 'Z7400801'
    or racct = 'Z7550702'
    or racct = 'Z7600702'
    or racct = 'Z7450702'
    or racct = 'Z7400702'
    or racct = 'Z7550701'
    or racct = 'Z7600701'
    or racct = 'Z7450701'
    or racct = 'Z7400701'
  )
  and  rldnr = '0L'
group by
  rbukrs,
  werks,
  ryear,
  poper,
  z.matnr,
  rcntr,
  rhcur,
  racct,
  budat,
  h.bklas
