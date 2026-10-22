FUNCTION ZFMCO_PLNPRICE_SKU.
*"--------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_TEST) TYPE  XFELD OPTIONAL
*"     VALUE(IV_DAILY) TYPE  CHAR1 OPTIONAL
*"     VALUE(IV_FREE_TASKS) TYPE  INT4
*"     VALUE(IV_MODE) TYPE  CHAR1 OPTIONAL
*"  TABLES
*"      T_ROWS TYPE  ZTCO_PLNPRICE
*"      CT_RETURN STRUCTURE  ZTCO_PLNPRICELOG
*"--------------------------------------------------------------------

    DATA: lt_return      TYPE tt_return,
          lt_plnpricelog TYPE tt_return,
          lt_price       TYPE ztco_plnprice,
          ls_price       TYPE zsco_plnprice,
          cs_return      TYPE ztco_plnpricelog.

    SORT t_rows BY matnr.
    LOOP AT t_rows INTO DATA(ls_rows)
      GROUP BY ( matnr = ls_rows-matnr ) INTO DATA(ls_group).
      LOOP AT GROUP ls_group ASSIGNING FIELD-SYMBOL(<fs_matnr>).
        DATA(lv_date)       = <fs_matnr>-zpld1.
        cs_return-mandt     = sy-mandt.
        cs_return-bukrs     = <fs_matnr>-bukrs.
        cs_return-execdatum = sy-datum.
        cs_return-proccount = iv_free_tasks.
        cs_return-idrun     = <fs_matnr>-idrun.
        cs_return-werks     = <fs_matnr>-bwkey.
        cs_return-matnr     = <fs_matnr>-matnr.
        cs_return-plp1      = <fs_matnr>-zplnprc.
        cs_return-zpld1     = lv_date.

        APPEND cs_return TO lt_return.

        ls_price-bwkey   = <fs_matnr>-bwkey.
        ls_price-zplnprc = <fs_matnr>-zplnprc.
        APPEND ls_price TO lt_price.
        CLEAR: ls_price,
               cs_return.
      ENDLOOP.

      PERFORM execute_bapi_opt USING <fs_matnr>-bwkey
                                     <fs_matnr>-matnr
                                     <fs_matnr>-zplnprc
                                     lv_date
                                     iv_test
                                     iv_daily "z1 daily z2 montly
                                     iv_mode
                                     lt_price
                               CHANGING lt_return.

      APPEND LINES OF lt_return TO lt_plnpricelog.
      FREE: lt_price, lt_return.
    ENDLOOP.

    MODIFY ztco_plnpricelog FROM TABLE lt_plnpricelog.
    COMMIT WORK AND WAIT.

    APPEND LINES OF lt_plnpricelog to ct_return.
  ENDFUNCTION.

*FORM execute_bapi USING iv_bwkey     TYPE bwkey
*                            iv_matnr     TYPE matnr
*                            iv_zplnprc   TYPE dzplp1
*                            iv_pld1      TYPE sy-datum
*                            iv_test      TYPE xfeld
*                            iv_daily     TYPE xfeld
*                            iv_mode      TYPE char1
*                            it_price     TYPE ztco_plnprice
*                      CHANGING ct_return TYPE tt_return.
*
*  DATA: ls_headdata       TYPE bapie1mathead,
*        li_valuationdata  TYPE STANDARD TABLE OF bapie1mbewrt,
*        li_valuationdatax TYPE STANDARD TABLE OF bapie1mbewrtx,
*        ls_plantdata      TYPE bapie1marcrt,
*        lt_plantdata      TYPE TABLE OF bapie1marcrt,
*        ls_plantdatax     TYPE bapie1marcrtx,
*        lt_plantdatax     TYPE TABLE OF bapie1marcrtx,
*        ls_bapi_return    TYPE bapireturn1.
*
*  CLEAR: ls_headdata, ls_bapi_return.
*  REFRESH: li_valuationdata, li_valuationdatax.
*
*  " Fill header data
*  ls_headdata-function      = '004'.
*  ls_headdata-material_long = iv_matnr.
*  ls_headdata-logst_view    = abap_true.
*  ls_headdata-no_change_doc = abap_true.
*  ls_headdata-no_appl_log   = abap_true.
*
*  LOOP AT it_price ASSIGNING FIELD-SYMBOL(<fs_price>).
*
*    " Fill valuation data
*    APPEND VALUE #( function      = '004'
*                    val_area      = <fs_price>-bwkey
*                    val_type      = ''
*                    material_long = iv_matnr
*                    plndprice1    = <fs_price>-zplnprc
*                    plndprdate1   = iv_pld1 ) TO li_valuationdata.
*
*    " Fill valuation data X (fields to update)
*    APPEND VALUE #( function      = '004'
*                    val_area      = <fs_price>-bwkey
*                    val_type      = ''
*                    material_long = iv_matnr
*                    plndprice1    = abap_true
*                    plndprdate1   = abap_true ) TO li_valuationdatax.
*
*    ls_plantdata-function      = '004'.
*    ls_plantdata-plant         = <fs_price>-bwkey.
*    ls_plantdata-material_long = iv_matnr.
*    IF iv_mode <> 'T' AND iv_daily <> 'A'. " A = all materials
*      ls_plantdata-pur_status = COND #( WHEN iv_daily = 'D' THEN 'Z1' ELSE 'Z2'). "Z01 DAILY Z02 MONTHLY
*    ENDIF.
*    ls_plantdatax-function      = '004'.
*    ls_plantdatax-plant         = <fs_price>-bwkey.
*    ls_plantdatax-material_long = iv_matnr.
*    ls_plantdatax-pur_status    = abap_true.
*    APPEND ls_plantdata TO lt_plantdata.
*    APPEND ls_plantdatax TO lt_plantdatax.
*
*    CLEAR: ls_plantdata, ls_plantdatax.
*  ENDLOOP.
*
*  DATA(lv_uzeit) = sy-uzeit.
*  LOOP AT ct_return ASSIGNING FIELD-SYMBOL(<fs_return>).
*    <fs_return>-timemod = lv_uzeit.
*  ENDLOOP.
*
*  " Call BAPI
*  TRY.
*      CALL FUNCTION 'BAPI_MATERIAL_MAINTAINDATA_RT'
*        EXPORTING
*          headdata       = ls_headdata
*        IMPORTING
*          return         = ls_bapi_return
*        TABLES
*          plantdata      = lt_plantdata
*          plantdatax     = lt_plantdatax
*          valuationdata  = li_valuationdata
*          valuationdatax = li_valuationdatax
*        EXCEPTIONS
*          OTHERS         = 99.
*
*      lv_uzeit = sy-uzeit.
*      " If error, rollback
*      IF ls_bapi_return-type CA 'AEX' OR iv_test = abap_true.
*        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
*      ELSE.
*        " Commit if no error
*        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*          EXPORTING
*            wait = abap_true.
*      ENDIF.
*    CATCH cx_root INTO DATA(ls_ex).
*      ls_bapi_return-type    = 'E'.
*      ls_bapi_return-message = ls_ex->get_text( ).
*
*  ENDTRY.
*  " Fill custom return structure
*  LOOP AT ct_return ASSIGNING <fs_return>.
*    <fs_return>-status     = ls_bapi_return-type.
*    <fs_return>-message    = ls_bapi_return-message.
*    <fs_return>-test       = iv_test. "test mode
*    <fs_return>-timemodend = lv_uzeit.
*    <fs_return>-deltatime  = <fs_return>-timemodend - <fs_return>-timemod.
*  ENDLOOP.

*ENDFORM.
