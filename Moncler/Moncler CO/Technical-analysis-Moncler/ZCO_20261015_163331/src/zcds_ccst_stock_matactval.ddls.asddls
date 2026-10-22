@AbapCatalog.sqlViewName: 'ZV_CCST_MATACT'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Adjustment of materials'
define view ZCDS_CCST_STOCK_matactval
  with parameters
    p_lfmon        : abap.numc(3),
    p_lfgja        : abap.numc(4),
    p_bwkey        : abap.char(4),
    p_target_ratio : abap.fltp
  as select from ztco_matactval as a

{
  a.rbukrs                  as bukrs,
  a.werks                   as bwkey,
  a.matnr,
  a.poper                   as lfmon,
  a.ryear                   as lfgja,
  kst001                    as strps,
  0                         as peinh,
  lbkum                     as quantity,
      cast(kst001 + kst004 + kst006 as abap.fltp) as ratio,

    abs(
      cast(kst001 + kst004 + kst006 as abap.fltp) - cast($parameters.p_target_ratio as
  abap.fltp)
    ) as ratio_diff,

    (kst001 + kst004 + kst006) as stdprice,
  a.bklas
  
}
where
      poper = :p_lfmon
  and ryear = :p_lfgja
  and werks = :p_bwkey
