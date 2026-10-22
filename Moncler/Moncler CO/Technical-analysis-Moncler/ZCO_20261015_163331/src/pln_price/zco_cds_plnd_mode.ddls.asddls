@AbapCatalog.sqlViewName: 'ZCO_DDLS_MODE'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Planning Price Definition'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_plnd_mode
  as select distinct from ZCO_CDS_PLN_MARA as mara
      inner join ZCO_CDS_PLN_details as det on mara.satnr = det.satnr
                                           and mara.bukrs = det.bukrs
                                           and mara.season = det.season
                                           and mara.fsh_season_year = det.gjahr
                                           and mara.bwkey = det.bwkey
                                           
     inner join ZCO_CDS_A920_A921_PLNPR as a920 on a920.zz1_model_pci = mara.zzmodel
                                               and a920.zz1_parte_pci = mara.zzparte 
                                               and a920.zz1_color_pci = mara.zzcodcolor or mara.zzcodcolor = 'DUMMY'
                                               and a920.fsh_season = mara.season
                                               and a920.fsh_season_year = mara.gjahr
                                               and a920.pltyp = det.pltyp 
    inner join tcurf                   as curr   on curr.kurst = 'EURX'
                                                and curr.fcurr = a920.konwa
                                                and curr.tcurr = det.zzcurcc
   

    

{
  key mara.bukrs,
  key mara.bwkey,
  key mara.season      as season,
  key mara.gjahr as gjahr,
  key mara.satnr,
  key mara.matnr,
      mara.stprs,
      mara.laepr,
      mara.zzmodel,
      mara.zzparte,
      mara.zzfpr,
      mara.zzcodcolor,
      mara.peinh,
      det.pltyp                as zpltyp,
      a920.zprclist            as zprclist,
      a920.datab               as datab,
      mara.losgr               as zlotccst,
      det.zzcurcc             as zzcurcc,
      a920.kbetr,
      a920.kpein,
      a920.konwa,
      curr.ffact,
      curr.tfact

}
//where
//  (
//       a920.datab > mbew.laepr
//    or a920.datab is null
//  )
