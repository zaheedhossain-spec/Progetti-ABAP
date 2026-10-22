@AbapCatalog.sqlViewName: 'ZW_ACT_REP'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for ACTFREDUT report'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_ACTFREDUT_REP
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select from ztco_matactval
{
  key poper    as Poper,
  key ryear    as Ryear,
  key rbukrs   as Rbukrs,
  key butxt    as Butxt,
  key rhcur    as Rhcur,
  key werks    as Werks,
  key name1    as Name1,
  key matnr    as Matnr,
      bklas    as Bklas,
      bkbez    as Bkbez,
      kalnr    as Kalnr,
      lbkum    as Lbkum,
      stdfrprc as Stdfrprc,
      cmlfrprc as Cmlfrprc,
      dltfrprc as Dltfrprc,
      stdduprc as Stdduprc,
      cmlduprc as Cmlduprc,
      dltduprc as Dltduprc,
      kst001   as Kst001,
      kst004   as Kst004,
      kst006   as Kst006,
      cmlfrval as Cmlfrval,
      dltfrval as Dltfrval,
      cmlduval as Cmlduval,
      dltduval as Dltduval,
      cmlmpval as Cmlmpval,
      cmuttval as Cmuttval,
      cmtttval as Cmtttval,
      dlmpval  as Dlmpval,
      totmpval as Totmpval,
      dluttval as Dluttval,
      dlfrtot  as Dlfrtot,
      dldutot  as Dldutot,
      dltttval as Dltttval,
      docref   as Docref,
      curtp    as Curtp,
      posart   as Posart,
      jahrper  as Jahrper,
      stkvalmp as Stkvalmp,
      stkvalfr as Stkvalfr,
      stkvaldu as Stkvaldu,
      lbkum * kst001 as Totstmat,
      lbkum * kst004 as Totstfre,
      lbkum * kst006 as Totstdut,
      (lbkum * kst001) + (lbkum * kst004) + (lbkum * kst006) as Totst,
      stkvalmp + stkvalfr + stkvaldu as Totact,
      
      case
        when stkvalmp = 0 then 0
        else division( (stkvalmp - (lbkum * kst001)), stkvalmp, 2)
      end as Matvarperc,

      case
        when stkvalfr = 0 then 0
        else division( (stkvalfr - (lbkum * kst004)), stkvalfr, 2)
      end as Frevarperc,

      case
        when stkvaldu = 0 then 0
        else division( (stkvaldu - (lbkum * kst006)), stkvaldu, 2)
      end as Dutvarperc,
      
      case
        when stkvalmp = 0 and stkvalfr = 0 and stkvaldu = 0 then 0
        else division(
        ( (stkvalmp + stkvalfr + stkvaldu) - ( (lbkum * kst001) + (lbkum * kst004) + (lbkum * kst006) ) ),
        (stkvalmp + stkvalfr + stkvaldu),
        2
        )
      end as Totvarperc
}
where
      poper = $parameters.p_poper
  and ryear = $parameters.p_ryear
