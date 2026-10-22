*&---------------------------------------------------------------------*
*& Include          ZXVVFU04
*&---------------------------------------------------------------------*
data ls_e1wpz01 type e1wpz01.
data: ls_acdoca type acdoca.

if xaccit-hkont is not initial.


  call method zcl_fi_wpubon_idoc_handler=>get_instance
    receiving
      r_instance = data(ls_actual_instance).

  if ls_actual_instance is bound.

    call method ls_actual_instance->get_next_e1wpb02
      exporting
        i_posnr   = xvbrp-posnr
      receiving
        r_e1wpb02 = data(r_e1wpb02).

*   xaccit-xblnr = ls_e1wpz01-kassid+2(23) && r_e1wpz02-referenz1.
*   xaccit-zzreftran = r_e1wpz02-autorinr.
*   xaccit-sgtxt = r_e1wpz02-referenz2.
    xaccit-zuonr = xaccit-xref3 = r_e1wpb02-refbonnr.

  endif.

  call method zcl_fi_wputab_idoc_handler=>get_instance
    receiving
      r_instance = data(ls_actual_instance_wputab).

  if ls_actual_instance_wputab is bound.

    call method ls_actual_instance_wputab->get_next_e1wpz02
      exporting
        i_delete  = abap_false
        i_kschl   = xaccit-kschl
      importing
        e_e1wpz01 = ls_e1wpz01
      receiving
        r_e1wpz02 = data(r_e1wpz02).

    xaccit-xblnr = ls_e1wpz01-kassid+0(4) && r_e1wpz02-referenz1.
    xaccit-zzreftran = r_e1wpz02-autorinr.
    xaccit-sgtxt = r_e1wpz02-referenz2.
    xaccit-zuonr = r_e1wpz02-zuonr.

  endif.

* --------------------- Start PWC: DERIVAZIONI CODING BLOCK 03/2026 ---------------------------------------

  clear: ls_acdoca.
  ls_acdoca-racct = xaccit-hkont.
  ls_acdoca-werks = xaccit-werks.
  ls_acdoca-blart = xaccit-blart.
  ls_acdoca-rbukrs = xaccit-bukrs.
  ls_acdoca-awtyp = xaccit-awtyp.
  ls_acdoca-koart = xaccit-koart.
  ls_acdoca-rcntr = xaccit-kostl.

  call function 'ZFMCO_MAP_COBL'
    changing
      cs_acdoca = ls_acdoca.


  if xaccit-blart <> 'VB'.
    xaccit-zzbrand = ls_acdoca-zzbrand.
    xaccit-zzmarket = ls_acdoca-zzmarket.
  endif.

  xaccit-zzchannel = ls_acdoca-zzchannel.

  if xaccit-blart = 'VB'.
    xaccit-valut = xaccit-bldat.
  endif.

* --------------------- End PWC: DERIVAZIONI CODING BLOCK 03/2026 ---------------------------------------
endif.