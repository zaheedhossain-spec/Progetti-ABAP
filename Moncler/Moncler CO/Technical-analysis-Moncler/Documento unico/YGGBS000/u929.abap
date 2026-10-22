*---------------------------------------------------------------------*
*       FORM U929                                                     *
*---------------------------------------------------------------------*
*       Derivate the cost-center P&L acc.
*---------------------------------------------------------------------*
FORM u929.

  TYPES: BEGIN OF ty_copa,
           werks TYPE werks_d,
           hkont TYPE hkont,
           vtweg TYPE vtweg,
           rcntr TYPE kostl,
         END OF ty_copa.

  DATA ls_copa  TYPE ty_copa.

  STATICS st_copa TYPE TABLE OF ty_copa.

  DATA lv_rcntr       TYPE kostl.
  DATA lv_vtweg       TYPE vtweg.
  DATA lv_vtweg_plant TYPE vtweg.

*-----------------------------------------------------------------------
* Consideriamo solo gli stabilimenti Ensemble
*-----------------------------------------------------------------------
  SELECT SINGLE werks
    FROM zco_mtrmst
    WHERE werks = @cobl-werks
    INTO @DATA(lv_werks).

  CHECK sy-subrc = 0.

*-----------------------------------------------------------------------
* Solo conti Profit & Loss
*-----------------------------------------------------------------------
  SELECT SINGLE xbilk
    FROM ska1
    WHERE saknr = @cobl-hkont
    INTO @DATA(lv_xbilk).

  CHECK lv_xbilk = abap_false.

  CLEAR: lv_rcntr,
         lv_vtweg,
         lv_vtweg_plant.

*-----------------------------------------------------------------------
* Leggo VTWEG di plant una sola volta
*-----------------------------------------------------------------------
  SELECT SINGLE vtweg
    FROM t001w
    WHERE werks = @cobl-werks
    INTO @lv_vtweg_plant.

*-----------------------------------------------------------------------
* Determinazione VTWEG e ricerca ZCO_REVCDC_PR
*-----------------------------------------------------------------------

  IF cobl-kunnr CP 'ECOM*'.

    " Primo tentativo con DE
    lv_vtweg = 'DE'.

    SELECT SINGLE rcntr
      FROM zco_revcdc_pr
      WHERE werks = @cobl-werks
        AND vtweg = @lv_vtweg
      INTO @lv_rcntr.

    " Fallback su VTWEG del plant
    IF lv_rcntr IS INITIAL
       AND lv_vtweg_plant IS NOT INITIAL.

      lv_vtweg = lv_vtweg_plant.

      SELECT SINGLE rcntr
        FROM zco_revcdc_pr
        WHERE werks = @cobl-werks
          AND vtweg = @lv_vtweg
        INTO @lv_rcntr.

    ENDIF.

  ELSE.

    lv_vtweg = lv_vtweg_plant.

    IF lv_vtweg IS NOT INITIAL.

      SELECT SINGLE rcntr
        FROM zco_revcdc_pr
        WHERE werks = @cobl-werks
          AND vtweg = @lv_vtweg
        INTO @lv_rcntr.

    ENDIF.

  ENDIF.

*-----------------------------------------------------------------------
* Cache: WERKS + HKONT + VTWEG effettivamente utilizzato
*-----------------------------------------------------------------------
  READ TABLE st_copa ASSIGNING FIELD-SYMBOL(<fs_copa>)
       WITH KEY werks = cobl-werks
                hkont = cobl-hkont
                vtweg = lv_vtweg.

  IF sy-subrc = 0.

    IF <fs_copa>-rcntr IS NOT INITIAL.
      cobl-kostl = <fs_copa>-rcntr.
    ENDIF.

    RETURN.

  ENDIF.

*-----------------------------------------------------------------------
* Assegnazione Cost Center
*-----------------------------------------------------------------------
  IF lv_rcntr IS NOT INITIAL.
    cobl-kostl = lv_rcntr.
  ENDIF.

*-----------------------------------------------------------------------
* Salvataggio cache
*-----------------------------------------------------------------------
  CLEAR ls_copa.

  ls_copa-werks = cobl-werks.
  ls_copa-hkont = cobl-hkont.
  ls_copa-vtweg = lv_vtweg.
  ls_copa-rcntr = lv_rcntr.

  APPEND ls_copa TO st_copa.

ENDFORM.