
TYPES : tt_mat_stat TYPE TABLE of ztco_mat_status,
        tt_log   TYPE TABLE of ztco_plnpricelog.
FUNCTION zfmco_plnprice_res_stat.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_DAILY) TYPE  XFELD OPTIONAL
*"  TABLES
*"      T_ROWS STRUCTURE  ZTCO_MAT_STATUS
*"      T_RETURN STRUCTURE  ZTCO_PLNPRICELOG OPTIONAL
*"----------------------------------------------------------------------
  DATA: lt_rows_grp TYPE tt_mat_stat.

  LOOP AT t_rows INTO DATA(ls_row_grp)
    GROUP BY ( matnr = ls_row_grp-matnr ) INTO DATA(ls_group).

    CLEAR lt_rows_grp.
    LOOP AT GROUP ls_group INTO DATA(ls_row).
      APPEND ls_row TO lt_rows_grp.
    ENDLOOP.

    PERFORM execute_bapi_stat USING iv_daily
                                    lt_rows_grp
                              CHANGING t_return[].
  ENDLOOP.
*
*  MODIFY ztco_plnpricelog FROM TABLE t_return[].
ENDFUNCTION.

FORM execute_bapi_stat USING    iv_daily     TYPE xfeld
                                lt_rows      TYPE tt_mat_stat
                       CHANGING ct_return    TYPE tt_log.

  DATA: ls_headdata    TYPE bapie1mathead,
        ls_plantdata   TYPE bapie1marcrt,
        lt_plantdata   TYPE TABLE OF bapie1marcrt,
        ls_plantdatax  TYPE bapie1marcrtx,
        lt_plantdatax  TYPE TABLE OF bapie1marcrtx,
        ls_bapi_return TYPE bapireturn1,
        ls_return      TYPE ztco_plnpricelog.

  CLEAR: ls_headdata, ls_bapi_return.

  LOOP AT lt_rows INTO DATA(ls_row).

    IF ls_headdata-material_long IS INITIAL.
      ls_headdata-function      = '004'.
      ls_headdata-material_long = ls_row-matnr.
      ls_headdata-logst_view    = abap_true.
      ls_headdata-no_change_doc = abap_true.
      ls_headdata-no_appl_log   = abap_true.
    ENDIF.

    ls_plantdata-function      = '004'.
    ls_plantdata-plant         = ls_row-werks.
    ls_plantdata-material_long = ls_row-matnr.
    ls_plantdata-pur_status    = COND #( WHEN iv_daily = abap_true THEN '' ELSE '' ).
    APPEND ls_plantdata TO lt_plantdata.

    ls_plantdatax-function      = '004'.
    ls_plantdatax-plant         = ls_row-werks.
    ls_plantdatax-material_long = ls_row-matnr.
    ls_plantdatax-pur_status    = abap_true.
    APPEND ls_plantdatax TO lt_plantdatax.

  ENDLOOP.

  CALL FUNCTION 'BAPI_MATERIAL_MAINTAINDATA_RT'
    EXPORTING
      headdata   = ls_headdata
    IMPORTING
      return     = ls_bapi_return
    TABLES
      plantdata  = lt_plantdata
      plantdatax = lt_plantdatax.

  IF ls_bapi_return-type CA 'AEX'.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  ELSE.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
      EXPORTING
        wait = abap_true.
  ENDIF.

  LOOP AT lt_rows INTO DATA(ls_row_ret).
    CLEAR ls_return.
    ls_return-werks   = ls_row_ret-werks.
    ls_return-matnr   = ls_row_ret-matnr.
    ls_return-timemod = sy-uzeit.
    ls_return-status  = ls_bapi_return-type.
    ls_return-message = ls_bapi_return-message.
    APPEND ls_return TO ct_return.
  ENDLOOP.

ENDFORM.
