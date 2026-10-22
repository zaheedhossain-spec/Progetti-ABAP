FUNCTION zfmco_check.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_ACDOCA) TYPE  ACDOCA
*"  EXPORTING
*"     REFERENCE(EV_CHECK_OK) TYPE  DDBOOL_D
*"----------------------------------------------------------------------


*  STATICS sv_werks TYPE werks_d.
*  STATICS sv_bukrs TYPE bukrs.
*  STATICS sv_bukrs TYPE bukrs.

  ev_check_ok = abap_true.



*     1) COBL-BUKRS deve essere compatibile con il set ZCO_COCODE_ENSEMBLE; se no uscire completamente dalla exit
  SELECT SINGLE setname, valfrom
  FROM setleaf
    WHERE setname = 'ZCO_COCODE_ENSEMBLE'
      AND valfrom <= @is_acdoca-rbukrs
      AND valto   >= @is_acdoca-rbukrs
        INTO @DATA(ls_cocode_tab).

  IF sy-subrc <> 0.
    ev_check_ok = abap_false.
    EXIT.
  ENDIF.


*  IF ( is_acdoca-rbukrs = 'C001' AND is_acdoca-werks <> 'MIT0' ) OR ( is_acdoca-rbukrs = 'S086' AND is_acdoca-werks <> 'SIT0' ).
*    ev_check_ok = abap_false.
*    EXIT.
*  ENDIF.

*  2) COBL- AWTYP deve essere compatibile con il set ZCO_ AWTYP_ENSEMBLE; se no uscire completamente dalla exit

  SELECT SINGLE setname, valfrom
  FROM setleaf
    WHERE setname = 'ZCO_AWTYP_ENSEMBLE'
      AND valfrom <= @is_acdoca-awtyp
      AND valto   >= @is_acdoca-awtyp
        INTO @DATA(ls_awtyp_tab).

  IF sy-subrc <> 0.
    ev_check_ok = abap_false.
    EXIT.
  ENDIF.

**  3) COBL-WERKS se i plant sono dentro al set ZCO_WERKS_R1 o anche se è blank (per società S086 e C001) è da uscire completamente dalla exit, altrimenti si avanti
*  IF is_acdoca-werks is INITIAL AND ( is_acdoca-rbukrs = 'C001'  OR is_acdoca-rbukrs = 'S086' ).
*    ev_check_ok = abap_false.
*    EXIT.
*  ENDIF.


  SELECT SINGLE setname, valfrom
  FROM setleaf
    WHERE setname = 'ZCO_WERKS_R1'
      AND valfrom <= @is_acdoca-werks
      AND valto   >= @is_acdoca-werks
        INTO @DATA(ls_werks_tab).

  IF sy-subrc = 0.
    ev_check_ok = abap_false.
    EXIT.
  ENDIF.

*  4) COBL-KTOSL, se questo valore è uguale a “KBS” uscire completamente dalla exit

*  IF is_acdoca-ktosl = 'KBS'.
*    ev_check_ok = abap_false.
*    EXIT.
*  ENDIF.

*  5) COBL_RACCT, questo valore è dentro al range Z7650701- Z7650899 allora ok, altrimenti skippa la sostituzione

*  IF is_acdoca-racct < 'Z7650701' or is_acdoca-racct > 'Z7650899'.
*    ev_check_ok = abap_false.
*    EXIT.
*  ENDIF.

ENDFUNCTION.
