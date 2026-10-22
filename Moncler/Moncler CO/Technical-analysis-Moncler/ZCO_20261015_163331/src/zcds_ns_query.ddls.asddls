@AbapCatalog.sqlViewName: 'ZV_NS_QUERY'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Negative Stock - query'
@Metadata.ignorePropagatedAnnotations: true

@Analytics.query: true


define view ZCDS_NS_QUERY
  as select from ZCDS_NS_CUBE
{
      @AnalyticsDetails.query.axis: #ROWS
  key Bukrs,
      @AnalyticsDetails.query.axis: #ROWS
  key Lfgja,
      @AnalyticsDetails.query.axis: #ROWS
  key Lfmon,
      @AnalyticsDetails.query.axis: #ROWS
  key Mblnr,
      @AnalyticsDetails.query.axis: #ROWS
      @Consumption.filter: { selectionType: #SINGLE, multipleSelections: true, mandatory: false }
      @AnalyticsDetails.query.totals: #SHOW
      MaterialNeg,
      @AnalyticsDetails.query.axis: #ROWS
      @Consumption.filter: { selectionType: #SINGLE, multipleSelections: true, mandatory: false }
      @AnalyticsDetails.query.totals: #SHOW
      @EndUserText.label: 'Positive Stock Material'
      MaterialPos,
      @AnalyticsDetails.query.axis: #ROWS
      @Consumption.filter: { selectionType: #SINGLE, multipleSelections: true, mandatory: false }
      @AnalyticsDetails.query.totals: #SHOW
      PlantNeg,
      QuantityNegPar,
      QuantityPosMov,
      QuantityPosAv,
      QuantityPosRes,
      StdpricePos,

      PstngDate,
      DocDate,
      QuantityNegI,
      QuantityNegRes,
//    PlantPos,
      MoveStloc,
      MoveType,
      Costcenter,
      MblnrInit,
//      InitStock,
      Pos,
      StdpriceNeg,
      TotPriceNeg,
      @EndUserText.label: 'Positive Total Price'
      TotPricePos,
      DeltaTot
}
