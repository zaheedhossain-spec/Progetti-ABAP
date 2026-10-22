@AbapCatalog.sqlViewName: 'ZCO_DDLS_MARACND'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'mara1 & cond_vend'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_MARA1_CONDVEND
  as select from ztmd_marafg1         as zmara1
    inner join ZCO_CDS_PLN_CONDVEND as zcond on (
        zmara1.zzeleline                                           =  '910'
        or zmara1.zzeleline                                        =  '901'
        or zmara1.zzeleline                                        =  'NSM'
        or(
          zmara1.zzeleline                                         <> '910'
          and zmara1.zzeleline                                     <> '901'
          and zmara1.zzeleline                                     <> 'NSM'
          and zcond.zzsaletype                                     =  '1'
        )
      )
                                               and zcond.zzsocsped =  'C001'
    //  and zcond.zzcustbill       =  zdest.zzcustbill
                                               and zcond.zzeleline =  zmara1.zzeleline
{
  key zmara1.matnr as Matnr,
  key zcond.zzsocsped,
  key zcond.fsh_season_year,
  key zcond.fsh_season,
  key zcond.zzeleline,
  key zcond.zzsaletype,

      zcond.zzcustbill,
      zcond.pltyp
}


// Sarebbe preferibile la seguente gestione: 
// SET dei valori eccezionali 901, 910, NSM per zzeleline ZSET_ZZELELINE_PLNPR

// CDS che legge solo questi valori dalla SETLEAF ZCO_CDS_ZZELELINE_PLNPR (con eventuale cast sul campo low)

// CDS che legge da marafg1 inner join ZCO_CDS_ZZELELINE_PLNPR, ZCO_CDS_MARAFG1_EXC

// In questa cds fare una UNION tra A) e B)
// A) ZCO_CDS_MARAFG1_EXC inner join zcond on zcond_zzeleline = zmara1_exc.zzeleline AND zcond.zzsocsped = 'C001'
// B) ZTMD_MARAFG1 inner join zcond on zcond.zzsaletype = '1' AND zcond_zzeleline = zmara1.zzeleline AND zcond.zzsocsped = 'C001'

// Per completezza farei anche una cds ZCO_CDS_ZZSOCSPED che legge un set per zzsocsped ZSET_ZSOCSPED_PLNPR che ha il valore 'C001'.
// Tale CDS andrebbe in inner join sia con A) sia con B)


