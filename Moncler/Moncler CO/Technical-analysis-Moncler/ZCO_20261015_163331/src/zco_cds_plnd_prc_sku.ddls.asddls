@AbapCatalog.sqlViewName: 'ZCO_DDLS_PLNSKU'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Planning Price Definition'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_plnd_prc_sku
  as select distinct from t001k
    inner join            t001                         on t001.bukrs = t001k.bukrs

    inner join            Mbv_Mbew             as mbew             on mbew.bwkey = t001k.bwkey
  //                                                           and  mbew.bklas = 'ZFNG'

    inner join            mara                         on mara.satnr = mbew.matnr

    inner join            ztmd_marafg1         as zmara1       on zmara1.matnr = mbew.matnr

    left outer join       ztmd_dest_sped       as zdest      on zdest.werks = t001k.bwkey

    left outer join       fsh_seasons_mat      as seas_mat  on seas_mat.matnr = mara.satnr

    left outer join       ztmd_cond_vend       as zcond
    //    on zcond.zzcustord = zdest.zzcustord

                                                       on  (
                                                           zmara1.zzeleline       =  '910'
                                                           or zmara1.zzeleline    =  '901'
                                                           or zmara1.zzeleline    =  'NSM'
                                                           or(
                                                             zmara1.zzeleline     <> '910'
                                                             and zmara1.zzeleline <> '901'
                                                             and zmara1.zzeleline <> 'NSM'
                                                             and zcond.zzsaletype =  '1'
                                                           )
                                                         )
    //                                                             on  zcond.zzsaletype = '1' // da mettere 1 vecchia logica
                                                       and zcond.zzsocsped        =  'C001'
                                                       and zcond.zzcustbill       =  zdest.zzcustbill //??
                                                       and zcond.zzeleline        =  zmara1.zzeleline
    left outer join       ZCO_CDS_pln_priority as a920 on  (
        a920.zz1_color_pci                                                      = mara.zzcodcolor
        or a920.zz1_color_pci                                                   = 'VVVVV'
      )
                                                       and a920.pltyp           = zcond.pltyp
                                                       and a920.fsh_season_year = seas_mat.fsh_season_year
                                                       and a920.fsh_season      = seas_mat.fsh_season
                                                       and a920.zz1_model_pci   = mara.zzmodel
                                                       and a920.zz1_parte_pci   = mara.zzparte
                                                       and a920.zz1_fpr_pci     = mara.zzfpr
                                                       and a920.datbi           > $session.system_date
//                                                       and a920.datab           > mbew.laepr

    left outer join       nsdm_e_marc          as marc          on  marc.matnr = mara.matnr
                                                                and marc.werks = mbew.bwkey //plant
    left outer join       konp                         on  konp.kschl = 'ZIC1'
                                                       and konp.kappl = 'M'
                                                       and konp.kopos = '01'
                                                       and konp.knumh = a920.knumh

  association to ZCDS_MAXCURR as maxc on  maxc.kurst = 'M'
                                      and maxc.fcurr = konp.konwa
                                      and maxc.tcurr = t001.waers

{
  key t001k.bukrs,
  key t001k.bwkey,
  key seas_mat.fsh_season      as season,
  key seas_mat.fsh_season_year as gjahr,
  key mbew.matnr,
      mbew.stprs,
      mbew.laepr,
      mara.zzmodel,
      zmara1.zzeleline,
      mara.zzparte,
      mara.zzfpr,
      mara.zzcodcolor,
      zcond.zzcustbill,
      zcond.pltyp              as zpltyp,
      a920.knumh               as zprclist,
      a920.datab               as datab,
      marc.losgr               as zlotccst,
      t001.waers               as zzcurcc,
      konp.kbetr,
      konp.kpein,
      konp.konwa,
      maxc.ukurs               as zcurconv,
      seas_mat.matnr           as seas_mat

}
//where
//  (
//       a920.datab > mbew.laepr
//    or a920.datab is null
//  )
