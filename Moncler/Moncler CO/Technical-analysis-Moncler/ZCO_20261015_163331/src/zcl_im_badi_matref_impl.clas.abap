class ZCL_IM_BADI_MATREF_IMPL definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_EX_MATERIAL_REFERENCE .
protected section.
private section.
ENDCLASS.



CLASS ZCL_IM_BADI_MATREF_IMPL IMPLEMENTATION.


  METHOD if_ex_material_reference~create_material.
*---------------begin of of pwc-ddb 22.08.2025 16:50:24----------
    SELECT SINGLE bklas
      FROM mbew
        INTO @DATA(lv_bklas)
          WHERE matnr EQ @i_marc-matnr.
    IF i_marc-prctr IS INITIAL.
      SELECT SINGLE prctr
        FROM zco_mtrmst
          WHERE werks = @i_marc-werks
            AND bklas = @lv_bklas
            AND mtart = @space
            INTO @e_marcu-prctr.
    ENDIF.
*---------------End of    PWC-DDB 22.08.2025 16:50:24------------
  ENDMETHOD.
ENDCLASS.
