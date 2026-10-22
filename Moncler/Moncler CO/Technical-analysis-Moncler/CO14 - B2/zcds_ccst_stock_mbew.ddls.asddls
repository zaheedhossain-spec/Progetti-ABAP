@AbapCatalog.sqlViewName: 'ZV_CCST_STOCK_MB'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Adjustment of materials with negative stock from CCST data'
define view ZCDS_CCST_STOCK_MBEW
  with parameters
    p_lfmon        : abap.numc(2),
    p_lfgja        : abap.numc(4),
    p_bwkey        : abap.char(4),
    p_target_ratio : abap.fltp
  as select from Mbv_Mbew
{
  bwkey,
  matnr,
  lfmon,
  lfgja,
  stprs,
  peinh,
  cast(stprs as abap.fltp) / cast(peinh as abap.fltp) as ratio,
  lbkum                                               as quantity,
  abs(
    cast(stprs as abap.fltp) / cast(peinh as abap.fltp) - cast($parameters.p_target_ratio as abap.fltp)
  )                                                   as ratio_diff,

  case  when peinh <> 0 then  cast( stprs as abap.fltp ) / cast( peinh as abap.fltp )
                      else stprs
                      end                             as stdprice,
  bklas
}
where
      lfmon = :p_lfmon
  and lfgja = :p_lfgja
  and bwkey = :p_bwkey
