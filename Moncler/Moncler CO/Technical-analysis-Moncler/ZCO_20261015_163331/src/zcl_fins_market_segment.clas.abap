class ZCL_FINS_MARKET_SEGMENT definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_FINS_MARKET_SEGMENT_SUB .
protected section.
private section.
ENDCLASS.



CLASS ZCL_FINS_MARKET_SEGMENT IMPLEMENTATION.


  METHOD if_fins_market_segment_sub~execute.
*--------------------------------------------------------------------*
*** BAdI usage
*-- Substitute Market Segment Extension
*   This BAdI is only available in Cloud systems
*** SUBSTITUTIONDONE:
*-- Please always set this flag when implementing this BAdI.
*-- Substitutions take effect only when true (‘X’) is set.
*--------------------------------------------------------------------*

    CLEAR substitutiondone.
    CLEAR marketsegmentout.

*   Substitute the market segment
    MOVE-CORRESPONDING marketsegment TO marketsegmentout.
*     Move the customer number 'customer' to an extension field

    IF marketsegment-customer IS NOT INITIAL.
*      marketsegmentout-${extension_field} = marketsegment-customer.
       substitutiondone = abap_true.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
