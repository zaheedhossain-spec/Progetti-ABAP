@AbapCatalog.sqlViewName: 'ZCO_DDLS_PLNMARA'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SKU level'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_PLN_MARA
  as select distinct from t001k
    inner join            t001                        on t001.bukrs = t001k.bukrs

    inner join            Mbv_Mbew        as mbew            on mbew.bwkey = t001k.bwkey


    inner join            mara                        on mara.matnr = mbew.matnr

    inner join            nsdm_e_marc     as marc         on  marc.matnr = mara.matnr
                                                          and marc.werks = mbew.bwkey
    inner join            ztmd_marafg1    as zmara1      on zmara1.matnr = mbew.matnr

    inner join            fsh_seasons_mat as seas_mat on seas_mat.matnr = mara.satnr
//    join            ztmd_dest_sped  as dest      on dest.werks = t001k.bwkey

{

  key mara.matnr,
  key mara.satnr, //  generico (modello_parte_colore)

  key seas_mat.fsh_season      as season,
  key seas_mat.fsh_season_year as gjahr,

      t001.bukrs, //  società
      mbew.bwkey, //  plant
      mara.zzfpr, //  fascia prezzo

      mara.zzmodel,
      mara.zzparte,
      mara.zzcodcolor,
      mara.brand_id,
      mbew.peinh,
      mara.attyp, // material category ('02' for SKU)

      zmara1.zzeleline,

      marc.losgr,

      mbew.stprs, // standard price
      mbew.laepr, // date of last price change

      seas_mat.fsh_season_year,
      seas_mat.matnr           as season_mat,

      t001.waers               as zzcurcc
//      dest.zzcustbill          as custbill

}
where attyp = '02'
