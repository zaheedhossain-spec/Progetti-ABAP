@AbapCatalog.sqlViewName: 'ZV_NGST_MATACT'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Positive stock ztco_matactval'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_NEG_STOCK_matactval
  with parameters
    p_year       : lfgja,
    p_period     : poper,
    p_bukrs      : bukrs
  as select distinct from ztco_matactval      as a
    left outer join       makt           as b   on  b.matnr = a.matnr
                                                and b.spras = $session.system_language
    inner join            t001k          as c   on  c.bukrs = $parameters.p_bukrs
                                                and c.bwkey = a.werks
    left outer join       t001           as d   on d.bukrs = $parameters.p_bukrs
    left outer join       t001w          as e   on  e.werks = c.bwkey
                                                and e.spras = 'E'
    left outer join       mara           as f   on f.matnr = a.matnr

{
  key a.matnr,
  key b.maktx,
  key d.bukrs,
  key d.butxt,
  key a.werks as bwkey,
  key e.name1,
  key a.ryear                   as ref_year,
  key  a.poper                  as period,
      a.lbkum                   as quantity,
      f.zzmodel,
      f.zzparte,
      f.zzcodcolor,
      ( a.kst001 + a.kst004 + a.kst006 )  as stdprice,
      a.bklas
}
where
      a.ryear = $parameters.p_year
  and a.poper = $parameters.p_period
  and c.bukrs = $parameters.p_bukrs


