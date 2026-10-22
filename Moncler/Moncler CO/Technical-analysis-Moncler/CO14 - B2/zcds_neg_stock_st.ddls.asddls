@AbapCatalog.sqlViewName: 'ZV_NEGSTOCK_ST'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Negative Stock'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_NEG_STOCK_ST
  with parameters
    p_year       : lfgja,
    p_period     : lfmon,
    p_bukrs      : bukrs
  as select distinct from Mbv_Mbewh      as a
    left outer join       makt           as b   on  b.matnr = a.matnr
                                                and b.spras = $session.system_language
    inner join            t001k          as c   on  c.bukrs = $parameters.p_bukrs
                                                and c.bwkey = a.bwkey
    left outer join       t001           as d   on d.bukrs = $parameters.p_bukrs
    left outer join       t001w          as e   on  e.werks = c.bwkey
                                                and e.spras = 'E'
    left outer join       mara           as f   on f.matnr = a.matnr

{
  key a.matnr,
  key b.maktx,
  key d.bukrs,
  key d.butxt,
  key a.bwkey,
  key e.name1,
  key a.lfgja                   as ref_year,
  key  a.lfmon                  as period,
      a.lbkum                   as quantity,
      f.zzmodel,
      f.zzparte,
      f.zzcodcolor,
      case  when peinh <> 0 then  cast( a.stprs as abap.fltp ) / cast( a.peinh as abap.fltp )
                            else a.stprs
                            end as stdprice,
      a.bklas
}
where
      a.lfgja = $parameters.p_year
  and a.lfmon = $parameters.p_period
  and c.bukrs = $parameters.p_bukrs


