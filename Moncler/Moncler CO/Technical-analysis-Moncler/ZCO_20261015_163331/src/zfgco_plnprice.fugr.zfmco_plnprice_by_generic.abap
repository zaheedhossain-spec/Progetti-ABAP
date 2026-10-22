TYPES: ty_range_bukrs TYPE RANGE OF bukrs,
       tt_std_price_0 TYPE TABLE OF ztco_std_price_0.

FUNCTION zfmco_plnprice_by_generic.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(IV_TEST) TYPE  XFELD OPTIONAL
*"     VALUE(IV_DAILY) TYPE  CHAR1 OPTIONAL
*"     VALUE(IV_FREE_TASKS) TYPE  INT4
*"     VALUE(IV_MODE) TYPE  CHAR1 OPTIONAL
*"  TABLES
*"      T_ROWS TYPE  ZTCO_PLN_GENERIC
*"      CT_RETURN STRUCTURE  ZTCO_PLNPRICELOG
*"      SO_BUKRS TYPE  ZTTRT_BUKRS
*"      SO_BWKEY TYPE  ZTTRT_BWKEY
*"      SO_SEASON TYPE  ZTTRT_SEASON
*"      SO_SEASON_YEAR TYPE  ZTTRT_SEASON_YEAR
*"----------------------------------------------------------------------
  DATA lt_generic TYPE ztco_pln_generic.

  APPEND LINES OF t_rows TO lt_generic.

* ----------------------------------------------------------------------------------

* TBD - Start

* ----------------------------------------------------------------------------------

* Se optiamo per non estrarre società, plant, season e season_year sui generici (vd commento sul REPORT)
* allora dobbiamo passare i parametri di selezione come parametri del FM
* In questo modo non cambia il flusso, basta aggiungere le condizioni di where alle select


* ----------------------------------------------------------------------------------

* TBD - End

* ----------------------------------------------------------------------------------

  CASE iv_daily.
    WHEN 'D'.

      PERFORM daily_mode CHANGING lt_generic
                               ct_return
                               so_bukrs[]
                               so_bwkey[]
                               so_season[]
                               so_season_year[]
                               iv_daily
                               iv_free_tasks
                               iv_test
                               iv_mode.

    WHEN 'M'.

      PERFORM monthly_mode CHANGING lt_generic
                               ct_return
                               so_bukrs[]
                               so_bwkey[]
                               so_season[]
                               so_season_year[]
                               iv_daily
                               iv_free_tasks
                               iv_test
                               iv_mode.


    WHEN 'A'.

      PERFORM all_mode CHANGING lt_generic
                                ct_return
                                so_bukrs[]
                                so_bwkey[]
                                so_season[]
                                so_season_year[]
                                iv_daily
                                iv_free_tasks
                                iv_test
                                iv_mode.


    WHEN OTHERS.
      WRITE / 'Operation Not Allowed'.
      MESSAGE 'Operation Not Allowed' TYPE 'E'.
  ENDCASE.




ENDFUNCTION.

FORM get_date     USING pv_mode    TYPE char1
                  CHANGING pv_date TYPE sy-datum.
  IF pv_mode = 'D' OR pv_mode = 'A'.
    pv_date = sy-datum.
  ELSE.
    DATA: lv_next_month TYPE sy-datum.
    DATA(lv_current_date) = sy-datum.
    lv_current_date+6(2) = '01'.
    CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
      EXPORTING
        date      = lv_current_date
        days      = '00'
        months    = '01'
        signum    = '+'
        years     = '00'
      IMPORTING
        calc_date = lv_next_month.

    pv_date = lv_next_month.
  ENDIF.
ENDFORM.
FORM all_mode CHANGING lt_generic       TYPE ztco_pln_generic
                       lt_log           TYPE ztco_plnpricelog
                       so_bukrs         TYPE zttrt_bukrs
                       so_bwkey         TYPE zttrt_bwkey
                       so_season        TYPE zttrt_season
                       so_season_year   TYPE zttrt_season_year
                       iv_daily         TYPE char1
                        iv_free_tasks   TYPE i
                        iv_test         TYPE xfeld
                        iv_mode         TYPE char1.

  DATA: lt_return      TYPE tt_return,
        lt_plnpricelog TYPE tt_return,
        lt_rows        TYPE ztco_plnprice,
        lt_price       TYPE ztco_plnprice,
        ls_price       TYPE zsco_plnprice,
        cs_return      TYPE ztco_plnpricelog,
        lv_start_tmstp TYPE timestamp,
        lv_plnprc      TYPE dzplp1,
        lv_date        TYPE sy-datum,
        lv_time        TYPE sy-uzeit,
        lt_std_price_0 TYPE TABLE OF ztco_std_price_0.

  GET TIME STAMP FIELD lv_start_tmstp.
  lv_time = sy-uzeit.


  SELECT mara~*
    FROM zco_cds_pln_mara AS mara
    INNER JOIN @lt_generic AS gen ON gen~satnr = mara~satnr
      WHERE mara~bukrs IN @so_bukrs
        AND mara~season IN @so_season
        AND mara~gjahr IN @so_season_year
        AND mara~bwkey IN @so_bwkey
    INTO TABLE @DATA(lt_sku).


  SELECT det~*
    FROM zco_cds_pln_details AS det
    INNER JOIN @lt_generic AS gen ON det~satnr = gen~satnr
      WHERE det~bwkey IN @so_bwkey
        AND det~season IN @so_season
        AND det~gjahr  IN @so_season_year
        INTO TABLE @DATA(lt_details).

  SELECT a920~*, curr~*, tcurr~*
    FROM zco_cds_a920_a921_plnpr AS a920
     INNER JOIN @lt_details AS list ON list~zzmodel               =   a920~zz1_model_pci
                                   AND list~zzparte               =   a920~zz1_parte_pci
*                                   AND list~zzcodcolor          =   a920~zz1_color_pci
                                   AND list~season                =   a920~fsh_season
                                   AND list~gjahr                 =   a920~fsh_season_year
                                   AND list~pltyp                 =   a920~pltyp
         LEFT OUTER  JOIN tcurf                   AS curr   ON curr~kurst = 'EURX'
                                                AND curr~fcurr = a920~konwa
                                                AND curr~tcurr = list~zzcurcc

        LEFT OUTER JOIN zcds_maxcurr AS tcurr   ON tcurr~kurst = 'EURX'
                                                AND tcurr~fcurr = a920~konwa
                                                AND tcurr~tcurr = list~zzcurcc
      INTO TABLE @DATA(lt_list).

  SELECT curr~*
     FROM tcurx AS curr
     INNER JOIN @lt_details AS det ON curr~currkey = det~zzcurcc
     INTO TABLE @DATA(lt_curr).




*-------get date iv_daily = D(daily) M(monthly) A(all)---------*
  CLEAR lv_date.
  PERFORM get_date  USING    iv_daily
                    CHANGING lv_date.
*--------------------------------------------------------------*


  LOOP AT lt_sku INTO DATA(ls_sku_group) GROUP BY (  mara-matnr = ls_sku_group-matnr ).

    LOOP AT GROUP ls_sku_group INTO DATA(ls_row).
      CLEAR lv_plnprc.
      READ TABLE lt_details WITH KEY matnr =  ls_row-matnr "modifica post errore meq
                                     bwkey =  ls_row-bwkey
                                     season = ls_row-season
                                     gjahr  = ls_row-fsh_season_year INTO DATA(ls_details).

      IF sy-subrc = 0.

        READ TABLE lt_list WITH KEY  a920-zz1_model_pci  = ls_details-zzmodel
                                     a920-zz1_parte_pci   = ls_details-zzparte
                                     a920-zz1_color_pci   = ls_details-zzcodcolor
                                     a920-fsh_season      = ls_details-season
                                     a920-fsh_season_year = ls_details-gjahr
                                     a920-zz1_fpr_pci     = ls_details-zzfpr
                                     a920-pltyp           = ls_details-pltyp INTO DATA(ls_a920).
        IF sy-subrc <> 0.
          "ENTRY IN A921 CON COLORE DUMMY
          CLEAR ls_a920.
          READ TABLE lt_list WITH KEY   a920-zz1_model_pci  = ls_details-zzmodel
                                        a920-zz1_parte_pci   = ls_details-zzparte
                                        a920-zz1_color_pci   = 'DUMMY'
                                        a920-fsh_season      = ls_details-season
                                        a920-fsh_season_year = ls_details-gjahr
                                        a920-zz1_fpr_pci     = ls_details-zzfpr
                                        a920-pltyp           = ls_details-pltyp INTO ls_a920.
        ENDIF.
        IF ls_a920 IS NOT INITIAL.
          IF ls_details-zzcurcc <> ls_a920-a920-konwa AND ls_a920-curr-tfact <> 0 .
            DATA(lv_curconv) = COND ukurs_curr( WHEN ls_a920-a920-konwa = ls_details-zzcurcc THEN 1 ELSE ( ls_a920-tcurr-ukurs * -1 ) ).
            IF lv_curconv = 0.
              cs_return-status = 'E'.
              cs_return-message = TEXT-e01.
            ENDIF.
*            lv_plnprc = ( ls_a920-curr-ffact / ls_a920-curr-tfact ) * ls_a920-a920-kbetr * COND #( WHEN ls_a920-a920-konwa = ls_details-zzcurcc THEN 1 ELSE ls_a920-a920-zcurconv ).
            lv_plnprc = ( ls_a920-curr-ffact / ls_a920-curr-tfact ) * ls_a920-a920-kbetr * lv_curconv.
          ELSE.
*            lv_plnprc = ( ls_details-zlotccst / ls_a920-a920-kpein ) * ls_a920-a920-kbetr.
            lv_plnprc = ( ls_details-peinh / ls_a920-a920-kpein ) * ls_a920-a920-kbetr.
          ENDIF.

          READ TABLE lt_curr WITH KEY currkey = ls_details-zzcurcc INTO DATA(ls_curx).
          IF sy-subrc = 0 AND ls_curx-currdec = 0.
            lv_plnprc *= 100.
          ENDIF.

          cs_return-mandt     = sy-mandt.
          cs_return-bukrs     = ls_row-bukrs.
          cs_return-execdatum = sy-datum.
          cs_return-timemod   = lv_time.
          cs_return-proccount = iv_free_tasks.
          cs_return-idrun     = lv_start_tmstp.
          cs_return-werks     = ls_details-bwkey.
          cs_return-matnr     = ls_row-matnr.
          cs_return-plp1      = lv_plnprc.
          cs_return-zpld1     = lv_date.

          APPEND cs_return TO lt_return.

          ls_price-bwkey   = ls_row-bwkey.
          ls_price-zplnprc = lv_plnprc.
          IF cs_return-status <> 'E'.
            APPEND ls_price TO lt_price.
          ENDIF.

          CLEAR: ls_price,
                 cs_return.
        ELSE.
          cs_return-mandt     = sy-mandt.
          cs_return-bukrs     = ls_row-bukrs.
          cs_return-execdatum = sy-datum.
          cs_return-timemod   = lv_time.
          cs_return-proccount = iv_free_tasks.
          cs_return-idrun     = lv_start_tmstp.
          cs_return-werks     = ls_details-bwkey.
          cs_return-matnr     = ls_row-matnr.


          cs_return-status = 'E'.
          cs_return-message = TEXT-e02.


          APPEND cs_return TO lt_return.
          CLEAR cs_return.

          APPEND VALUE #( ryear       = lv_date(4)
                          poper       = lv_date+4(2)
                          bukrs       = ls_row-bukrs
                          werks       = ls_row-bwkey
                          matnr       = ls_row-matnr
                          season      = ls_row-season
                          season_year = ls_row-fsh_season_year
                          zpld1       = lv_date
                          timemod     = sy-timlo
                        ) TO lt_std_price_0.

        ENDIF.

      ENDIF.


    ENDLOOP.
    PERFORM execute_bapi_opt USING ls_row-bwkey
                                  ls_row-matnr
                                  lv_plnprc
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

  PERFORM write_std_price_0 CHANGING lt_std_price_0.

ENDFORM.

FORM monthly_mode CHANGING lt_generic       TYPE ztco_pln_generic
                       lt_log           TYPE ztco_plnpricelog
                       so_bukrs         TYPE zttrt_bukrs
                       so_bwkey         TYPE zttrt_bwkey
                       so_season        TYPE zttrt_season
                       so_season_year   TYPE zttrt_season_year
                       iv_daily         TYPE char1
                        iv_free_tasks   TYPE i
                        iv_test         TYPE xfeld
                        iv_mode         TYPE char1.

  DATA: lt_return      TYPE tt_return,
        lt_plnpricelog TYPE tt_return,
        lt_rows        TYPE ztco_plnprice,
        lt_price       TYPE ztco_plnprice,
        ls_price       TYPE zsco_plnprice,
        cs_return      TYPE ztco_plnpricelog,
        lv_start_tmstp TYPE timestamp,
        lv_plnprc      TYPE dzplp1,
        lv_date        TYPE sy-datum,
        lv_time        TYPE sy-uzeit,
        lt_std_price_0 TYPE TABLE OF ztco_std_price_0.

  GET TIME STAMP FIELD lv_start_tmstp.
  lv_time = sy-uzeit.


  SELECT mara~*
    FROM zco_cds_pln_mara AS mara
    INNER JOIN @lt_generic AS gen ON gen~satnr = mara~satnr
      WHERE mara~bukrs IN @so_bukrs
        AND mara~season IN @so_season
        AND mara~gjahr IN @so_season_year
        AND mara~bwkey IN @so_bwkey
        AND mara~stprs <> 0
    INTO TABLE @DATA(lt_sku).


  SELECT det~*
    FROM zco_cds_pln_details AS det
    INNER JOIN @lt_generic AS gen ON det~satnr = gen~satnr
      WHERE det~bwkey IN @so_bwkey
        AND det~season IN @so_season
        AND det~gjahr  IN @so_season_year
        INTO TABLE @DATA(lt_details).

  SELECT a920~*, curr~*, tcurr~*
    FROM zco_cds_a920_a921_plnpr AS a920
     INNER JOIN @lt_details AS list ON list~zzmodel               =   a920~zz1_model_pci
                                   AND list~zzparte               =   a920~zz1_parte_pci
*                                   AND list~zzcodcolor          =   a920~zz1_color_pci
                                   AND list~season                =   a920~fsh_season
                                   AND list~gjahr                 =   a920~fsh_season_year
                                   AND list~pltyp                 =   a920~pltyp
         LEFT OUTER  JOIN tcurf                   AS curr   ON curr~kurst = 'EURX'
                                                AND curr~fcurr = a920~konwa
                                                AND curr~tcurr = list~zzcurcc
         LEFT OUTER JOIN zcds_maxcurr AS tcurr   ON tcurr~kurst = 'EURX'
                                                AND tcurr~fcurr = a920~konwa
                                                AND tcurr~tcurr = list~zzcurcc
      INTO TABLE @DATA(lt_list).

  SELECT curr~*
     FROM tcurx AS curr
     INNER JOIN @lt_details AS det ON curr~currkey = det~zzcurcc
     INTO TABLE @DATA(lt_curr).




*-------get date iv_daily = D(daily) M(monthly) A(all)---------*
  CLEAR lv_date.
  PERFORM get_date  USING    iv_daily
                    CHANGING lv_date.
*--------------------------------------------------------------*


  LOOP AT lt_sku INTO DATA(ls_sku_group) GROUP BY (  mara-matnr = ls_sku_group-matnr ).

    LOOP AT GROUP ls_sku_group INTO DATA(ls_row).
      CLEAR lv_plnprc.
      READ TABLE lt_details WITH KEY matnr =  ls_row-matnr "modifica post errore meq
                                     bwkey =  ls_row-bwkey
                                     season = ls_row-season
                                     gjahr  = ls_row-fsh_season_year INTO DATA(ls_details).

      IF sy-subrc = 0.

        READ TABLE lt_list WITH KEY  a920-zz1_model_pci  = ls_details-zzmodel
                                     a920-zz1_parte_pci   = ls_details-zzparte
                                     a920-zz1_color_pci   = ls_details-zzcodcolor
                                     a920-fsh_season      = ls_details-season
                                     a920-fsh_season_year = ls_details-gjahr
                                     a920-zz1_fpr_pci     = ls_details-zzfpr
                                     a920-pltyp           = ls_details-pltyp INTO DATA(ls_a920).
        IF sy-subrc <> 0.
          "ENTRY IN A921 CON COLORE DUMMY
          CLEAR ls_a920.
          READ TABLE lt_list WITH KEY   a920-zz1_model_pci  = ls_details-zzmodel
                                        a920-zz1_parte_pci   = ls_details-zzparte
                                        a920-zz1_color_pci   = 'DUMMY'
                                        a920-fsh_season      = ls_details-season
                                        a920-fsh_season_year = ls_details-gjahr
                                        a920-zz1_fpr_pci     = ls_details-zzfpr
                                        a920-pltyp           = ls_details-pltyp INTO ls_a920.
        ENDIF.
        IF ls_a920 IS NOT INITIAL.
          IF ls_a920-a920-datab <= ls_row-laepr.
            CONTINUE.
          ENDIF.
          IF ls_details-zzcurcc <> ls_a920-a920-konwa AND ls_a920-curr-tfact <> 0 .
            DATA(lv_curconv) = COND ukurs_curr( WHEN ls_a920-a920-konwa = ls_details-zzcurcc THEN 1 ELSE ( ls_a920-tcurr-ukurs * -1 ) ).
            IF lv_curconv = 0.
              cs_return-status = 'E'.
              cs_return-message = TEXT-e01.
            ENDIF.
*            lv_plnprc = ( ls_a920-curr-ffact / ls_a920-curr-tfact ) * ls_a920-a920-kbetr * COND #( WHEN ls_a920-a920-konwa = ls_details-zzcurcc THEN 1 ELSE ls_a920-a920-zcurconv ).
            lv_plnprc = ( ls_a920-curr-ffact / ls_a920-curr-tfact ) * ls_a920-a920-kbetr * lv_curconv.
          ELSE.
*            lv_plnprc = ( ls_details-zlotccst / ls_a920-a920-kpein ) * ls_a920-a920-kbetr.
            lv_plnprc = ( ls_details-peinh / ls_a920-a920-kpein ) * ls_a920-a920-kbetr.
          ENDIF.

          READ TABLE lt_curr WITH KEY currkey = ls_details-zzcurcc INTO DATA(ls_curx).
          IF sy-subrc = 0 AND ls_curx-currdec = 0.
            lv_plnprc *= 100.
          ENDIF.

          cs_return-mandt     = sy-mandt.
          cs_return-bukrs     = ls_row-bukrs.
          cs_return-execdatum = sy-datum.
          cs_return-timemod   = lv_time.
          cs_return-proccount = iv_free_tasks.
          cs_return-idrun     = lv_start_tmstp.
          cs_return-werks     = ls_details-bwkey.
          cs_return-matnr     = ls_row-matnr.
          cs_return-plp1      = lv_plnprc.
          cs_return-zpld1     = lv_date.

          APPEND cs_return TO lt_return.

          ls_price-bwkey   = ls_row-bwkey.
          ls_price-zplnprc = lv_plnprc.
          IF cs_return-status <> 'E'.
            APPEND ls_price TO lt_price.
          ENDIF.

          CLEAR: ls_price,
                 cs_return.
        ELSE.
          cs_return-mandt     = sy-mandt.
          cs_return-bukrs     = ls_row-bukrs.
          cs_return-execdatum = sy-datum.
          cs_return-timemod   = lv_time.
          cs_return-proccount = iv_free_tasks.
          cs_return-idrun     = lv_start_tmstp.
          cs_return-werks     = ls_details-bwkey.
          cs_return-matnr     = ls_row-matnr.


          cs_return-status = 'E'.
          cs_return-message = TEXT-e02.


          APPEND cs_return TO lt_return.
          CLEAR cs_return.

          APPEND VALUE #( ryear       = lv_date(4)
                          poper       = lv_date+4(2)
                          bukrs       = ls_row-bukrs
                          werks       = ls_row-bwkey
                          matnr       = ls_row-matnr
                          season      = ls_row-season
                          season_year = ls_row-fsh_season_year
                          zpld1       = lv_date
                          timemod     = sy-timlo
                        ) TO lt_std_price_0.

        ENDIF.

      ENDIF.


    ENDLOOP.
    PERFORM execute_bapi_opt USING ls_row-bwkey
                                  ls_row-matnr
                                  lv_plnprc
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

  PERFORM write_std_price_0 CHANGING lt_std_price_0.

ENDFORM.

FORM daily_mode CHANGING lt_generic       TYPE ztco_pln_generic
                       lt_log           TYPE ztco_plnpricelog
                       so_bukrs         TYPE zttrt_bukrs
                       so_bwkey         TYPE zttrt_bwkey
                       so_season        TYPE zttrt_season
                       so_season_year   TYPE zttrt_season_year
                       iv_daily         TYPE char1
                        iv_free_tasks   TYPE i
                        iv_test         TYPE xfeld
                        iv_mode         TYPE char1.

  DATA: lt_return      TYPE tt_return,
        lt_plnpricelog TYPE tt_return,
        lt_rows        TYPE ztco_plnprice,
        lt_price       TYPE ztco_plnprice,
        ls_price       TYPE zsco_plnprice,
        cs_return      TYPE ztco_plnpricelog,
        lv_start_tmstp TYPE timestamp,
        lv_plnprc      TYPE dzplp1,
        lv_date        TYPE sy-datum,
        lv_time        TYPE sy-uzeit,
        lt_std_price_0 TYPE TABLE OF ztco_std_price_0.

  GET TIME STAMP FIELD lv_start_tmstp.
  lv_time = sy-uzeit.


  SELECT mara~*
    FROM zco_cds_pln_mara AS mara
    INNER JOIN @lt_generic AS gen ON gen~satnr = mara~satnr
      WHERE mara~bukrs IN @so_bukrs
        AND mara~season IN @so_season
        AND mara~gjahr IN @so_season_year
        AND mara~bwkey IN @so_bwkey
        AND mara~stprs = 0
    INTO TABLE @DATA(lt_sku).


  SELECT det~*
    FROM zco_cds_pln_details AS det
    INNER JOIN @lt_generic AS gen ON det~satnr = gen~satnr
      WHERE det~bwkey IN @so_bwkey
        AND det~season IN @so_season
        AND det~gjahr  IN @so_season_year
        INTO TABLE @DATA(lt_details).

  SELECT a920~*, curr~*, tcurr~*
    FROM zco_cds_a920_a921_plnpr AS a920
     INNER JOIN @lt_details AS list ON list~zzmodel               =   a920~zz1_model_pci
                                   AND list~zzparte               =   a920~zz1_parte_pci
*                                   AND list~zzcodcolor          =   a920~zz1_color_pci
                                   AND list~season                =   a920~fsh_season
                                   AND list~gjahr                 =   a920~fsh_season_year
                                   AND list~pltyp                 =   a920~pltyp
         LEFT OUTER  JOIN tcurf                   AS curr   ON curr~kurst = 'EURX'
                                                AND curr~fcurr = a920~konwa
                                                AND curr~tcurr = list~zzcurcc

        LEFT OUTER JOIN zcds_maxcurr AS tcurr   ON tcurr~kurst = 'EURX'
                                                AND tcurr~fcurr = a920~konwa
                                                AND tcurr~tcurr = list~zzcurcc
      INTO TABLE @DATA(lt_list).

  SELECT curr~*
     FROM tcurx AS curr
     INNER JOIN @lt_details AS det ON curr~currkey = det~zzcurcc
     INTO TABLE @DATA(lt_curr).




*-------get date iv_daily = D(daily) M(monthly) A(all)---------*
  CLEAR lv_date.
  PERFORM get_date  USING    iv_daily
                    CHANGING lv_date.
*--------------------------------------------------------------*

  LOOP AT lt_sku INTO DATA(ls_sku_group) GROUP BY (  mara-matnr = ls_sku_group-matnr ).

    LOOP AT GROUP ls_sku_group INTO DATA(ls_row).
      CLEAR lv_plnprc.
      READ TABLE lt_details WITH KEY matnr =  ls_row-matnr "modifica post errore meq
                                     bwkey =  ls_row-bwkey
                                     season = ls_row-season
                                     gjahr  = ls_row-fsh_season_year INTO DATA(ls_details).

      IF sy-subrc = 0.

        READ TABLE lt_list WITH KEY  a920-zz1_model_pci  = ls_details-zzmodel
                                     a920-zz1_parte_pci   = ls_details-zzparte
                                     a920-zz1_color_pci   = ls_details-zzcodcolor
                                     a920-fsh_season      = ls_details-season
                                     a920-fsh_season_year = ls_details-gjahr
                                     a920-zz1_fpr_pci     = ls_details-zzfpr
                                     a920-pltyp           = ls_details-pltyp INTO DATA(ls_a920).
        IF sy-subrc <> 0.
          "ENTRY IN A921 CON COLORE DUMMY
          CLEAR ls_a920.
          READ TABLE lt_list WITH KEY   a920-zz1_model_pci  = ls_details-zzmodel
                                        a920-zz1_parte_pci   = ls_details-zzparte
                                        a920-zz1_color_pci   = 'DUMMY'
                                        a920-fsh_season      = ls_details-season
                                        a920-fsh_season_year = ls_details-gjahr
                                        a920-zz1_fpr_pci     = ls_details-zzfpr
                                        a920-pltyp           = ls_details-pltyp INTO ls_a920.
        ENDIF.
        IF ls_a920 IS NOT INITIAL.
          IF ls_details-zzcurcc <> ls_a920-a920-konwa AND ls_a920-curr-tfact <> 0 .
            DATA(lv_curconv) = COND ukurs_curr( WHEN ls_a920-a920-konwa = ls_details-zzcurcc THEN 1 ELSE ( ls_a920-tcurr-ukurs * -1 ) ).
            IF lv_curconv = 0.
              cs_return-status = 'E'.
              cs_return-message = TEXT-e01.
            ENDIF.
*            lv_plnprc = ( ls_a920-curr-ffact / ls_a920-curr-tfact ) * ls_a920-a920-kbetr * COND #( WHEN ls_a920-a920-konwa = ls_details-zzcurcc THEN 1 ELSE ls_a920-a920-zcurconv ).
            lv_plnprc = ( ls_a920-curr-ffact / ls_a920-curr-tfact ) * ls_a920-a920-kbetr * lv_curconv.
          ELSE.
*            lv_plnprc = ( ls_details-zlotccst / ls_a920-a920-kpein ) * ls_a920-a920-kbetr.
            lv_plnprc = ( ls_details-peinh / ls_a920-a920-kpein ) * ls_a920-a920-kbetr.
          ENDIF.

          READ TABLE lt_curr WITH KEY currkey = ls_details-zzcurcc INTO DATA(ls_curx).
          IF sy-subrc = 0 AND ls_curx-currdec = 0.
            lv_plnprc *= 100.
          ENDIF.

          cs_return-mandt     = sy-mandt.
          cs_return-bukrs     = ls_row-bukrs.
          cs_return-execdatum = sy-datum.
          cs_return-timemod   = lv_time.
          cs_return-proccount = iv_free_tasks.
          cs_return-idrun     = lv_start_tmstp.
          cs_return-werks     = ls_details-bwkey.
          cs_return-matnr     = ls_row-matnr.
          cs_return-plp1      = lv_plnprc.
          cs_return-zpld1     = lv_date.

          APPEND cs_return TO lt_return.

          ls_price-bwkey   = ls_row-bwkey.
          ls_price-zplnprc = lv_plnprc.
          IF cs_return-status <> 'E'.
            APPEND ls_price TO lt_price.
          ENDIF.

          CLEAR: ls_price,
                 cs_return.
        ELSE.
          cs_return-mandt     = sy-mandt.
          cs_return-bukrs     = ls_row-bukrs.
          cs_return-execdatum = sy-datum.
          cs_return-timemod   = lv_time.
          cs_return-proccount = iv_free_tasks.
          cs_return-idrun     = lv_start_tmstp.
          cs_return-werks     = ls_details-bwkey.
          cs_return-matnr     = ls_row-matnr.


          cs_return-status = 'E'.
          cs_return-message = TEXT-e02.


          APPEND cs_return TO lt_return.
          CLEAR cs_return.

          APPEND VALUE #( ryear       = lv_date(4)
                          poper       = lv_date+4(2)
                          bukrs       = ls_row-bukrs
                          werks       = ls_row-bwkey
                          matnr       = ls_row-matnr
                          season      = ls_row-season
                          season_year = ls_row-fsh_season_year
                          zpld1       = lv_date
                          timemod     = sy-timlo
                        ) TO lt_std_price_0.

        ENDIF.

      ENDIF.


    ENDLOOP.
    PERFORM execute_bapi_opt USING ls_row-bwkey
                                  ls_row-matnr
                                  lv_plnprc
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

  PERFORM write_std_price_0 CHANGING lt_std_price_0.

ENDFORM.

FORM write_std_price_0 CHANGING pt_std_price_0 TYPE tt_std_price_0.

  CHECK pt_std_price_0 IS NOT INITIAL.

  DELETE FROM ztco_std_price_0 WHERE ryear = sy-datum(4) AND poper = sy-datum+4(2).

  MODIFY ztco_std_price_0 FROM TABLE pt_std_price_0.
  IF sy-subrc EQ 0.
    COMMIT WORK.
  ENDIF.

ENDFORM.
