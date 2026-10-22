@AbapCatalog.sqlViewName: 'ZCO_DDLS_PLNDET'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gen level'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_PLN_details
  as select from ZCO_CDS_PLN_MARA as mara
  inner join ztmd_marafg1 as zmara on zmara.matnr = mara.matnr
  inner join ztco_sales_org as so on so.prod_iv_code = zmara.zzprodivcode
  inner join ZCO_CDS_PLN_knvv knvv on knvv.kunnr = mara.bwkey
                                  and knvv.vkorg = so.vkorg
                                  and knvv.vtweg = so.vtweg
                                  and knvv.spart = so.spart
{
  key mara.satnr, //  generico (modello_parte_colore)
  key mara.matnr,
  key mara.season      as season,
  key mara.fsh_season_year as gjahr,

      mara.bukrs, //  società
      mara.bwkey, //  plant
      mara.zzfpr, //  fascia prezzo
      mara.zzmodel,
      mara.zzparte,
      mara.zzcodcolor,
      mara.attyp, // material category ('02' for SKU)
      mara.zzeleline,
      mara.losgr as zlotccst,
      mara.peinh,
      knvv.pltyp,
      knvv.waers as zzcurcc

      
}
