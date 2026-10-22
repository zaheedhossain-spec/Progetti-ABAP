FUNCTION zfmco_plnprice.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_TEST) TYPE  XFELD OPTIONAL
*"     VALUE(IV_DAILY) TYPE  CHAR1 OPTIONAL
*"     VALUE(IV_FREE_TASKS) TYPE  INT4
*"     VALUE(IV_MODE) TYPE  CHAR1 OPTIONAL
*"  TABLES
*"      T_ROWS TYPE  ZTCO_PLNPRICE
*"  CHANGING
*"     VALUE(CS_RETURN) TYPE  ZTCO_PLNPRICELOG
*"----------------------------------------------------------------------
  DATA: lt_return TYPE TABLE OF ztco_plnpricelog.
  LOOP AT t_rows INTO DATA(ls_row).
    DATA(lv_date)       = ls_row-zpld1.
    cs_return-mandt     = sy-mandt.
    cs_return-bukrs     = ls_row-bukrs.
    cs_return-execdatum = sy-datum.
    cs_return-proccount = iv_free_tasks.
    cs_return-idrun     = ls_row-idrun.

    PERFORM execute_bapi USING      ls_row-bwkey
                                    ls_row-matnr
                                    ls_row-zplnprc
                                    lv_date
                                    iv_test
                                    iv_daily "z1 daily z2 montly
                                    iv_mode
                                    CHANGING cs_return.
    APPEND cs_return TO lt_return.
  ENDLOOP.

  MODIFY ztco_plnpricelog FROM TABLE lt_return.
  COMMIT WORK AND WAIT.
ENDFUNCTION.

FORM execute_bapi USING iv_bwkey     TYPE bwkey
                        iv_matnr     TYPE matnr
                        iv_zplnprc   TYPE dzplp1
                        iv_pld1      TYPE sy-datum
                        iv_test      TYPE xfeld
                        iv_daily     TYPE xfeld
                        iv_mode      TYPE char1
                  CHANGING cs_return TYPE ztco_plnpricelog.

  DATA: ls_headdata       TYPE bapie1mathead,
        li_valuationdata  TYPE STANDARD TABLE OF bapie1mbewrt,
        li_valuationdatax TYPE STANDARD TABLE OF bapie1mbewrtx,
        ls_plantdata      TYPE bapie1marcrt,
        lt_plantdata      TYPE TABLE OF bapie1marcrt,
        ls_plantdatax     TYPE bapie1marcrtx,
        lt_plantdatax     TYPE TABLE OF bapie1marcrtx,
        ls_bapi_return    TYPE bapireturn1.

  CLEAR: ls_headdata, ls_bapi_return.
  REFRESH: li_valuationdata, li_valuationdatax.

  " Fill valuation data
  APPEND VALUE #( function      = '004'
                  val_area      = iv_bwkey
                  val_type      = ''
                  material_long = iv_matnr
                  plndprice1    = iv_zplnprc
                  plndprdate1   = iv_pld1 ) TO li_valuationdata.

  " Fill valuation data X (fields to update)
  APPEND VALUE #( function      = '004'
                  val_area      = iv_bwkey
                  val_type      = ''
                  material_long = iv_matnr
                  plndprice1    = abap_true
                  plndprdate1   = abap_true ) TO li_valuationdatax.


  " Fill header data
  ls_headdata-function      = '004'.
  ls_headdata-material_long = iv_matnr.
  ls_headdata-logst_view    = abap_true.
  ls_headdata-no_change_doc = abap_true.
  ls_headdata-no_appl_log   = abap_true.


  ls_plantdata-function = '004'.
  ls_plantdata-plant = iv_bwkey.
  ls_plantdata-material_long = iv_matnr.
  IF iv_mode <> 'T' AND iv_daily <> 'A'. " A = all materials
    ls_plantdata-pur_status = COND #( WHEN iv_daily = 'D' THEN 'Z1' ELSE 'Z2'). "Z01 DAILY Z02 MONTHLY
  ENDIF.
  ls_plantdatax-function = '004'.
  ls_plantdatax-plant = iv_bwkey.
  ls_plantdatax-material_long = iv_matnr.
  ls_plantdatax-pur_status = abap_true.
  APPEND ls_plantdata TO lt_plantdata.
  APPEND ls_plantdatax TO lt_plantdatax.

  cs_return-timemod = sy-uzeit.

  " Call BAPI
  TRY.
      CALL FUNCTION 'BAPI_MATERIAL_MAINTAINDATA_RT'
        EXPORTING
          headdata       = ls_headdata
        IMPORTING
          return         = ls_bapi_return
        TABLES
          plantdata      = lt_plantdata
          plantdatax     = lt_plantdatax
          valuationdata  = li_valuationdata
          valuationdatax = li_valuationdatax
        EXCEPTIONS
          OTHERS         = 99.

      " If error, rollback
      IF ls_bapi_return-type CA 'AEX' OR iv_test = abap_true.
        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
      ELSE.
        " Commit if no error
        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
          EXPORTING
            wait = abap_true.
      ENDIF.
    CATCH cx_root INTO DATA(ls_ex).
      ls_bapi_return-type = 'E'.
      ls_bapi_return-message = ls_ex->get_text( ).

  ENDTRY.
  " Fill custom return structure
  cs_return-werks   = iv_bwkey.       " plant same as valuation area
  cs_return-matnr   = iv_matnr.
  cs_return-zpld1   = iv_pld1.

  cs_return-plp1    = iv_zplnprc.
  cs_return-status  = ls_bapi_return-type.
  cs_return-message = ls_bapi_return-message.
  cs_return-test    = iv_test. "test mode


  cs_return-timemodend = sy-uzeit.
  cs_return-deltatime = cs_return-timemodend - cs_return-timemod.
ENDFORM.
