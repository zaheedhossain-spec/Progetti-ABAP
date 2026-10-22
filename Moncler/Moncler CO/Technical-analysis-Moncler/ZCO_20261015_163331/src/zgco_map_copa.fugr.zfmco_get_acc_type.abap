FUNCTION zfmco_get_acc_type.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  EXPORTING
*"     REFERENCE(EV_TYPE) TYPE  CHAR10
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"----------------------------------------------------------------------

  DATA: ls_set TYPE setleaf.

*-------------------- Conti specifici ------------------------------------------------------
  IF cs_acdoca-racct = '0003560003' OR cs_acdoca-racct = '0003560005'.
    ev_type = 'HK_35'.
    EXIT.
  ENDIF.

  IF cs_acdoca-racct = '0003568006'.
    ev_type = 'HK_6'.
    EXIT.
  ENDIF.

  IF cs_acdoca-racct = 'Z7990701' AND cs_acdoca-rbukrs = 'C001'.
    ev_type = 'Z'.
    EXIT.
  ENDIF.

"fix ddb
*  IF cs_acdoca-racct = 'Z1310701' AND cs_acdoca-rbukrs = 'S087'.

*    ev_type = 'Z'.
*    EXIT.
*  ENDIF.

*end fix
*-------------------- Conto Ricavo-Returns Direct Sales/Concessions ------------------------------------------------------
*  STATICS st_set TYPE TABLE OF setnamenew.
*  IF st_set IS INITIAL.
  "SETLEAF
  SELECT DISTINCT *
    FROM zcds_acc_type_basic( p_racct = @cs_acdoca-racct )
      INTO TABLE @DATA(lt_set).
*  ENDIF.

  IF lt_set[] IS NOT INITIAL.
    READ TABLE lt_set WITH KEY setname = 'ZCO_DRREV_TAB' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0 AND cs_acdoca-rassc IS INITIAL AND cs_acdoca-blart = 'VA'.
      ev_type = 'RIC_DS'.
      EXIT.
*-------------------- Conto Ricavo-Returns No Direct Sales/Concessions ------------------------------------------------------
    ELSEIF sy-subrc = 0 AND cs_acdoca-rassc IS INITIAL AND cs_acdoca-blart <> 'VA'.
      ev_type = 'RIC'.
      EXIT.
    ENDIF.

*-------------------- Conto COGS Direct Sales ------------------------------------------------------
    READ TABLE lt_set WITH KEY setname = 'ZCO_COGS_TAB' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0 AND cs_acdoca-rassc IS INITIAL.
      ev_type = 'COGS_DS'.
      EXIT.
    ENDIF.

*-------------------- Conto Acquisto TP Stock /No Shoppable ------------------------------------------------------
    READ TABLE lt_set WITH KEY setname = 'ZCO_PURCH_TAB' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0 AND cs_acdoca-rassc IS INITIAL.
      ev_type = 'PO_TP'.
      EXIT.
    ENDIF.

  ENDIF.
*-------------------- Conto Patrimoniale  ------------------------------------------------------
  DATA: ls_req_dim TYPE zgl_req_dim.

  SELECT SINGLE *
    FROM zcds_ska1( p_bukrs = @cs_acdoca-rbukrs,
                    p_racct = @cs_acdoca-racct )
      INTO @DATA(ls_ska1).

  IF ls_ska1-hkont_low IS NOT INITIAL AND cs_acdoca-racct(1) <> 'Z' AND ls_ska1-xbilk = abap_true.    "ls_ska1_pl-xbilk = 'X'.
    ev_type = 'CP'.
    EXIT.
  ENDIF.

  IF lt_set[] IS NOT INITIAL.
*-------------------- Conto Ricavo IC ------------------------------------------------------
    READ TABLE lt_set WITH KEY setname = 'ZCO_DRREV_TAB' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0 AND cs_acdoca-rassc IS NOT INITIAL AND cs_acdoca-blart <> 'VA'.
      ev_type = 'RIC_IC'.
      EXIT.
    ENDIF.

*-------------------- Conto COGS IC ------------------------------------------------------
    READ TABLE lt_set WITH KEY setname = 'ZCO_COGS_TAB' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0 AND cs_acdoca-rassc IS NOT INITIAL.
      ev_type = 'COGS_IC'.
      EXIT.
    ENDIF.

*-------------------- Conto Acquisto IC ------------------------------------------------------
    READ TABLE lt_set WITH KEY setname = 'ZCO_PURCH_TAB' TRANSPORTING NO FIELDS.
    IF sy-subrc = 0 AND cs_acdoca-rassc IS NOT INITIAL.
      ev_type = 'PO_IC'.
      EXIT.
    ENDIF.

  ENDIF.

*-------------------- Conto Banca ------------------------------------------------------
  IF cs_acdoca-blart = 'VB' AND cs_acdoca-awtyp = 'VBRK'.
    ev_type = 'BK'.
    EXIT.
  ENDIF.

ENDFUNCTION.
