FUNCTION zfi_r1_cost_store.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(INPUT_METHOD) TYPE  BDWFAP_PAR-INPUTMETHD
*"     VALUE(MASS_PROCESSING) TYPE  BDWFAP_PAR-MASS_PROC
*"  EXPORTING
*"     VALUE(WORKFLOW_RESULT) TYPE  BDWFAP_PAR-RESULT
*"     VALUE(APPLICATION_VARIABLE) TYPE  BDWFAP_PAR-APPL_VAR
*"     VALUE(IN_UPDATE_TASK) TYPE  BDWFAP_PAR-UPDATETASK
*"     VALUE(CALL_TRANSACTION_DONE) TYPE  BDWFAP_PAR-CALLTRANS
*"  TABLES
*"      IDOC_CONTRL STRUCTURE  EDIDC
*"      IDOC_DATA STRUCTURE  EDIDD
*"      IDOC_STATUS STRUCTURE  BDIDOCSTAT
*"      RETURN_VARIABLES STRUCTURE  BDWFRETVAR
*"      SERIALIZATION_INFO STRUCTURE  BDI_SER
*"  EXCEPTIONS
*"      WRONG_FUNCTION_CALLED
*"      OTHERS
*"----------------------------------------------------------------------
**  DDEBATTISTA 11.06.26  ORIGINALE
*
*  TABLES: ztfi_r1stdcost.
*  DATA: ls_ztfi_cost_sgm  TYPE ztfi_cost_sgm,
*        ls_cost           TYPE ztfi_r1stdcost,
*        ls_supp           TYPE ztfi_r1stdcost,
*        lt_supp           LIKE STANDARD TABLE OF ls_supp,
*        lt_ztfi_cost_sgm  LIKE STANDARD TABLE OF ls_ztfi_cost_sgm,
*        lt_sgm            LIKE STANDARD TABLE OF ls_cost,
*        ls_ztfi_cost_itm1 TYPE ztfi_cost_itm1, " --- FMANCOSU - Insert 18.10.2022 12:03:40
*        li_ztfi_cost_itm1 TYPE STANDARD TABLE OF ztfi_cost_itm1, " --- FMANCOSU - Insert 18.10.2022 12:03:40
*        ls_ztfi_cost_itm2 TYPE ztfi_cost_itm2, " --- FMANCOSU - Insert 18.10.2022 12:03:36
*        li_ztfi_cost_itm2 TYPE STANDARD TABLE OF ztfi_cost_itm2, " --- FMANCOSU - Insert 18.10.2022 12:03:36
*        lv_date           LIKE sy-datum,
*        lv_datab          LIKE sy-datum,
*        lv_datbi          LIKE sy-datum.
*  CONSTANTS: lc_peinh LIKE ztfi_r1stdcost-peinh VALUE 1000.
*
*
*  DATA: BEGIN OF ls_segment,
*          bwkey           LIKE ztfi_r1stdcost-bwkey,
*          zvers           LIKE ztfi_r1stdcost-zvers,
*          zctyp           LIKE ztfi_r1stdcost-zctyp,
*          model           LIKE ztfi_r1stdcost-model,
*          parte           LIKE ztfi_r1stdcost-parte,
*          color           LIKE ztfi_r1stdcost-color,
*          size1           LIKE ztfi_r1stdcost-size1,
*          size2           LIKE ztfi_r1stdcost-size2,
*          variant         LIKE ztfi_r1stdcost-variant,
*          fsh_season_year LIKE ztfi_r1stdcost-fsh_season_year,
*          fsh_season      LIKE ztfi_r1stdcost-fsh_season,
*          waers           LIKE ztfi_r1stdcost-waers,
*          datab           LIKE ztfi_r1stdcost-datab,
*          datbi           LIKE ztfi_r1stdcost-datbi,
*          ziddoc          LIKE ztfi_r1stdcost-ziddoc,
*          stdcostl        LIKE ztfi_r1stdcost-stdcostl,
*          peinh           LIKE ztfi_r1stdcost-peinh,
*          meins           LIKE ztfi_r1stdcost-meins,
*          data_ins        LIKE ztfi_r1stdcost-data_ins,
*          oper_ins        LIKE ztfi_r1stdcost-oper_ins,
*          data_mod        LIKE ztfi_r1stdcost-data_mod,
*          oper_mod        LIKE ztfi_r1stdcost-oper_mod,
*        END OF ls_segment.
*  DATA: lt_segment LIKE STANDARD TABLE OF ls_segment.
**  DATA: ls_segment_99 LIKE ls_segment.    "DDEBATTISTA 11.06.26
*
*  LOOP AT idoc_contrl.
*    LOOP AT idoc_data WHERE docnum = idoc_contrl-docnum. "#EC CI_STDSEQ
*
*      " --- FMANCOSU - Begin 18.10.2022 11:59:35
*      IF idoc_data-segnam = 'ZTFI_COST_SGM'.
*
*        ls_ztfi_cost_sgm = idoc_data-sdata.
**        APPEND ls_ztfi_cost_sgm TO lt_ztfi_cost_sgm.
**        CLEAR ls_ztfi_cost_sgm.
*      ELSEIF idoc_data-segnam = 'ZTFI_COST_ITM1'.
*
*        ls_ztfi_cost_itm1 = idoc_data-sdata.
*        APPEND ls_ztfi_cost_itm1 TO li_ztfi_cost_itm1.
*        CLEAR ls_ztfi_cost_itm1.
*      ELSEIF idoc_data-segnam = 'ZTFI_COST_ITM2'.
*
*        ls_ztfi_cost_itm2 = idoc_data-sdata.
*        APPEND ls_ztfi_cost_itm2 TO li_ztfi_cost_itm2.
*        CLEAR ls_ztfi_cost_itm2.
*      ENDIF.
*
*    ENDLOOP.
*
*    " --- FMANCOSU - Begin 30.01.2023 14:49:02
*    SELECT SINGLE zoutput
*      FROM ztmd_badi13
*     WHERE zinput = @ls_ztfi_cost_sgm-meins
*      INTO @DATA(lv_zoutput_meins).
*    " --- FMANCOSU - End 30.01.2023 14:49:02
*
*    IF NOT li_ztfi_cost_itm1 IS INITIAL.
*
*      SELECT zvcod,
*             zind
*        FROM ztfi_r1indvoc
*       INNER JOIN @li_ztfi_cost_itm1 AS li_ztfi_cost_itm1  ##ITAB_KEY_IN_SELECT
*          ON ztfi_r1indvoc~zvcod = li_ztfi_cost_itm1~zzvoccod
*       WHERE ztfi_r1indvoc~zvers = @ls_ztfi_cost_sgm-zvers
*         AND ztfi_r1indvoc~zctyp = @ls_ztfi_cost_sgm-zctyp
*        INTO TABLE @DATA(li_ztfi_r1indvoc).
*
*    ENDIF.
*
*    IF NOT li_ztfi_cost_itm2 IS INITIAL.
*
*      SELECT zvcod,
*             zind
*        FROM ztfi_r1indvoc
*       INNER JOIN @li_ztfi_cost_itm2 AS li_ztfi_cost_itm2  ##ITAB_KEY_IN_SELECT
*          ON ztfi_r1indvoc~zvcod = li_ztfi_cost_itm2~zzvoccod
*       WHERE ztfi_r1indvoc~zvers = @ls_ztfi_cost_sgm-zvers
*         AND ztfi_r1indvoc~zctyp = @ls_ztfi_cost_sgm-zctyp
*        APPENDING TABLE @li_ztfi_r1indvoc.
*
*    ENDIF.
*
*    IF NOT li_ztfi_r1indvoc IS INITIAL .
*      SORT li_ztfi_r1indvoc BY zvcod.
*    ENDIF.
*
*    IF NOT li_ztfi_cost_itm1 IS INITIAL.
*
*      LOOP AT li_ztfi_cost_itm1
*        ASSIGNING FIELD-SYMBOL(<lfs_ztfi_cost_itm1>).
*
*        READ TABLE li_ztfi_r1indvoc
*          ASSIGNING FIELD-SYMBOL(<lfs_ztfi_r1indvoc>)
*          WITH KEY zvcod = <lfs_ztfi_cost_itm1>-zzvoccod
*          BINARY SEARCH.
*        IF NOT sy-subrc IS INITIAL OR
*           <lfs_ztfi_r1indvoc>-zind IS INITIAL.
*
*          ls_segment-stdcostl = ls_segment-stdcostl + <lfs_ztfi_cost_itm1>-zzstdcostl.
*        ENDIF.
*      ENDLOOP.
*    ENDIF.
*
*    IF NOT li_ztfi_cost_itm2 IS INITIAL.
*
*      LOOP AT li_ztfi_cost_itm2
*        ASSIGNING FIELD-SYMBOL(<lfs_ztfi_cost_itm2>).
*
*        READ TABLE li_ztfi_r1indvoc
*          ASSIGNING <lfs_ztfi_r1indvoc>
*          WITH KEY zvcod = <lfs_ztfi_cost_itm2>-zzvoccod
*          BINARY SEARCH.
*        IF NOT sy-subrc IS INITIAL OR
*           <lfs_ztfi_r1indvoc>-zind IS INITIAL.
*
*          ls_segment-stdcostl = ls_segment-stdcostl + <lfs_ztfi_cost_itm2>-zzstdcostl.
*        ENDIF.
*      ENDLOOP.
*    ENDIF.
*    " --- FMANCOSU - End 18.10.2022 11:59:35
*
**    LOOP AT lt_ztfi_cost_sgm INTO ls_ztfi_cost_sgm.
*    ls_segment-bwkey = ls_ztfi_cost_sgm-bwkey.
*    ls_segment-zvers = ls_ztfi_cost_sgm-zvers.
*    ls_segment-zctyp = ls_ztfi_cost_sgm-zctyp.
*    ls_segment-model = ls_ztfi_cost_sgm-model.
*    ls_segment-parte = ls_ztfi_cost_sgm-parte.
*    ls_segment-color = ls_ztfi_cost_sgm-color.
*    ls_segment-size1 = ls_ztfi_cost_sgm-size1.
*    ls_segment-size2 = ls_ztfi_cost_sgm-size2.
*    ls_segment-variant = ls_ztfi_cost_sgm-variant.
*    ls_segment-fsh_season_year = ls_ztfi_cost_sgm-fsh_season_year.
*    ls_segment-fsh_season = ls_ztfi_cost_sgm-fsh_season.
*    ls_segment-waers  = ls_ztfi_cost_sgm-waers .
*    ls_segment-datab  = ls_ztfi_cost_sgm-datab .
*    ls_segment-datbi  = ls_ztfi_cost_sgm-datbi .
*    ls_segment-ziddoc = ls_ztfi_cost_sgm-ziddoc.
**      ls_segment-stdcostl = ls_ztfi_cost_sgm-stdcostl.
*    ls_segment-peinh = ls_ztfi_cost_sgm-peinh.
*    ls_segment-meins = lv_zoutput_meins. "ls_ztfi_cost_sgm-meins.
*    ls_segment-data_ins = ls_ztfi_cost_sgm-data_ins.
*    ls_segment-oper_ins = ls_ztfi_cost_sgm-oper_ins.
*    ls_segment-data_mod = ls_ztfi_cost_sgm-data_mod.
*    ls_segment-oper_mod = ls_ztfi_cost_sgm-oper_mod.
*    APPEND ls_segment TO lt_segment.
*    CLEAR ls_segment.
**    ENDLOOP. " --- FMANCOSU - Insert 19.10.2022 09:19:38
*
*    SELECT *                                  "#EC CI_ALL_FIELDS_NEEDED
*    FROM ztfi_r1stdcost
*    INTO TABLE @DATA(lt_cost)
*    FOR ALL ENTRIES IN @lt_segment
*    WHERE bwkey = @lt_segment-bwkey AND zvers = @lt_segment-zvers AND zctyp = @lt_segment-zctyp
*    AND model = @lt_segment-model AND parte = @lt_segment-parte AND color = @lt_segment-color
*    AND size1 = @lt_segment-size1 AND size2 = @lt_segment-size2 AND variant = @lt_segment-variant
*    AND fsh_season_year = @lt_segment-fsh_season_year AND fsh_season = @lt_segment-fsh_season
*    AND waers = @lt_segment-waers AND datab <= @lt_segment-datab AND datbi >= @lt_segment-datab. "#EC CI_FAE_NO_LINES_OK                         "#EC CI_ALL_FIELDS_NEEDED
*
*
*
*    LOOP AT lt_segment INTO ls_segment.
*
*      READ TABLE lt_cost INTO ls_cost WITH KEY           "#EC CI_STDSEQ
*        bwkey = ls_segment-bwkey
*        zvers = ls_segment-zvers
*        zctyp = ls_segment-zctyp
*        model = ls_segment-model
*        parte = ls_segment-parte
*        color = ls_segment-color
*        size1 = ls_segment-size1
*        size2 = ls_segment-size2
*        variant = ls_segment-variant
*        fsh_season_year = ls_segment-fsh_season_year
*        fsh_season = ls_segment-fsh_season
*        waers = ls_segment-waers.
*      IF sy-subrc IS INITIAL.
*
*        IF ls_cost-datab < ls_segment-datab.
*
*          IF ls_cost-datbi IS INITIAL OR
*             ls_cost-datbi = '99991231'.
*
*            CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
*              EXPORTING
*                date      = ls_segment-datab
*                days      = 1
*                months    = 0
*                signum    = '-'
*                years     = 0
*              IMPORTING
*                calc_date = lv_date.
*
*            ls_cost-datbi = lv_date.
**          ls_cost-erdat = sy-datum.
**          ls_cost-erzet = sy-uzeit.
**          ls_cost-ernam = sy-uname.
*            ls_cost-aedat = sy-datum.
*            ls_cost-aenzt = sy-uzeit.
*            ls_cost-usnam = sy-uname.
*            APPEND ls_cost TO lt_supp.
*            ls_cost-bwkey = ls_segment-bwkey.
*            ls_cost-zvers = ls_segment-zvers.
*            ls_cost-zctyp = ls_segment-zctyp.
*            ls_cost-model = ls_segment-model.
*            ls_cost-parte = ls_segment-parte.
*            ls_cost-color = ls_segment-color.
*            ls_cost-size1 = ls_segment-size1.
*            ls_cost-size2 = ls_segment-size2.
*            ls_cost-variant = ls_segment-variant.
*            ls_cost-fsh_season_year = ls_segment-fsh_season_year.
*            ls_cost-fsh_season = ls_segment-fsh_season.
*            ls_cost-waers = ls_segment-waers .
*            ls_cost-datab = ls_segment-datab .
*            ls_cost-datbi = '99991231' .
*            ls_cost-ziddoc = ls_segment-ziddoc.
*            ls_cost-stdcostl = ls_segment-stdcostl.
*            ls_cost-peinh = ls_segment-peinh.
*            ls_cost-meins = ls_segment-meins.
*            ls_cost-data_ins = ls_segment-data_ins.
*            ls_cost-oper_ins = ls_segment-oper_ins.
*            ls_cost-data_mod = ls_segment-data_mod.
*            ls_cost-oper_mod = ls_segment-oper_mod.
*            ls_cost-erdat = sy-datum.
*            ls_cost-erzet = sy-uzeit.
*            ls_cost-ernam = sy-uname.
**          ls_cost-aedat = sy-datum.
**          ls_cost-aenzt = sy-uzeit.
**          ls_cost-usnam = sy-uname.
*            ls_cost-idoc_num = idoc_contrl-docnum. " --- FMANCOSU - Insert 11.11.2022 10:14:56
*
*            APPEND ls_cost TO lt_supp.
*          ENDIF.
*        ELSEIF ls_cost-datab = ls_segment-datab.
*
*          IF ls_cost-datbi IS INITIAL OR
*             ls_cost-datbi = '99991231'.
*
*            ls_cost-bwkey = ls_segment-bwkey.
*            ls_cost-zvers = ls_segment-zvers.
*            ls_cost-zctyp = ls_segment-zctyp.
*            ls_cost-model = ls_segment-model.
*            ls_cost-parte = ls_segment-parte.
*            ls_cost-color = ls_segment-color.
*            ls_cost-size1 = ls_segment-size1.
*            ls_cost-size2 = ls_segment-size2.
*            ls_cost-variant = ls_segment-variant.
*            ls_cost-fsh_season_year = ls_segment-fsh_season_year.
*            ls_cost-fsh_season = ls_segment-fsh_season.
*            ls_cost-waers = ls_segment-waers .
*            ls_cost-datab = ls_segment-datab .
*            ls_cost-datbi = '99991231' .
*            ls_cost-ziddoc = ls_segment-ziddoc.
*            ls_cost-stdcostl = ls_segment-stdcostl.
*            ls_cost-peinh = ls_segment-peinh.
*            ls_cost-meins = ls_segment-meins.
*            ls_cost-data_ins = ls_segment-data_ins.
*            ls_cost-oper_ins = ls_segment-oper_ins.
*            ls_cost-data_mod = ls_segment-data_mod.
*            ls_cost-oper_mod = ls_segment-oper_mod.
**          ls_cost-erdat = sy-datum.
**          ls_cost-erzet = sy-uzeit.
**          ls_cost-ernam = sy-uname.
*            ls_cost-aedat = sy-datum.
*            ls_cost-aenzt = sy-uzeit.
*            ls_cost-usnam = sy-uname.
*            ls_cost-idoc_num = idoc_contrl-docnum. " --- FMANCOSU - Insert 11.11.2022 10:14:56
*
*            APPEND ls_cost TO lt_supp.
*          ENDIF.
*        ENDIF.
*      ELSE.
*        ls_cost-bwkey = ls_segment-bwkey.
*        ls_cost-zvers = ls_segment-zvers.
*        ls_cost-zctyp = ls_segment-zctyp.
*        ls_cost-model = ls_segment-model.
*        ls_cost-parte = ls_segment-parte.
*        ls_cost-color = ls_segment-color.
*        ls_cost-size1 = ls_segment-size1.
*        ls_cost-size2 = ls_segment-size2.
*        ls_cost-variant = ls_segment-variant.
*        ls_cost-fsh_season_year = ls_segment-fsh_season_year.
*        ls_cost-fsh_season = ls_segment-fsh_season.
*        ls_cost-waers = ls_segment-waers .
*        ls_cost-datab = ls_segment-datab .
*        ls_cost-datbi = '99991231' .
*        ls_cost-ziddoc = ls_segment-ziddoc.
*        ls_cost-stdcostl = ls_segment-stdcostl.
*        ls_cost-peinh = ls_segment-peinh.
*        ls_cost-meins = ls_segment-meins.
*        ls_cost-data_ins = ls_segment-data_ins.
*        ls_cost-oper_ins = ls_segment-oper_ins.
*        ls_cost-data_mod = ls_segment-data_mod.
*        ls_cost-oper_mod = ls_segment-oper_mod.
*        ls_cost-erdat = sy-datum.
*        ls_cost-erzet = sy-uzeit.
*        ls_cost-ernam = sy-uname.
**        ls_cost-aedat = sy-datum.
**        ls_cost-aenzt = sy-uzeit.
**        ls_cost-usnam = sy-uname.
*        ls_cost-idoc_num = idoc_contrl-docnum. " --- FMANCOSU - Insert 11.11.2022 10:14:56
*
*        APPEND ls_cost TO lt_supp.
*      ENDIF.
*      CLEAR ls_cost.
*    ENDLOOP.
*
**START DDEBATTISTA 11.06.26
**    IF ls_ztfi_cost_sgm-zctyp = '090' AND ls_ztfi_cost_sgm-zctyp = '090' AND ls_ztfi_cost_sgm-bwkey = '01'AND ls_ztfi_cost_sgm-model IS NOT INITIAL.
**
**      SELECT zvcod,
**             zind
**        FROM ztfi_r1indvoc
**       INNER JOIN @li_ztfi_cost_itm1 AS li_ztfi_cost_itm1  ##ITAB_KEY_IN_SELECT
**          ON ztfi_r1indvoc~zvcod = li_ztfi_cost_itm1~zzvoccod
**       WHERE ztfi_r1indvoc~zvers = '090'
**         AND ztfi_r1indvoc~zctyp = '099'
**        INTO TABLE @DATA(li_ztfi_r1indvoc_99).
**
**      SELECT zvcod,
**             zind
**        FROM ztfi_r1indvoc
**       INNER JOIN @li_ztfi_cost_itm2 AS li_ztfi_cost_itm2  ##ITAB_KEY_IN_SELECT
**          ON ztfi_r1indvoc~zvcod = li_ztfi_cost_itm2~zzvoccod
**       WHERE ztfi_r1indvoc~zvers = '090'
**         AND ztfi_r1indvoc~zctyp = '099'
**        APPENDING TABLE @li_ztfi_r1indvoc_99.
**
**      IF NOT li_ztfi_r1indvoc_99 IS INITIAL .
**        SORT li_ztfi_r1indvoc_99 BY zvcod.
**      ENDIF.
**
**    ENDIF.
**END DDEBATTISTA 11.06.26
*
*
*
*    MODIFY ztfi_r1stdcost FROM TABLE lt_supp.
*    IF sy-subrc IS INITIAL.
*      COMMIT WORK.
*      idoc_status-docnum = idoc_contrl-docnum.
*      idoc_status-status = '53'.
*      idoc_status-msgty = 'S'.
*      idoc_status-msgid = '00'.
*      idoc_status-msgno = '398'.
*      idoc_status-msgv1 = TEXT-002.
*      idoc_status-msgv4 = space.
*      APPEND idoc_status.
*    ELSE.
*      idoc_status-docnum = idoc_contrl-docnum.
*      idoc_status-status = '51'.
*      idoc_status-msgty = 'E'.
*      idoc_status-msgid = '00'.
*      idoc_status-msgno = '398'.
*      idoc_status-msgv1 =  TEXT-001.
*      idoc_status-msgv4 = space.
*      APPEND idoc_status.
*    ENDIF.
*
*  ENDLOOP.
*  DDEBATTISTA 11.06.26  ORIGINALE
*****************************************

  TABLES: ztfi_r1stdcost.
  DATA: ls_ztfi_cost_sgm  TYPE ztfi_cost_sgm,
        ls_cost           TYPE ztfi_r1stdcost,
        ls_supp           TYPE ztfi_r1stdcost,
        lt_supp           LIKE STANDARD TABLE OF ls_supp,
        lt_ztfi_cost_sgm  LIKE STANDARD TABLE OF ls_ztfi_cost_sgm,
        lt_sgm            LIKE STANDARD TABLE OF ls_cost,
        ls_ztfi_cost_itm1 TYPE ztfi_cost_itm1, " --- FMANCOSU - Insert 18.10.2022 12:03:40
        li_ztfi_cost_itm1 TYPE STANDARD TABLE OF ztfi_cost_itm1, " --- FMANCOSU - Insert 18.10.2022 12:03:40
        ls_ztfi_cost_itm2 TYPE ztfi_cost_itm2, " --- FMANCOSU - Insert 18.10.2022 12:03:36
        li_ztfi_cost_itm2 TYPE STANDARD TABLE OF ztfi_cost_itm2, " --- FMANCOSU - Insert 18.10.2022 12:03:36
        lv_date           LIKE sy-datum,
        lv_datab          LIKE sy-datum,
        lv_datbi          LIKE sy-datum.
  CONSTANTS: lc_peinh LIKE ztfi_r1stdcost-peinh VALUE 1000.
  DATA: lv_stdcostl_99 LIKE ztfi_r1stdcost-stdcostl. "DDEBATTISTA 11.06.26


  DATA: BEGIN OF ls_segment,
          bwkey           LIKE ztfi_r1stdcost-bwkey,
          zvers           LIKE ztfi_r1stdcost-zvers,
          zctyp           LIKE ztfi_r1stdcost-zctyp,
          model           LIKE ztfi_r1stdcost-model,
          parte           LIKE ztfi_r1stdcost-parte,
          color           LIKE ztfi_r1stdcost-color,
          size1           LIKE ztfi_r1stdcost-size1,
          size2           LIKE ztfi_r1stdcost-size2,
          variant         LIKE ztfi_r1stdcost-variant,
          fsh_season_year LIKE ztfi_r1stdcost-fsh_season_year,
          fsh_season      LIKE ztfi_r1stdcost-fsh_season,
          waers           LIKE ztfi_r1stdcost-waers,
          datab           LIKE ztfi_r1stdcost-datab,
          datbi           LIKE ztfi_r1stdcost-datbi,
          ziddoc          LIKE ztfi_r1stdcost-ziddoc,
          stdcostl        LIKE ztfi_r1stdcost-stdcostl,
          peinh           LIKE ztfi_r1stdcost-peinh,
          meins           LIKE ztfi_r1stdcost-meins,
          data_ins        LIKE ztfi_r1stdcost-data_ins,
          oper_ins        LIKE ztfi_r1stdcost-oper_ins,
          data_mod        LIKE ztfi_r1stdcost-data_mod,
          oper_mod        LIKE ztfi_r1stdcost-oper_mod,
        END OF ls_segment.
  DATA: lt_segment LIKE STANDARD TABLE OF ls_segment.

  LOOP AT idoc_contrl.
    LOOP AT idoc_data WHERE docnum = idoc_contrl-docnum. "#EC CI_STDSEQ

      " --- FMANCOSU - Begin 18.10.2022 11:59:35
      IF idoc_data-segnam = 'ZTFI_COST_SGM'.

        ls_ztfi_cost_sgm = idoc_data-sdata.
*        APPEND ls_ztfi_cost_sgm TO lt_ztfi_cost_sgm.
*        CLEAR ls_ztfi_cost_sgm.
      ELSEIF idoc_data-segnam = 'ZTFI_COST_ITM1'.

        ls_ztfi_cost_itm1 = idoc_data-sdata.
        APPEND ls_ztfi_cost_itm1 TO li_ztfi_cost_itm1.
        CLEAR ls_ztfi_cost_itm1.
      ELSEIF idoc_data-segnam = 'ZTFI_COST_ITM2'.

        ls_ztfi_cost_itm2 = idoc_data-sdata.
        APPEND ls_ztfi_cost_itm2 TO li_ztfi_cost_itm2.
        CLEAR ls_ztfi_cost_itm2.
      ENDIF.

    ENDLOOP.

    " --- FMANCOSU - Begin 30.01.2023 14:49:02
    SELECT SINGLE zoutput
    FROM ztmd_badi13
    WHERE zinput = @ls_ztfi_cost_sgm-meins
    INTO @DATA(lv_zoutput_meins).
    " --- FMANCOSU - End 30.01.2023 14:49:02

    IF NOT li_ztfi_cost_itm1 IS INITIAL.

      SELECT zvcod,
      zind
      FROM ztfi_r1indvoc
      INNER JOIN @li_ztfi_cost_itm1 AS li_ztfi_cost_itm1  ##ITAB_KEY_IN_SELECT
      ON ztfi_r1indvoc~zvcod = li_ztfi_cost_itm1~zzvoccod
      WHERE ztfi_r1indvoc~zvers = @ls_ztfi_cost_sgm-zvers
      AND ztfi_r1indvoc~zctyp = @ls_ztfi_cost_sgm-zctyp
      INTO TABLE @DATA(li_ztfi_r1indvoc).

    ENDIF.

    IF NOT li_ztfi_cost_itm2 IS INITIAL.

      SELECT zvcod,
      zind
      FROM ztfi_r1indvoc
      INNER JOIN @li_ztfi_cost_itm2 AS li_ztfi_cost_itm2  ##ITAB_KEY_IN_SELECT
      ON ztfi_r1indvoc~zvcod = li_ztfi_cost_itm2~zzvoccod
      WHERE ztfi_r1indvoc~zvers = @ls_ztfi_cost_sgm-zvers
      AND ztfi_r1indvoc~zctyp = @ls_ztfi_cost_sgm-zctyp
      APPENDING TABLE @li_ztfi_r1indvoc.

    ENDIF.

    IF NOT li_ztfi_r1indvoc IS INITIAL .
      SORT li_ztfi_r1indvoc BY zvcod.
    ENDIF.

*   START DDEBATTISTA 11.06.26 - Lettura voci esclusione per ZCTYP=099
    IF ls_ztfi_cost_sgm-zvers = '90' AND ls_ztfi_cost_sgm-zctyp = '90'
    AND ( ( ls_ztfi_cost_sgm-bwkey = '01' AND ls_ztfi_cost_sgm-model IS NOT INITIAL )
    OR ( ls_ztfi_cost_sgm-bwkey = '99' AND ls_ztfi_cost_sgm-model IS NOT INITIAL ) ).

      IF NOT li_ztfi_cost_itm1 IS INITIAL.
        SELECT zvcod,
        zind
        FROM ztfi_r1indvoc
        INNER JOIN @li_ztfi_cost_itm1 AS li_itm1_99  ##ITAB_KEY_IN_SELECT
        ON ztfi_r1indvoc~zvcod = li_itm1_99~zzvoccod
        WHERE ztfi_r1indvoc~zvers = '90'
        AND ztfi_r1indvoc~zctyp = '99'
        INTO TABLE @DATA(li_ztfi_r1indvoc_99).
      ENDIF.

      IF NOT li_ztfi_cost_itm2 IS INITIAL.
        SELECT zvcod,
        zind
        FROM ztfi_r1indvoc
        INNER JOIN @li_ztfi_cost_itm2 AS li_itm2_99  ##ITAB_KEY_IN_SELECT
        ON ztfi_r1indvoc~zvcod = li_itm2_99~zzvoccod
        WHERE ztfi_r1indvoc~zvers = '90'
        AND ztfi_r1indvoc~zctyp = '99'
        APPENDING TABLE @li_ztfi_r1indvoc_99.
      ENDIF.

      IF NOT li_ztfi_r1indvoc_99 IS INITIAL.
        SORT li_ztfi_r1indvoc_99 BY zvcod.
      ENDIF.

      CLEAR lv_stdcostl_99.

      IF NOT li_ztfi_cost_itm1 IS INITIAL.
        LOOP AT li_ztfi_cost_itm1
        ASSIGNING FIELD-SYMBOL(<lfs_itm1_99>).
          READ TABLE li_ztfi_r1indvoc_99
          ASSIGNING FIELD-SYMBOL(<lfs_indvoc_99>)
          WITH KEY zvcod = <lfs_itm1_99>-zzvoccod
          BINARY SEARCH.
          IF NOT sy-subrc IS INITIAL OR
          <lfs_indvoc_99>-zind IS INITIAL.
            lv_stdcostl_99 = lv_stdcostl_99 + <lfs_itm1_99>-zzstdcostl.
          ENDIF.
        ENDLOOP.
      ENDIF.

      IF NOT li_ztfi_cost_itm2 IS INITIAL.
        LOOP AT li_ztfi_cost_itm2
        ASSIGNING FIELD-SYMBOL(<lfs_itm2_99>).
          READ TABLE li_ztfi_r1indvoc_99
          ASSIGNING <lfs_indvoc_99>
          WITH KEY zvcod = <lfs_itm2_99>-zzvoccod
          BINARY SEARCH.
          IF NOT sy-subrc IS INITIAL OR
          <lfs_indvoc_99>-zind IS INITIAL.
            lv_stdcostl_99 = lv_stdcostl_99 + <lfs_itm2_99>-zzstdcostl.
          ENDIF.
        ENDLOOP.
      ENDIF.

    ENDIF.
*   END DDEBATTISTA 11.06.26

    IF NOT li_ztfi_cost_itm1 IS INITIAL.

      LOOP AT li_ztfi_cost_itm1
      ASSIGNING FIELD-SYMBOL(<lfs_ztfi_cost_itm1>).

        READ TABLE li_ztfi_r1indvoc
        ASSIGNING FIELD-SYMBOL(<lfs_ztfi_r1indvoc>)
        WITH KEY zvcod = <lfs_ztfi_cost_itm1>-zzvoccod
        BINARY SEARCH.
        IF NOT sy-subrc IS INITIAL OR
        <lfs_ztfi_r1indvoc>-zind IS INITIAL.

          ls_segment-stdcostl = ls_segment-stdcostl + <lfs_ztfi_cost_itm1>-zzstdcostl.
        ENDIF.
      ENDLOOP.
    ENDIF.

    IF NOT li_ztfi_cost_itm2 IS INITIAL.

      LOOP AT li_ztfi_cost_itm2
      ASSIGNING FIELD-SYMBOL(<lfs_ztfi_cost_itm2>).

        READ TABLE li_ztfi_r1indvoc
        ASSIGNING <lfs_ztfi_r1indvoc>
        WITH KEY zvcod = <lfs_ztfi_cost_itm2>-zzvoccod
        BINARY SEARCH.
        IF NOT sy-subrc IS INITIAL OR
        <lfs_ztfi_r1indvoc>-zind IS INITIAL.

          ls_segment-stdcostl = ls_segment-stdcostl + <lfs_ztfi_cost_itm2>-zzstdcostl.
        ENDIF.
      ENDLOOP.
    ENDIF.
    " --- FMANCOSU - End 18.10.2022 11:59:35

*    LOOP AT lt_ztfi_cost_sgm INTO ls_ztfi_cost_sgm.
    ls_segment-bwkey = ls_ztfi_cost_sgm-bwkey.
    ls_segment-zvers = ls_ztfi_cost_sgm-zvers.
    ls_segment-zctyp = ls_ztfi_cost_sgm-zctyp.
    ls_segment-model = ls_ztfi_cost_sgm-model.
    ls_segment-parte = ls_ztfi_cost_sgm-parte.
    ls_segment-color = ls_ztfi_cost_sgm-color.
    ls_segment-size1 = ls_ztfi_cost_sgm-size1.
    ls_segment-size2 = ls_ztfi_cost_sgm-size2.
    ls_segment-variant = ls_ztfi_cost_sgm-variant.
    ls_segment-fsh_season_year = ls_ztfi_cost_sgm-fsh_season_year.
    ls_segment-fsh_season = ls_ztfi_cost_sgm-fsh_season.
    ls_segment-waers  = ls_ztfi_cost_sgm-waers .
    ls_segment-datab  = ls_ztfi_cost_sgm-datab .
    ls_segment-datbi  = ls_ztfi_cost_sgm-datbi .
    ls_segment-ziddoc = ls_ztfi_cost_sgm-ziddoc.
*      ls_segment-stdcostl = ls_ztfi_cost_sgm-stdcostl.
    ls_segment-peinh = ls_ztfi_cost_sgm-peinh.
    ls_segment-meins = lv_zoutput_meins. "ls_ztfi_cost_sgm-meins.
    ls_segment-data_ins = ls_ztfi_cost_sgm-data_ins.
    ls_segment-oper_ins = ls_ztfi_cost_sgm-oper_ins.
    ls_segment-data_mod = ls_ztfi_cost_sgm-data_mod.
    ls_segment-oper_mod = ls_ztfi_cost_sgm-oper_mod.


*   START DDEBATTISTA 11.06.26 - Gestione ZCTYP 099
*   BWKEY=99 + ZVERS=090 + ZCTYP=090: salva un solo record con ZCTYP=099
    IF ls_ztfi_cost_sgm-bwkey = '99' AND ls_ztfi_cost_sgm-zvers = '90'
    AND ls_ztfi_cost_sgm-zctyp = '90'.
      ls_segment-zctyp = '99'.
      ls_segment-stdcostl = lv_stdcostl_99 / lc_peinh.
      ls_segment-peinh = 1.
    ENDIF.

    APPEND ls_segment TO lt_segment.

*   BWKEY=01 + ZVERS=090 + ZCTYP=090 + MODEL not blank: duplica con ZCTYP=099
    IF ls_ztfi_cost_sgm-bwkey = '01' AND ls_ztfi_cost_sgm-zvers = '90'
    AND ls_ztfi_cost_sgm-zctyp = '90' AND ls_ztfi_cost_sgm-model IS NOT INITIAL.
      ls_segment-zctyp = '99'.
      ls_segment-stdcostl = lv_stdcostl_99 / lc_peinh.
      ls_segment-peinh = 1.

      APPEND ls_segment TO lt_segment.
    ENDIF.
*   END DDEBATTISTA 11.06.26

    CLEAR ls_segment.
*    ENDLOOP. " --- FMANCOSU - Insert 19.10.2022 09:19:38

    SELECT *                                  "#EC CI_ALL_FIELDS_NEEDED
    FROM ztfi_r1stdcost
    INTO TABLE @DATA(lt_cost)
          FOR ALL ENTRIES IN @lt_segment
          WHERE bwkey = @lt_segment-bwkey AND zvers = @lt_segment-zvers AND zctyp = @lt_segment-zctyp
          AND model = @lt_segment-model AND parte = @lt_segment-parte AND color = @lt_segment-color
          AND size1 = @lt_segment-size1 AND size2 = @lt_segment-size2 AND variant = @lt_segment-variant
          AND fsh_season_year = @lt_segment-fsh_season_year AND fsh_season = @lt_segment-fsh_season
          AND waers = @lt_segment-waers AND datab <= @lt_segment-datab AND datbi >= @lt_segment-datab. "#EC CI_FAE_NO_LINES_OK                         "#EC CI_ALL_FIELDS_NEEDED



    LOOP AT lt_segment INTO ls_segment.

      READ TABLE lt_cost INTO ls_cost WITH KEY           "#EC CI_STDSEQ
      bwkey = ls_segment-bwkey
      zvers = ls_segment-zvers
      zctyp = ls_segment-zctyp
      model = ls_segment-model
      parte = ls_segment-parte
      color = ls_segment-color
      size1 = ls_segment-size1
      size2 = ls_segment-size2
      variant = ls_segment-variant
      fsh_season_year = ls_segment-fsh_season_year
      fsh_season = ls_segment-fsh_season
      waers = ls_segment-waers.
      IF sy-subrc IS INITIAL.

        IF ls_cost-datab < ls_segment-datab.

          IF ls_cost-datbi IS INITIAL OR
          ls_cost-datbi = '99991231'.

            CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
              EXPORTING
                date      = ls_segment-datab
                days      = 1
                months    = 0
                signum    = '-'
                years     = 0
              IMPORTING
                calc_date = lv_date.

            ls_cost-datbi = lv_date.
*          ls_cost-erdat = sy-datum.
*          ls_cost-erzet = sy-uzeit.
*          ls_cost-ernam = sy-uname.
            ls_cost-aedat = sy-datum.
            ls_cost-aenzt = sy-uzeit.
            ls_cost-usnam = sy-uname.
            APPEND ls_cost TO lt_supp.
            ls_cost-bwkey = ls_segment-bwkey.
            ls_cost-zvers = ls_segment-zvers.
            ls_cost-zctyp = ls_segment-zctyp.
            ls_cost-model = ls_segment-model.
            ls_cost-parte = ls_segment-parte.
            ls_cost-color = ls_segment-color.
            ls_cost-size1 = ls_segment-size1.
            ls_cost-size2 = ls_segment-size2.
            ls_cost-variant = ls_segment-variant.
            ls_cost-fsh_season_year = ls_segment-fsh_season_year.
            ls_cost-fsh_season = ls_segment-fsh_season.
            ls_cost-waers = ls_segment-waers .
            ls_cost-datab = ls_segment-datab .
            ls_cost-datbi = '99991231' .
            ls_cost-ziddoc = ls_segment-ziddoc.
            ls_cost-stdcostl = ls_segment-stdcostl.
            ls_cost-peinh = ls_segment-peinh.
            ls_cost-meins = ls_segment-meins.
            ls_cost-data_ins = ls_segment-data_ins.
            ls_cost-oper_ins = ls_segment-oper_ins.
            ls_cost-data_mod = ls_segment-data_mod.
            ls_cost-oper_mod = ls_segment-oper_mod.
            ls_cost-erdat = sy-datum.
            ls_cost-erzet = sy-uzeit.
            ls_cost-ernam = sy-uname.
*          ls_cost-aedat = sy-datum.
*          ls_cost-aenzt = sy-uzeit.
*          ls_cost-usnam = sy-uname.
            ls_cost-idoc_num = idoc_contrl-docnum. " --- FMANCOSU - Insert 11.11.2022 10:14:56

            APPEND ls_cost TO lt_supp.
          ENDIF.
        ELSEIF ls_cost-datab = ls_segment-datab.

          IF ls_cost-datbi IS INITIAL OR
          ls_cost-datbi = '99991231'.

            ls_cost-bwkey = ls_segment-bwkey.
            ls_cost-zvers = ls_segment-zvers.
            ls_cost-zctyp = ls_segment-zctyp.
            ls_cost-model = ls_segment-model.
            ls_cost-parte = ls_segment-parte.
            ls_cost-color = ls_segment-color.
            ls_cost-size1 = ls_segment-size1.
            ls_cost-size2 = ls_segment-size2.
            ls_cost-variant = ls_segment-variant.
            ls_cost-fsh_season_year = ls_segment-fsh_season_year.
            ls_cost-fsh_season = ls_segment-fsh_season.
            ls_cost-waers = ls_segment-waers .
            ls_cost-datab = ls_segment-datab .
            ls_cost-datbi = '99991231' .
            ls_cost-ziddoc = ls_segment-ziddoc.
            ls_cost-stdcostl = ls_segment-stdcostl.
            ls_cost-peinh = ls_segment-peinh.
            ls_cost-meins = ls_segment-meins.
            ls_cost-data_ins = ls_segment-data_ins.
            ls_cost-oper_ins = ls_segment-oper_ins.
            ls_cost-data_mod = ls_segment-data_mod.
            ls_cost-oper_mod = ls_segment-oper_mod.
*          ls_cost-erdat = sy-datum.
*          ls_cost-erzet = sy-uzeit.
*          ls_cost-ernam = sy-uname.
            ls_cost-aedat = sy-datum.
            ls_cost-aenzt = sy-uzeit.
            ls_cost-usnam = sy-uname.
            ls_cost-idoc_num = idoc_contrl-docnum. " --- FMANCOSU - Insert 11.11.2022 10:14:56

            APPEND ls_cost TO lt_supp.
          ENDIF.
        ENDIF.
      ELSE.
        ls_cost-bwkey = ls_segment-bwkey.
        ls_cost-zvers = ls_segment-zvers.
        ls_cost-zctyp = ls_segment-zctyp.
        ls_cost-model = ls_segment-model.
        ls_cost-parte = ls_segment-parte.
        ls_cost-color = ls_segment-color.
        ls_cost-size1 = ls_segment-size1.
        ls_cost-size2 = ls_segment-size2.
        ls_cost-variant = ls_segment-variant.
        ls_cost-fsh_season_year = ls_segment-fsh_season_year.
        ls_cost-fsh_season = ls_segment-fsh_season.
        ls_cost-waers = ls_segment-waers .
        ls_cost-datab = ls_segment-datab .
        ls_cost-datbi = '99991231' .
        ls_cost-ziddoc = ls_segment-ziddoc.
        ls_cost-stdcostl = ls_segment-stdcostl.
        ls_cost-peinh = ls_segment-peinh.
        ls_cost-meins = ls_segment-meins.
        ls_cost-data_ins = ls_segment-data_ins.
        ls_cost-oper_ins = ls_segment-oper_ins.
        ls_cost-data_mod = ls_segment-data_mod.
        ls_cost-oper_mod = ls_segment-oper_mod.
        ls_cost-erdat = sy-datum.
        ls_cost-erzet = sy-uzeit.
        ls_cost-ernam = sy-uname.
*        ls_cost-aedat = sy-datum.
*        ls_cost-aenzt = sy-uzeit.
*        ls_cost-usnam = sy-uname.
        ls_cost-idoc_num = idoc_contrl-docnum. " --- FMANCOSU - Insert 11.11.2022 10:14:56

        APPEND ls_cost TO lt_supp.
      ENDIF.
      CLEAR ls_cost.
    ENDLOOP.

    MODIFY ztfi_r1stdcost FROM TABLE lt_supp.
    IF sy-subrc IS INITIAL.
      COMMIT WORK.
      idoc_status-docnum = idoc_contrl-docnum.
      idoc_status-status = '53'.
      idoc_status-msgty = 'S'.
      idoc_status-msgid = '00'.
      idoc_status-msgno = '398'.
      idoc_status-msgv1 = TEXT-002.
      idoc_status-msgv4 = space.
      APPEND idoc_status.
    ELSE.
      idoc_status-docnum = idoc_contrl-docnum.
      idoc_status-status = '51'.
      idoc_status-msgty = 'E'.
      idoc_status-msgid = '00'.
      idoc_status-msgno = '398'.
      idoc_status-msgv1 =  TEXT-001.
      idoc_status-msgv4 = space.
      APPEND idoc_status.
    ENDIF.

  ENDLOOP.

ENDFUNCTION.                                             "#EC CI_VALPAR