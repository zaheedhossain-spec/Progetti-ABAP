@AbapCatalog.sqlViewName: 'ZV_NS_CUBE'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Negative Stock - cube'
@Metadata.ignorePropagatedAnnotations: true

@Analytics.dataCategory: #CUBE

define view ZCDS_NS_CUBE
  as select from ZCDS_NS_BASIC
{
  key Bukrs,
  key Lfgja,
  key Lfmon,
  key Mblnr,
      PstngDate,
      DocDate,
      MaterialNeg,
      PlantNeg,
      @DefaultAggregation: #SUM
      QuantityNegI,
      @DefaultAggregation: #SUM
      QuantityNegPar,
      @DefaultAggregation: #SUM
      QuantityNegRes,
      MaterialPos,
//    PlantPos,
      @DefaultAggregation: #SUM
      QuantityPosAv,
      @DefaultAggregation: #SUM
      QuantityPosMov,
      @DefaultAggregation: #SUM
      QuantityPosRes,
      MoveStloc,
      MoveType,
      Costcenter,
      MblnrInit,
      InitStock,    
      StdpricePos,
      Pos,
      StdpriceNeg,
      @DefaultAggregation: #SUM
      TotPriceNeg,
      @DefaultAggregation: #SUM
      TotPricePos,
      @DefaultAggregation: #SUM
      DeltaTot
}
