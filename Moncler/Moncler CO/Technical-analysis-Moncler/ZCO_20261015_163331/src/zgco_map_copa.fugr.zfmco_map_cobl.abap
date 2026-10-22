FUNCTION zfmco_map_cobl.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"----------------------------------------------------------------------
  DATA: ls_req_dim TYPE zgl_req_dim,
        ls_def_dim TYPE zgl_def_dim,
        lv_type    TYPE char10,
        lv_check   TYPE ddbool_d.



  CALL FUNCTION 'ZFMCO_CHECK'
    EXPORTING
      is_acdoca   = cs_acdoca
    IMPORTING
      ev_check_ok = lv_check.

  CHECK lv_check = abap_true.

*  Estraiamo dalla REQ_DIM profilata per company code e poi generica
  SELECT SINGLE *
    FROM zcds_req_dim( p_bukrs = @cs_acdoca-rbukrs,
                       p_racct = @cs_acdoca-racct )
      INTO CORRESPONDING FIELDS OF @ls_req_dim.
  DATA(lv_subrc_req) = sy-subrc.

*  Estraiamo dalla DEF_DIM profilata per company code e poi generica
  SELECT SINGLE *
    FROM zcds_def_dim( p_bukrs = @cs_acdoca-rbukrs,
                       p_racct = @cs_acdoca-racct )
      INTO CORRESPONDING FIELDS OF @ls_def_dim.

*  Identifichiamo la tipologia di conto
  CALL FUNCTION 'ZFMCO_GET_ACC_TYPE'
    IMPORTING
      ev_type   = lv_type
    CHANGING
      cs_acdoca = cs_acdoca.

*  Calcoliamo le derivazioni a seconda della tipologia di conto
  CASE lv_type.
    WHEN 'RIC_DS'.
      CALL FUNCTION 'ZFMCO_RIC_DS_CONS_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'RIC'.
      CALL FUNCTION 'ZFMCO_RIC_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'COGS_DS'.
      CALL FUNCTION 'ZFMCO_COGS_DS_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'PO_TP'.
      CALL FUNCTION 'ZFMCO_PO_TP_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'CP'.
      CALL FUNCTION 'ZFMCO_CP_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'RIC_IC'.
      CALL FUNCTION 'ZFMCO_RIC_IC_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'COGS_IC'.
      CALL FUNCTION 'ZFMCO_COGS_IC_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'PO_IC'.
      CALL FUNCTION 'ZFMCO_PO_IC_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'BK'.
      CALL FUNCTION 'ZFMCO_BANK_DERIV'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'HK_35'.
      CALL FUNCTION 'ZFMCO_HK_35'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'HK_6'.
      CALL FUNCTION 'ZFMCO_HK_6'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN 'Z'.
      CALL FUNCTION 'ZFMCO_Z'
        EXPORTING
          is_req_dim = ls_req_dim
          is_def_dim = ls_def_dim
        CHANGING
          cs_acdoca  = cs_acdoca.
    WHEN OTHERS.
  ENDCASE.

*--------------------------------------
* @FB - 20260105
* Logiche Post Derivazione*
*--------------------------------------
  IF lv_subrc_req = 0.
    IF lv_type IS NOT INITIAL .
      IF ls_req_dim-zzchannel = abap_true.


        DESCRIBE FIELD cs_acdoca-zzchannel LENGTH DATA(lv_len_chan) IN CHARACTER MODE.
        SELECT SINGLE @abap_true
          INTO @DATA(lv_fnd_chan)
            FROM zca_channel
              WHERE zzchannel = @cs_acdoca-zzchannel.

        IF cs_acdoca-zzchannel IS INITIAL OR lv_len_chan < 7.
          cs_acdoca-zzchannel = 'R000000'.
        ELSEIF lv_len_chan = 7 AND lv_fnd_chan IS INITIAL.
          cs_acdoca-zzchannel = 'RD00001'.
        ENDIF.
      ENDIF.
      IF ls_req_dim-zzline = abap_true.
        DATA: ls_ca_line TYPE zca_line.
        DESCRIBE FIELD cs_acdoca-zzline LENGTH DATA(lv_len_line) IN CHARACTER MODE.
        SELECT SINGLE @abap_true
          INTO @DATA(lv_fnd_line)
            FROM zca_line
              WHERE zzline = @cs_acdoca-zzline.

        IF ( cs_acdoca-zzline IS INITIAL OR lv_len_line < 8 ) AND lv_type <> 'BK'.
          cs_acdoca-zzline = '01ZZZZZZ'.
        ELSEIF lv_len_line = 8 AND lv_fnd_line IS INITIAL AND lv_type <> 'BK'.
          CLEAR ls_ca_line.
          ls_ca_line-zzline = cs_acdoca-zzline.
          MODIFY zca_line FROM ls_ca_line.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFUNCTION.
