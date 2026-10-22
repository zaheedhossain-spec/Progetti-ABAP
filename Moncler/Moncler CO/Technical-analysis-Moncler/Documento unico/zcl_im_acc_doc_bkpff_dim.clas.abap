class ZCL_IM_ACC_DOC_BKPFF_DIM definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_EX_ACC_DOCUMENT .
protected section.
private section.
ENDCLASS.



CLASS ZCL_IM_ACC_DOC_BKPFF_DIM IMPLEMENTATION.


  METHOD if_ex_acc_document~change.

    FIELD-SYMBOLS: <fs_accit> TYPE accit.

    DATA: ls_extension TYPE LINE OF bapiparex_tab_ac.
*          ls_accit     TYPE LINE OF accit_tab.
*          ls_dim       TYPE         ci_cobl,
*          lv_ktopl     TYPE         ktopl,
*          lv_gvtyp     TYPE         gvtyp,
*          lv_index     LIKE         sy-tabix.

    LOOP AT c_extension2 INTO ls_extension
      WHERE structure = 'CI_COBL'.
      IF ls_extension-valuepart1 IS NOT INITIAL.
        READ TABLE c_accit ASSIGNING <fs_accit>
                     WITH KEY posnr = ls_extension-valuepart1(10).
        IF sy-subrc EQ 0.
          <fs_accit>-zzline     = ls_extension-valuepart1+10(8).
          <fs_accit>-zzchannel  = ls_extension-valuepart1+18(7).
          <fs_accit>-zzseason   = ls_extension-valuepart1+25(5).
          <fs_accit>-zzsalestyp = ls_extension-valuepart1+30(2).
          <fs_accit>-zzmarket   = ls_extension-valuepart1+32(2).
          <fs_accit>-zzbrand    = ls_extension-valuepart1+34(2).
          <fs_accit>-paobjnr    = ls_extension-valuepart1+36(10).
          <fs_accit>-zzlifnr    = ls_extension-valuepart1+46(10).
          <fs_accit>-zzkunnr    = ls_extension-valuepart1+56(10).

        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  method IF_EX_ACC_DOCUMENT~FILL_ACCIT.
  endmethod.
ENDCLASS.
