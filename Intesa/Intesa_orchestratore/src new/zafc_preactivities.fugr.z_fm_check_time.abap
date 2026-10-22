FUNCTION z_fm_check_time .
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IS_STEP) TYPE  ZAFC_STEP
*"     VALUE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     VALUE(EV_STATUS) TYPE  ABAP_BOOL
*"     VALUE(EV_MESSAGE) TYPE  ZAFC_DE_MESSAGE
*"----------------------------------------------------------------------

*--------------------------------------------------------------------*
  DATA(ls_task) = zcl_afc_db=>get_task( iv_id_transazione = is_step-zid_transazione
                                        iv_id_task        = is_step-zid_task    ).
  IF ls_task IS INITIAL.
    ev_status = abap_false.
    EXIT.
  ENDIF.

  SELECT SINGLE *
    FROM zafc_lentity
      INTO @DATA(ls_lentity)
      WHERE zlentity = @is_step-zlentity.
  CHECK sy-subrc IS INITIAL.

*  DATA(lv_bukrs) = |Y{ ls_lentity-bukrs }|.
  DATA(lv_bukrs2) = |Y{ ls_lentity-bukrs2 }|.

  "ZTB_TIME_CFG - controllare la logica per l'update
  PERFORM read_update_ztb_time_cfg USING is_cust-z_f_update_time_cfg
                                         ls_lentity-zcompanybr2
                                         ls_task-zperiodo
                                CHANGING ev_status
                                         ev_message.
  CHECK ev_status = abap_true.

  "ZTB_FILTER_EXPR - a DB c'è la tabella ZTB_FILTER_EXPRT
  PERFORM read_update USING is_cust-z_f_update_filter_expr
                            'ZTB_FILTER_EXPRT'
                            ls_lentity-zcompanybr2
                            ls_task-zperiodo
                   CHANGING ev_status
                            ev_message.
  CHECK ev_status = abap_true.

  "ZTB_APPL_IF17_00 - quale valore per ZSCENARIO ?
  PERFORM read_update USING is_cust-z_f_update_if17_00
                          'ZTB_APPL_IF17_00'
                          lv_bukrs2
                          ls_task-zperiodo
                 CHANGING ev_status
                          ev_message.
  CHECK ev_status = abap_true.

  "ZTB_APPL_PAPM_01 quale valore per ZSCENARIO ?
  PERFORM read_update USING is_cust-z_f_update_papm_01
                          'ZTB_APPL_PAPM_01'
                          lv_bukrs2
                          ls_task-zperiodo
                 CHANGING ev_status
                          ev_message.
  CHECK ev_status = abap_true.

  "TVARVC - a DB vedo la varibile ZPERIODO , chiedere conferma
  PERFORM read_update USING is_cust-z_f_update_tvarc
                           'TVARVC'
                           is_step-zlentity
                           ls_task-zperiodo
                  CHANGING ev_status
                           ev_message.
  CHECK ev_status = abap_true.

  PERFORM read_update USING is_cust-z_f_update_filter_data
                           'ZTB_FILTER_DATA'
*                           is_step-zlentity  "da vedere
                           lv_bukrs2
                           ls_task-zperiodo
                  CHANGING ev_status
                           ev_message.
  CHECK ev_status = abap_true.

ENDFUNCTION.

FORM read_update USING uv_opt uv_tabname uv_lentity uv_period CHANGING cv_result cv_message.

  DATA: lv_where     TYPE string,
        lv_set       TYPE string,
        lv_where_upd TYPE string.

  cv_result = abap_true.

  CASE uv_tabname.
    WHEN 'ZTB_FILTER_EXPRT' OR 'ZTB_APPL_IF17_00' OR 'ZTB_APPL_PAPM_01' OR 'ZTB_FILTER_DATA'.
      lv_where     = | ZIO_LEGEN = '{ uv_lentity }' AND PERIODO_ELAB = { uv_period }|.
      lv_where_upd = | ZIO_LEGEN = '{ uv_lentity }' |.
      lv_set       = | PERIODO_ELAB = '{ uv_period }'|.
    WHEN 'TVARVC'.
*      lv_where     = | NAME = 'ZPERIOD' AND LOW = { uv_period }|.
*      lv_where_upd = | NAME = 'ZPERIOD' |.
*      lv_set       = | LOW = '{ uv_period }'|.
*     Lettura/Aggiornamento TVARVC
      PERFORM read_update_tvarvc USING uv_opt uv_period
                                 CHANGING cv_result cv_message.
      RETURN.
    WHEN OTHERS.
      EXIT.
  ENDCASE.

  CASE uv_opt.
    WHEN 'R'.
      SELECT COUNT(*)
        FROM (uv_tabname)
          WHERE (lv_where).

      IF sy-dbcnt = 0.
        cv_result = abap_false.
        MESSAGE e011(zafc_msg) WITH uv_tabname uv_period INTO cv_message.
      ENDIF.

    WHEN 'U'.
      TRY.
          UPDATE (uv_tabname) SET (lv_set) WHERE (lv_where_upd).
          IF sy-subrc <> 0.
            cv_result = abap_false.
            MESSAGE e012(zafc_msg) WITH uv_tabname INTO cv_message.
          ENDIF.
        CATCH cx_root.
          cv_result = abap_false.
          MESSAGE e012(zafc_msg) WITH uv_tabname INTO cv_message.
      ENDTRY.
    WHEN OTHERS.
      EXIT.
  ENDCASE.

ENDFORM.


FORM read_update_ztb_time_cfg USING uv_opt uv_lentity uv_period CHANGING cv_result cv_message.
  SELECT SINGLE *
    FROM ztb_time_cfg
      INTO @DATA(ls_cfg)
           WHERE zlentity      = @uv_lentity
             AND zflag         = @space.
*           and zclose_period = @uv_period.

  cv_result = abap_true.
  CASE uv_opt.
    WHEN 'R'.
      IF ls_cfg-zclose_period <> uv_period.
        cv_result = abap_false.
        MESSAGE e011(zafc_msg) WITH 'ZTB_TIME_CFG' uv_period INTO cv_message.
      ENDIF.
    WHEN 'U'.
      IF ls_cfg-zclose_period <> uv_period AND ls_cfg IS NOT INITIAL.
        ls_cfg-zflag = abap_true.
        UPDATE ztb_time_cfg FROM ls_cfg.
        IF sy-subrc = 0.
          ls_cfg-zclose_period = uv_period.
          ls_cfg-zdate_elab = sy-datum.
          CLEAR ls_cfg-zflag.
          TRY.
              INSERT ztb_time_cfg FROM ls_cfg.
              IF sy-subrc <> 0.
                cv_result = abap_false.
                MESSAGE e012(zafc_msg) WITH 'ZTB_TIME_CFG' INTO cv_message.
              ENDIF.
            CATCH cx_root.
              cv_result = abap_false.
              MESSAGE e012(zafc_msg) WITH 'ZTB_TIME_CFG' INTO cv_message.
          ENDTRY.

        ENDIF.
      ENDIF.
    WHEN OTHERS.
      EXIT.
  ENDCASE.


ENDFORM.
FORM read_update_tvarvc USING uv_opt uv_period CHANGING cv_result cv_message.

  DATA:
    lv_period    TYPE char6,
    lv_year      TYPE char4,
    lv_month     TYPE char2,
    lv_date_from TYPE d,
    lv_date_to   TYPE d,
    lv_from      TYPE char8,
    lv_to        TYPE char8.

  cv_result = abap_true.
  CLEAR cv_message.

  lv_period = uv_period.

* Il periodo deve essere nel formato YYYYMM
  IF strlen( lv_period ) <> 6.
    cv_result = abap_false.
    cv_message = |Periodo non valido: { lv_period }. Formato atteso YYYYMM|.
    RETURN.
  ENDIF.

  lv_year  = lv_period+0(4).
  lv_month = lv_period+4(2).

* Controllo mese
  IF lv_month < '01' OR lv_month > '12'.
    cv_result = abap_false.
    cv_message = |Mese non valido nel periodo { lv_period }|.
    RETURN.
  ENDIF.

  "Data iniziale del mese
  lv_date_from = |{ lv_year }{ lv_month }01|.

  CALL FUNCTION 'SN_LAST_DAY_OF_MONTH'
    EXPORTING
      day_in       = lv_date_from
    IMPORTING
      end_of_month = lv_date_to.

  IF sy-subrc <> 0.
    cv_result = abap_false.
    cv_message = |Impossibile calcolare LE DATE del periodo { lv_period }|.
    RETURN.
  ENDIF.

  lv_from = lv_date_from.
  lv_to   = lv_date_to.

  CASE uv_opt.

    WHEN 'R'.
      PERFORM check_tvarvc_value USING 'ZPERIOD'
            lv_period
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM check_tvarvc_value USING 'ZPERIOD_MONTH'
            lv_month
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM check_tvarvc_value USING 'ZPERIOD_YEAR'
            lv_year
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM check_tvarvc_value USING 'ZPERIOD_FROM'
            lv_from
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM check_tvarvc_value USING 'ZPERIOD_TO'
            lv_to
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      "Controllo dell'intervallo
      SELECT SINGLE low, high
      FROM tvarvc
      WHERE name = 'ZPERIOD_RANGE'
      INTO (@DATA(lv_range_low), @DATA(lv_range_high)).

      IF sy-subrc <> 0 OR lv_range_low  <> lv_from OR lv_range_high <> lv_to.
        cv_result = abap_false.
        cv_message = |TVARVC ZPERIOD_RANGE non coerente con il periodo { lv_period }|.
      ENDIF.

    WHEN 'U'.

      PERFORM update_tvarvc_value USING 'ZPERIOD'
            lv_period
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM update_tvarvc_value USING 'ZPERIOD_MONTH'
            lv_month
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM update_tvarvc_value USING 'ZPERIOD_YEAR'
            lv_year
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM update_tvarvc_value USING 'ZPERIOD_FROM'
            lv_from
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      PERFORM update_tvarvc_value USING 'ZPERIOD_TO'
            lv_to
      CHANGING cv_result
        cv_message.
      CHECK cv_result = abap_true.

      "Aggiornamento dell'intervallo
      UPDATE tvarvc
      SET sign = 'I',
      opti = 'BT',
      low  = @lv_from,
      high = @lv_to
      WHERE name = 'ZPERIOD_RANGE'.

      IF sy-subrc <> 0 OR sy-dbcnt = 0.
        cv_result = abap_false.
        cv_message = |Variabile TVARVC ZPERIOD_RANGE non trovata O non aggiornata|.
      ENDIF.

    WHEN OTHERS.
      RETURN.

  ENDCASE.

ENDFORM.

FORM check_tvarvc_value USING uv_name uv_value
                        CHANGING cv_result cv_message.

  DATA lv_value TYPE char45.

  lv_value = uv_value.

  SELECT SINGLE low
  FROM tvarvc
  INTO @DATA(lv_low)
        WHERE name = @uv_name.

  IF sy-subrc <> 0 OR lv_low <> lv_value.
    cv_result = abap_false.
    cv_message = |TVARVC { uv_name } non valorizzata correttamente. Valore atteso: { lv_value }|.
  ENDIF.

ENDFORM.

FORM update_tvarvc_value USING uv_name uv_value
                         CHANGING cv_result cv_message.

  DATA lv_value TYPE char45.

  lv_value = uv_value.

  UPDATE tvarvc
  SET low = @lv_value
  WHERE name = @uv_name.

  IF sy-subrc <> 0.
    cv_result = abap_false.
    cv_message = |Variabile TVARVC { uv_name } non trovata O non aggiornata|.
  ENDIF.

ENDFORM.
