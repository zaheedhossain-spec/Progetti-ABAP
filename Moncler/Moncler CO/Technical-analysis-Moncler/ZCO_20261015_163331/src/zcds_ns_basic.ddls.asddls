@AbapCatalog.sqlViewName: 'ZV_NS_BASIC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Negative Stock - basic extraction for report'
@Metadata.ignorePropagatedAnnotations: true
define view ZCDS_NS_BASIC
  as select from zco_negstock
{
  key bukrs            as Bukrs,
  key lfgja            as Lfgja,
  key lfmon            as Lfmon,
  key mblnr            as Mblnr,
      pos              as Pos,
      pstng_date       as PstngDate,
      doc_date         as DocDate,
      material_neg     as MaterialNeg,
      plant_neg        as PlantNeg,
      quantity_neg_i   as QuantityNegI,
      quantity_neg_par as QuantityNegPar,
      quantity_neg_res as QuantityNegRes,
      stdprice_neg     as StdpriceNeg,
      tot_price_neg    as TotPriceNeg,
      material_pos     as MaterialPos,
//    plant_pos        as PlantPos,
      quantity_pos_av  as QuantityPosAv,
      quantity_pos_mov as QuantityPosMov,
      quantity_pos_res as QuantityPosRes,
      move_stloc       as MoveStloc,
      move_type        as MoveType,
      costcenter       as Costcenter,
      mblnr_init       as MblnrInit,
      init_stock       as InitStock,
      stdprice_pos     as StdpricePos,
      tot_price_neg    as TotPricePos,
      delta_tot        as DeltaTot
}
