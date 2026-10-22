**----------------------------------------------------------------------*
***INCLUDE Z_ACTFREDUT_F02.
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Form auth_check
*&---------------------------------------------------------------------*
FORM auth_check.

*Begin of A.Scotti 01.10.2026

*  SORT so_bukrs[] BY low.
*  LOOP AT so_bukrs[] ASSIGNING FIELD-SYMBOL(<fs_bukrs>).
*    DATA lv_bukrs TYPE bukrs.
*    IF <fs_bukrs>-low NE lv_bukrs.
*      lv_bukrs = <fs_bukrs>-low.
*      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
*      ID 'ACTVT' FIELD '03'
*      ID 'BUKRS' FIELD lv_bukrs.
*      IF sy-subrc <> 0.
*        MESSAGE 'Non sei autorizzato a visualizzare questa Società' TYPE 'S'DISPLAY LIKE 'E'.
*        LEAVE LIST-PROCESSING.
*      ENDIF.
*    ENDIF.
*    CLEAR lv_bukrs.
*  ENDLOOP.
*
*ENDFORM.

  SELECT bukrs
     FROM t001
     WHERE bukrs IN @so_bukrs[]
     INTO TABLE @DATA(lt_bukrs_auth).

  LOOP AT lt_bukrs_auth INTO DATA(lv_bukrs_auth).

    AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
      ID 'ACTVT' FIELD '03'
      ID 'BUKRS' FIELD lv_bukrs_auth.

    IF sy-subrc <> 0.
      MESSAGE 'You are not authorized to display this Company Code'
        TYPE 'S'
        DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.

  ENDLOOP.

*End of A.Scotti 01.10.2026

ENDFORM.



*&---------------------------------------------------------------------*
*& Form get_data
*&---------------------------------------------------------------------*
FORM get_data.

*  PERFORM get_default_data. Mod A.Scotti 01.10.2026
  PERFORM get_actfedut_perfedut.
  PERFORM get_percogs.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_default_data
*&---------------------------------------------------------------------*
*FORM get_default_data.
*
*  DATA: lv_kokrs     TYPE kokrs.
*
*  FREE: gv_poper_pm, gv_ryear_pm.
*
** get previous period
*  CALL METHOD cl_fagl_r_obj_co_services=>get_previous_period
*    EXPORTING
*      iv_kokrs           = lv_kokrs
*      iv_gjahr           = pa_ryear
*      iv_period          = pa_poper
*      iv_periv           = 'K0'
*    IMPORTING
*      ev_previous_period = gv_poper_pm
*      ev_gjahr           = gv_ryear_pm
*    EXCEPTIONS
*      error_occured      = 1
*      OTHERS             = 2.
*  IF sy-subrc <> 0.
**     Implement suitable error handling here
*  ENDIF.
*
*ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_actfedut_perfedut
*&---------------------------------------------------------------------*
*FORM get_actfedut_perfedut.
*
*  DATA: ls_actfredut    TYPE ty_actfredut,
*        lv_hsl_month_fe TYPE acdoca-hsl,
*        lv_hsl_month_du TYPE acdoca-hsl,
*        lv_hsl_month_pm TYPE acdoca-hsl.
*
*
*****************************************************
** Fill tables:
**     gt_actfredut
**     gt_actcost_prc
*****************************************************
*
*  SELECT DISTINCT bukrs, waers
*    FROM t001
*      INTO TABLE @DATA(lt_curr)
*        WHERE bukrs IN @so_bukrs[].
**Inizio modifiche Gabriele Giovannangeli 18/05/2026
**  SELECT  rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
**    FROM acdoca
**      WHERE ( ( poper = @pa_poper AND ryear = @pa_ryear ) OR ( poper = @gv_poper_pm AND ryear = @gv_ryear_pm ) )
**        AND rbukrs IN @so_bukrs
**        AND ( racct IN @gr_hkont_fre[] OR racct IN @gr_hkont_dut[] OR racct IN @gr_hkont_pur[] )
**        AND rldnr = '0L'
**          INTO TABLE @DATA(lt_acdoca).
*
*  SELECT  rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
*    FROM acdoca
*      WHERE ( ( poper = @pa_poper AND ryear = @pa_ryear ) OR ( poper = @gv_poper_pm AND ryear = @gv_ryear_pm ) )
*        AND rbukrs IN @so_bukrs
*        AND werks IN @so_werks
*        AND ( racct IN @gr_hkont_fre[] OR racct IN @gr_hkont_dut[] OR racct IN @gr_hkont_pur[] )
*        AND rldnr = '0L'
*          INTO TABLE @DATA(lt_acdoca).
**Fine modifiche Gabriele Giovannangeli 18/05/2026
*  LOOP AT lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).
*
*    FREE ls_actfredut.
*    MOVE-CORRESPONDING <fs_acdoca> TO ls_actfredut.
*
**   Fill GT_ACTFREDUT-TYPEVAL
*    IF <fs_acdoca>-poper = pa_poper.
*      ls_actfredut-typeval   = co_currmonth.
*      ls_actfredut-typeval_d = co_currmonth_long.
*    ELSE.
*      CONTINUE.
*      ls_actfredut-typeval   = co_prevmonth.
*      ls_actfredut-typeval_d = co_prevmonth_long.
*      ls_actfredut-poper     = pa_poper.
*      ls_actfredut-ryear     = pa_ryear.
*    ENDIF.
*
**   Fill GT_ACTFREDUT-TYPEEXP
*    IF gr_hkont_fre[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_fre[].
*      ls_actfredut-typeexp   = co_fe.
*      ls_actfredut-typeexp_d = co_fe_long.
*    ENDIF.
*    IF gr_hkont_dut[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_dut[].
*      ls_actfredut-typeexp   = co_du.
*      ls_actfredut-typeexp_d = co_du_long.
*    ENDIF.
*    IF gr_hkont_pur[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_pur[].
*      ls_actfredut-typeexp   = co_pm.
*      ls_actfredut-typeexp_d = co_pm_long.
*    ENDIF.
*
**   Collect for PM and CM
*    COLLECT ls_actfredut INTO gt_actfredut.
*    CLEAR ls_actfredut.
*  ENDLOOP.
*  LOOP AT so_bukrs[] ASSIGNING FIELD-SYMBOL(<fs_bukrs>).
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_afd>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                      typeexp = co_pm
*                                                                      typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_fredut>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                           typeexp = co_pm
*                                                                           typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_pm.
*        ls_actfredut-typeexp_d = co_pm_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
**        APPEND ls_actfredut TO gt_actfredut.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_fe
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_fe
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_fe.
*        ls_actfredut-typeexp_d = co_fe_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
**        APPEND ls_actfredut TO gt_actfredut.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_du
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_du
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_du.
*        ls_actfredut-typeexp_d = co_du_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
**        APPEND ls_actfredut TO gt_actfredut.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*  ENDLOOP.
*
*  CONCATENATE pa_ryear pa_poper+1(2) '01' INTO DATA(lv_date_start).
*  DATA: lv_date TYPE sy-datum.
*  lv_date = lv_date_start.
*  CALL FUNCTION 'LAST_DAY_OF_MONTHS'
*    EXPORTING
*      day_in            = lv_date
*    IMPORTING
*      last_day_of_month = gv_date_end
*    EXCEPTIONS
*      day_in_no_date    = 1
*      OTHERS            = 2.
*
*  DATA: lv_date_init TYPE sy-datum.
*  lv_date_init = gv_date_end.
*  lv_date_init+6(2) = '01'.
*  CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
*    EXPORTING
*      date      = lv_date_init
*      days      = '00'
*      months    = '01'
*      signum    = '+'
*      years     = '00'
*    IMPORTING
*      calc_date = gv_date_next.
*
*  LOOP AT so_bukrs[] INTO DATA(ls_rows).
*    CLEAR gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_pm.
*    gs_actfredut-typeexp_d = co_pm_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act>) WITH KEY rbukrs  = ls_rows-low
*                                                                      typeexp = co_pm.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_fe.
*    gs_actfredut-typeexp_d = co_fe_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_fe.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_du.
*    gs_actfredut-typeexp_d = co_du_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_du.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*  ENDLOOP.
*
*  SELECT DISTINCT *
*    FROM ztco_matactval
*      INTO TABLE @DATA(lt_mat)
*        WHERE rbukrs IN @so_bukrs[]
*          AND poper = @gv_poper_pm
*          AND werks IN @so_werks    "Modifica Gabriele Giovannangeli 18/05/2026
*          AND ryear = @gv_ryear_pm
*          AND bklas in @gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*
*  DATA: lv_stkvalmp TYPE acdoca-hsl,
*        lv_stkvalfr TYPE acdoca-hsl,
*        lv_stkvaldu TYPE acdoca-hsl.
*
*  LOOP AT lt_mat ASSIGNING FIELD-SYMBOL(<fs_mat>).
*    lv_stkvalmp += <fs_mat>-stkvalmp.
*    lv_stkvalfr += <fs_mat>-stkvalfr.
*    lv_stkvaldu += <fs_mat>-stkvaldu.
*  ENDLOOP.
*
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_pm>) WHERE poper  = gv_date_next+4(2)
*                                                            AND ryear   = gv_date_next(4)
*                                                            AND typeval = co_prevmonth.
*    IF <fs_act_pm>-typeexp = co_pm.
*      <fs_act_pm>-hsl = lv_stkvalmp.
*    ELSEIF <fs_act_pm>-typeexp = co_fe.
*      <fs_act_pm>-hsl = lv_stkvalfr.
*    ELSEIF <fs_act_pm>-typeexp = co_du.
*      <fs_act_pm>-hsl = lv_stkvaldu.
*    ENDIF.
*    <fs_act_pm>-poper = pa_poper.
*    <fs_act_pm>-ryear = pa_ryear.
*  ENDLOOP.
*
*  "--- 2) Aggiungo una riga di subtotale per ogni (A,B)
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut_collect>) WHERE typeval = co_prevmonth.
*    MOVE-CORRESPONDING <fs_actfredut_collect> TO ls_actfredut.
*    ls_actfredut-typeval   = co_cumulative.
*    ls_actfredut-typeval_d = co_cumulative_long.
*    CLEAR: ls_actfredut-racct, ls_actfredut-hsl.
*
*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty>) WHERE rbukrs  = ls_actfredut-rbukrs
*                                                                    AND typeexp = ls_actfredut-typeexp
*                                                                    AND typeval <> co_cumulative.
*      IF ls_actfredut-rhcur IS INITIAL.
*        ls_actfredut-rhcur = <fs_freightduty>-rhcur.
*      ENDIF.
*      ls_actfredut-hsl += <fs_freightduty>-hsl.
*    ENDLOOP.
*
**    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty>) WITH KEY rbukrs = ls_actfredut-rbukrs
**                                                                              typeexp = ls_actfredut-typeexp
**                                                                              typeval = co_prevmonth.
**    IF sy-subrc EQ 0.
**      ls_actfredut-racct = <fs_freightduty>-racct.
**      ls_actfredut-rhcur = <fs_freightduty>-rhcur.
**      READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty2>) WITH KEY rbukrs = ls_actfredut-rbukrs
**                                                                                 typeexp = ls_actfredut-typeexp
**                                                                                 typeval = co_currmonth.
**      IF sy-subrc EQ 0.
**        ls_actfredut-hsl = <fs_freightduty>-hsl + <fs_freightduty2>-hsl.
**      ELSE.
**        ls_actfredut-hsl = <fs_freightduty>-hsl.
**      ENDIF.
**    ENDIF.
*
*    APPEND ls_actfredut TO gt_actfredut.
*    CLEAR ls_actfredut.
*
*  ENDLOOP.
*
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_frdu>) WHERE rhcur IS INITIAL.
*    READ TABLE lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr>) WITH KEY bukrs = <fs_frdu>-rbukrs.
*    IF sy-subrc EQ 0.
*      <fs_frdu>-rhcur = <fs_curr>-waers.
*    ENDIF.
*  ENDLOOP.
*
*  SORT gt_actfredut.
*
*****************************************************
** Fill table:
**     kzs2
*****************************************************
**For calculating Estimated freight and duties element,
**for each O/H Rate (Z001 = Freight, Z002 = Duties)
**Freight Standard percentage valid for the month (POPER) and year (RYEAR) selected
*****************************************************
*
*  SELECT a038~kschl, a038~bukrs,a038~datab, a038~datbi, konp~kbetr
*    FROM a038
*    INNER JOIN konp ON konp~knumh = a038~knumh
*                   AND konp~kappl = a038~kappl
*                   AND konp~kschl = a038~kschl
*    WHERE a038~kappl = 'KA'
*    AND ( a038~kschl = 'Z001' OR a038~kschl = 'Z002' )
*    AND a038~datab <= @lv_date_start
*    AND a038~datbi >= @gv_date_end
*    INTO TABLE @DATA(lt_kzs2).
*
*  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>) WHERE typeval = co_cumulative.
*    CLEAR gs_actcost_prc.
*    gs_actcost_prc-poper  = <fs_actfredut>-poper.
*    gs_actcost_prc-ryear  = <fs_actfredut>-ryear.
*    gs_actcost_prc-rbukrs = <fs_actfredut>-rbukrs.
*    gs_actcost_prc-rhcur  = <fs_actfredut>-rhcur.
*    gs_actcost_prc-pmprc  = 100.
*    "STANDARD
*    gs_actcost_prc-valtype = co_s.
*    gs_actcost_prc-valtype_d = co_s_long.
*    READ TABLE lt_kzs2 ASSIGNING FIELD-SYMBOL(<fs_kzs2>) WITH KEY kschl = 'Z001'
*                                                                  bukrs = gs_actcost_prc-rbukrs.
*    IF sy-subrc EQ 0.
*      gs_actcost_prc-frprc = <fs_kzs2>-kbetr / 10.
*      DATA(lv_frprc_standard) = gs_actcost_prc-frprc.
*    ENDIF.
*    READ TABLE lt_kzs2 ASSIGNING <fs_kzs2> WITH KEY kschl = 'Z002'
*                                                    bukrs = gs_actcost_prc-rbukrs.
*    IF sy-subrc EQ 0.
*      gs_actcost_prc-duprc = <fs_kzs2>-kbetr / 10.
*      DATA(lv_duprc_standard) = gs_actcost_prc-duprc.
*    ENDIF.
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc-valtype,
*           gs_actcost_prc-frprc,
*           gs_actcost_prc-duprc.
*    "MONTHLY
*    gs_actcost_prc-valtype = co_m.
*    gs_actcost_prc-valtype_d = co_m_long.
*    CLEAR: lv_hsl_month_fe,
*           lv_hsl_month_du,
*           lv_hsl_month_pm.
**    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_fe>) WITH KEY poper   = <fs_actfredut>-poper
**                                                                         ryear   = <fs_actfredut>-ryear
**                                                                         rbukrs  = <fs_actfredut>-rbukrs
**                                                                         typeexp = co_fe
**                                                                         typeval = co_currmonth.
**    IF sy-subrc EQ 0.
**      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
**                                                                           ryear   = <fs_actfredut>-ryear
**                                                                           rbukrs  = <fs_actfredut>-rbukrs
**                                                                           typeexp = co_pm
**                                                                           typeval = co_currmonth.
**      IF sy-subrc EQ 0.
**        gs_actcost_prc-frprc = ( <fs_act_fe>-hsl / <fs_act_pm>-hsl ) * 100.
**      ENDIF.
**    ENDIF.
**
**    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_du>) WITH KEY poper   = <fs_actfredut>-poper
**                                                                         ryear   = <fs_actfredut>-ryear
**                                                                         rbukrs  = <fs_actfredut>-rbukrs
**                                                                         typeexp = co_du
**                                                                         typeval = co_currmonth.
**    IF sy-subrc EQ 0.
**      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
**                                                             ryear   = <fs_actfredut>-ryear
**                                                             rbukrs  = <fs_actfredut>-rbukrs
**                                                             typeexp = co_pm
**                                                             typeval = co_currmonth.
**      IF sy-subrc EQ 0.
**        gs_actcost_prc-duprc = ( <fs_act_du>-hsl / <fs_act_pm>-hsl ) * 100.
**      ENDIF.
**    ENDIF.
*
*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_fe>) WHERE poper   = <fs_actfredut>-poper
*                                                               AND ryear   = <fs_actfredut>-ryear
*                                                               AND rbukrs  = <fs_actfredut>-rbukrs
*                                                               AND typeexp = co_fe
*                                                               AND typeval = co_currmonth.
*      lv_hsl_month_fe += <fs_act_fe>-hsl.
*    ENDLOOP.
*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_du>) WHERE poper   = <fs_actfredut>-poper
*                                                               AND ryear   = <fs_actfredut>-ryear
*                                                               AND rbukrs  = <fs_actfredut>-rbukrs
*                                                               AND typeexp = co_du
*                                                               AND typeval = co_currmonth.
*      lv_hsl_month_du += <fs_act_du>-hsl.
*    ENDLOOP.
*    LOOP AT gt_actfredut ASSIGNING <fs_act_pm> WHERE poper   = <fs_actfredut>-poper
*                                                 AND ryear   = <fs_actfredut>-ryear
*                                                 AND rbukrs  = <fs_actfredut>-rbukrs
*                                                 AND typeexp = co_pm
*                                                 AND typeval = co_currmonth.
*      lv_hsl_month_pm += <fs_act_pm>-hsl.
*    ENDLOOP.
*    IF lv_hsl_month_pm IS NOT INITIAL.
*      gs_actcost_prc-frprc = ( lv_hsl_month_fe / lv_hsl_month_pm ) * 100.
*      gs_actcost_prc-duprc = ( lv_hsl_month_du / lv_hsl_month_pm ) * 100.
*    ELSE.
*      gs_actcost_prc-frprc = lv_hsl_month_fe.
*      gs_actcost_prc-duprc = lv_hsl_month_du.
*    ENDIF.
*
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc-valtype,
*           gs_actcost_prc-frprc,
*           gs_actcost_prc-duprc.
*
*
*
*    "CUMULATIVE
*    gs_actcost_prc-valtype = co_c.
*    gs_actcost_prc-valtype_d = co_c_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act_fe> WITH KEY poper   = <fs_actfredut>-poper
*                                                           ryear   = <fs_actfredut>-ryear
*                                                           rbukrs  = <fs_actfredut>-rbukrs
*                                                           typeexp = co_fe
*                                                           typeval = co_cumulative.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
*                                                             ryear   = <fs_actfredut>-ryear
*                                                             rbukrs  = <fs_actfredut>-rbukrs
*                                                             typeexp = co_pm
*                                                             typeval = co_cumulative.
*      IF sy-subrc EQ 0.
*        IF <fs_act_pm>-hsl IS NOT INITIAL.
*          gs_actcost_prc-frprc = ( <fs_act_fe>-hsl / <fs_act_pm>-hsl ) * 100.
*        ELSE.
*          gs_actcost_prc-frprc = <fs_act_fe>-hsl.
*        ENDIF.
*        DATA(lv_frprc_cumulative) = gs_actcost_prc-frprc.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_act_du> WITH KEY poper   = <fs_actfredut>-poper
*                                                           ryear   = <fs_actfredut>-ryear
*                                                           rbukrs  = <fs_actfredut>-rbukrs
*                                                           typeexp = co_du
*                                                           typeval = co_cumulative.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
*                                                             ryear   = <fs_actfredut>-ryear
*                                                             rbukrs  = <fs_actfredut>-rbukrs
*                                                             typeexp = co_pm
*                                                             typeval = co_cumulative.
*      IF sy-subrc EQ 0.
*        IF <fs_act_pm>-hsl IS NOT INITIAL.
*          gs_actcost_prc-duprc = ( <fs_act_du>-hsl / <fs_act_pm>-hsl ) * 100.
*        ELSE.
*          gs_actcost_prc-duprc = <fs_act_du>-hsl.
*        ENDIF.
*        DATA(lv_duprc_cumulative) = gs_actcost_prc-duprc.
*      ENDIF.
*    ENDIF.
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc-valtype,
*           gs_actcost_prc-frprc,
*           gs_actcost_prc-duprc.
*    "DELTA
*    gs_actcost_prc-valtype = co_d.
*    gs_actcost_prc-valtype_d = co_d_long.
*    gs_actcost_prc-frprc = lv_frprc_cumulative - lv_frprc_standard.
*    gs_actcost_prc-duprc = lv_duprc_cumulative - lv_duprc_standard.
*    APPEND gs_actcost_prc TO gt_actcost_prc.
*    CLEAR: gs_actcost_prc,
*           lv_frprc_cumulative,
*           lv_frprc_standard,
*           lv_duprc_cumulative,
*           lv_duprc_standard.
*  ENDLOOP.
*  SORT gt_actcost_prc.
*  DELETE ADJACENT DUPLICATES FROM gt_actcost_prc.
*
*ENDFORM.
FORM get_actfedut_perfedut.

*Begin of A.Scotti 30.09.2026 ****
  DATA: lv_date_ytd_start TYPE sy-datum.
  CONCATENATE pa_ryear '0101' INTO lv_date_ytd_start.
*End of A.Scotti 30.09.2026 ****

  DATA: ls_actfredut    TYPE ty_actfredut,
        lv_hsl_month_fe TYPE acdoca-hsl,
        lv_hsl_month_du TYPE acdoca-hsl,
        lv_hsl_month_pm TYPE acdoca-hsl.


****************************************************
* Fill tables:
*     gt_actfredut
*     gt_actcost_prc
****************************************************

  SELECT DISTINCT bukrs, waers
    FROM t001
      INTO TABLE @DATA(lt_curr)
        WHERE bukrs IN @so_bukrs[].

  CONCATENATE pa_ryear pa_poper+1(2) '01' INTO DATA(lv_date_start).
  DATA: lv_date TYPE sy-datum.
  lv_date = lv_date_start.
  CALL FUNCTION 'LAST_DAY_OF_MONTHS'
    EXPORTING
      day_in            = lv_date
    IMPORTING
      last_day_of_month = gv_date_end
    EXCEPTIONS
      day_in_no_date    = 1
      OTHERS            = 2.

*Begin of A.Scotti 30.09.2026 ****
*  SELECT  rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
*    FROM acdoca
*      WHERE ( ( poper = @pa_poper AND ryear = @pa_ryear ) OR ( poper = @gv_poper_pm AND ryear = @gv_ryear_pm ) )
*        AND rbukrs IN @so_bukrs
*        AND werks IN @so_werks
*        AND ( racct IN @gr_hkont_fre[] OR racct IN @gr_hkont_dut[] OR racct IN @gr_hkont_pur[] )
*        AND rldnr = '0L'
*          INTO TABLE @DATA(lt_acdoca).

  SELECT rldnr, rbukrs, gjahr, belnr, docln, ryear, poper, hsl, racct, rhcur
    FROM acdoca
    WHERE budat BETWEEN @lv_date_ytd_start AND @gv_date_end
      AND ryear = @pa_ryear "Anno invece che mese
      AND rbukrs IN @so_bukrs
      AND werks IN @so_werks
      AND ( racct IN @gr_hkont_fre[]
         OR racct IN @gr_hkont_dut[]
         OR racct IN @gr_hkont_pur[] )
      AND rldnr = '0L'
    INTO TABLE @DATA(lt_acdoca).
*End of A.Scotti 30.09.2026 ****

  LOOP AT lt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).

    FREE ls_actfredut.
    MOVE-CORRESPONDING <fs_acdoca> TO ls_actfredut.

*Begin of A.Scotti 30.09.2026 ****
**   Fill GT_ACTFREDUT-TYPEVAL
*    IF <fs_acdoca>-poper = pa_poper.
*      ls_actfredut-typeval   = co_currmonth.
*      ls_actfredut-typeval_d = co_currmonth_long.
*    ELSE.
*      CONTINUE.
*      ls_actfredut-typeval   = co_prevmonth.
*      ls_actfredut-typeval_d = co_prevmonth_long.
*      ls_actfredut-poper     = pa_poper.
*      ls_actfredut-ryear     = pa_ryear.
*    ENDIF.

* Fill GT_ACTFREDUT-TYPEVAL - YTD
    ls_actfredut-typeval = co_currmonth.
    ls_actfredut-typeval_d = co_currmonth_long.
    ls_actfredut-poper = pa_poper.
    ls_actfredut-ryear = pa_ryear.
*End of A.Scotti 30.09.2026 ****

*   Fill GT_ACTFREDUT-TYPEEXP
    IF gr_hkont_fre[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_fre[].
      ls_actfredut-typeexp   = co_fe.
      ls_actfredut-typeexp_d = co_fe_long.
    ENDIF.
    IF gr_hkont_dut[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_dut[].
      ls_actfredut-typeexp   = co_du.
      ls_actfredut-typeexp_d = co_du_long.
    ENDIF.
    IF gr_hkont_pur[] IS NOT INITIAL AND <fs_acdoca>-racct IN gr_hkont_pur[].
      ls_actfredut-typeexp   = co_pm.
      ls_actfredut-typeexp_d = co_pm_long.
    ENDIF.

*   Collect for PM and CM
    COLLECT ls_actfredut INTO gt_actfredut.
    CLEAR ls_actfredut.
  ENDLOOP.

* Begin of Mod. A.Scotti 01.10.2026
*  LOOP AT so_bukrs[] ASSIGNING FIELD-SYMBOL(<fs_bukrs>).
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_afd>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                      typeexp = co_pm
*                                                                      typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_fredut>) WITH KEY rbukrs = <fs_bukrs>-low
*                                                                           typeexp = co_pm
*                                                                           typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_pm.
*        ls_actfredut-typeexp_d = co_pm_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_fe
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_fe
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_fe.
*        ls_actfredut-typeexp_d = co_fe_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*    READ TABLE gt_actfredut ASSIGNING <fs_afd> WITH KEY rbukrs = <fs_bukrs>-low
*                                                        typeexp = co_du
*                                                        typeval = co_currmonth.
*    IF sy-subrc EQ 0.
*      READ TABLE gt_actfredut ASSIGNING <fs_fredut> WITH KEY rbukrs = <fs_bukrs>-low
*                                                             typeexp = co_du
*                                                             typeval = co_prevmonth.
*      IF sy-subrc NE 0.
*        CLEAR ls_actfredut.
*        ls_actfredut-rbukrs    = <fs_bukrs>-low.
*        ls_actfredut-poper     = pa_poper.
*        ls_actfredut-ryear     = pa_ryear.
*        ls_actfredut-racct     = <fs_afd>-racct.
*        ls_actfredut-rhcur     = <fs_afd>-rhcur.
*        ls_actfredut-typeexp   = co_du.
*        ls_actfredut-typeexp_d = co_du_long.
*        ls_actfredut-typeval   = co_prevmonth.
*        ls_actfredut-typeval_d = co_prevmonth_long.
*        ls_actfredut-hsl       = 50000.
*        CLEAR ls_actfredut.
*      ENDIF.
*    ENDIF.
*  ENDLOOP.
* End of Mod. A.Scotti



  DATA: lv_date_init TYPE sy-datum.
  lv_date_init = gv_date_end.
  lv_date_init+6(2) = '01'.
  CALL FUNCTION 'RP_CALC_DATE_IN_INTERVAL'
    EXPORTING
      date      = lv_date_init
      days      = '00'
      months    = '01'
      signum    = '+'
      years     = '00'
    IMPORTING
      calc_date = gv_date_next.


*Begin of A.Scotti 30.09.2026 ****

*  LOOP AT so_bukrs[] INTO DATA(ls_rows).
*    CLEAR gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_pm.
*    gs_actfredut-typeexp_d = co_pm_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act>) WITH KEY rbukrs  = ls_rows-low
*                                                                      typeexp = co_pm.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_fe.
*    gs_actfredut-typeexp_d = co_fe_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_fe.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*    gs_actfredut-poper     = gv_date_next+4(2).
*    gs_actfredut-ryear     = gv_date_next(4).
*    gs_actfredut-rbukrs    = ls_rows-low.
*    gs_actfredut-typeexp   = co_du.
*    gs_actfredut-typeexp_d = co_du_long.
*    gs_actfredut-typeval   = co_prevmonth.
*    gs_actfredut-typeval_d = co_prevmonth_long.
*    READ TABLE gt_actfredut ASSIGNING <fs_act> WITH KEY rbukrs = ls_rows-low
*                                                        typeexp = co_du.
*    IF sy-subrc EQ 0.
*      gs_actfredut-racct = <fs_act>-racct.
*      gs_actfredut-rhcur = <fs_act>-rhcur.
*    ENDIF.
*    gs_actfredut-hsl   = 0.
*    APPEND gs_actfredut TO gt_actfredut.
*    CLEAR: gs_actfredut.
*  ENDLOOP.


* Create Opening Inventory rows for all selected company codes
  LOOP AT lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr_open>).

    CLEAR gs_actfredut.
*  gs_actfredut-poper = gv_date_next+4(2). "Mod A.Scotti
*  gs_actfredut-ryear = gv_date_next(4).   "Mod A.Scotti
    gs_actfredut-poper = pa_poper.
    gs_actfredut-ryear = pa_ryear.
    gs_actfredut-rbukrs = <fs_curr_open>-bukrs.
    gs_actfredut-rhcur = <fs_curr_open>-waers.
    gs_actfredut-typeexp = co_pm.
    gs_actfredut-typeexp_d = co_pm_long.
    gs_actfredut-typeval = co_prevmonth.
    gs_actfredut-typeval_d = co_prevmonth_long.

* Begin of A.Scotti 05.10.2026

*  READ TABLE gt_actfredut
*    ASSIGNING FIELD-SYMBOL(<fs_act>)
*    WITH KEY rbukrs = <fs_curr_open>-bukrs
*             typeexp = co_pm.
*
*  IF sy-subrc = 0.
*    gs_actfredut-racct = <fs_act>-racct.
*  ENDIF.
*

* Previous FY Purchase account from Z_INVENTORIES

    READ TABLE gr_hkont_inv
      ASSIGNING FIELD-SYMBOL(<fs_inv_purchase_acc>)
      WITH KEY sign = 'I'
               option = 'EQ'.

    IF sy-subrc = 0.
      gs_actfredut-racct = <fs_inv_purchase_acc>-low.
    ENDIF.

* End of A.Scotti 05.10.2026

    gs_actfredut-hsl = 0.
    APPEND gs_actfredut TO gt_actfredut.


    CLEAR gs_actfredut.
*  gs_actfredut-poper = gv_date_next+4(2). "Mod A.Scotti
*  gs_actfredut-ryear = gv_date_next(4).   "Mod A.Scotti
    gs_actfredut-poper = pa_poper.
    gs_actfredut-ryear = pa_ryear.
    gs_actfredut-rbukrs = <fs_curr_open>-bukrs.
    gs_actfredut-rhcur = <fs_curr_open>-waers.
    gs_actfredut-typeexp = co_fe.
    gs_actfredut-typeexp_d = co_fe_long.
    gs_actfredut-typeval = co_prevmonth.
    gs_actfredut-typeval_d = co_prevmonth_long.

* Begin of A.Scotti 05.10.2026
*  READ TABLE gt_actfredut
*    ASSIGNING <fs_act>
*    WITH KEY rbukrs = <fs_curr_open>-bukrs
*             typeexp = co_fe.
*
*  IF sy-subrc = 0.
*    gs_actfredut-racct = <fs_act>-racct.
*  ENDIF.

* Previous FY Freight account from Z_INVENTORIES_OVH

    READ TABLE gr_hkont_inv_ovh
      ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_acc_fe>)
      WITH KEY sign = 'I'
               option = 'EQ'.

    IF sy-subrc = 0.
      gs_actfredut-racct = <fs_inv_ovh_acc_fe>-low.
    ENDIF.

* End of A.Scotti 05.10.2026

    gs_actfredut-hsl = 0.
    APPEND gs_actfredut TO gt_actfredut.


    CLEAR gs_actfredut.
*  gs_actfredut-poper = gv_date_next+4(2). "Mod A.Scotti 01.10.2026
*  gs_actfredut-ryear = gv_date_next(4).   "Mod A.Scotti 01.10.2026
    gs_actfredut-poper = pa_poper.
    gs_actfredut-ryear = pa_ryear.
    gs_actfredut-rbukrs = <fs_curr_open>-bukrs.
    gs_actfredut-rhcur = <fs_curr_open>-waers.
    gs_actfredut-typeexp = co_du.
    gs_actfredut-typeexp_d = co_du_long.
    gs_actfredut-typeval = co_prevmonth.
    gs_actfredut-typeval_d = co_prevmonth_long.


* Begin of A.Scotti 05.10.2026
*  READ TABLE gt_actfredut
*    ASSIGNING <fs_act>
*    WITH KEY rbukrs = <fs_curr_open>-bukrs
*             typeexp = co_du.
*
*  IF sy-subrc = 0.
*    gs_actfredut-racct = <fs_act>-racct.
*  ENDIF.

* Previous FY Duties account from Z_INVENTORIES_OVH

    READ TABLE gr_hkont_inv_ovh
      ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_acc_du>)
      WITH KEY sign = 'I'
               option = 'EQ'.

    IF sy-subrc = 0.
      gs_actfredut-racct = <fs_inv_ovh_acc_du>-low.
    ENDIF.

* End of A.Scotti 05.10.2026

    gs_actfredut-hsl = 0.
    APPEND gs_actfredut TO gt_actfredut.

  ENDLOOP.

  DATA: lv_prev_fyear    TYPE acdoca-ryear,
        lv_prev_dec      TYPE acdoca-poper VALUE '012',
        lv_prev_year_end TYPE sy-datum.

  lv_prev_fyear = pa_ryear - 1.

* Begin of A.Scotti 05.10.2026
  CONCATENATE lv_prev_fyear '1231'
    INTO lv_prev_year_end.
* End of A.Scotti 05.10.2026

*  SELECT DISTINCT *
*    FROM ztco_matactval
*      INTO TABLE @DATA(lt_mat)
*        WHERE rbukrs IN @so_bukrs[]
*          AND poper = @gv_poper_pm
*          AND werks IN @so_werks
*          AND ryear = @gv_ryear_pm
*          AND bklas IN @gr_bklas.


  SELECT DISTINCT *
    FROM ztco_matactval
      INTO TABLE @DATA(lt_mat)
        WHERE rbukrs IN @so_bukrs[]
          AND poper = @lv_prev_dec
          AND werks IN @so_werks
          AND ryear = @lv_prev_fyear
          AND bklas IN @gr_bklas.


*Societa senza storico al 31/12 dell'anno precedente -> gestione cutover
  DATA lt_bukrs_cutover TYPE SORTED TABLE OF bukrs
                        WITH UNIQUE KEY table_line.

  LOOP AT lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr_cutover>).

    READ TABLE lt_mat
      WITH KEY rbukrs = <fs_curr_cutover>-bukrs
      TRANSPORTING NO FIELDS.

    IF sy-subrc <> 0.
      INSERT <fs_curr_cutover>-bukrs
        INTO TABLE lt_bukrs_cutover.
    ENDIF.

  ENDLOOP.

* Recupero Opening Inventory per societa in cutover
  TYPES: BEGIN OF ty_inv_balance,
           rbukrs TYPE bukrs,
           racct  TYPE saknr,
           rhcur  TYPE waers,
           hsl    TYPE acdoca-hsl,
         END OF ty_inv_balance.
*
*  DATA: lt_inv_balance TYPE TABLE OF ty_inv_balance,
*        ls_balance     TYPE fagl_emu_s_bseg_amounts2,
*        lv_inv_account TYPE racct.

  DATA: lt_inv_balance_pur TYPE TABLE OF ty_inv_balance,
        lt_inv_balance_ovh TYPE TABLE OF ty_inv_balance,
        ls_balance         TYPE fagl_emu_s_bseg_amounts2,
        lv_inv_account     TYPE racct.

  LOOP AT lt_bukrs_cutover INTO DATA(lv_bukrs_cutover).

    READ TABLE lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr_inv>)
      WITH KEY bukrs = lv_bukrs_cutover.

    IF sy-subrc <> 0.
      CONTINUE.
    ENDIF.

    LOOP AT gr_hkont_inv ASSIGNING FIELD-SYMBOL(<fs_inv_range>)
      WHERE sign = 'I'
        AND option = 'EQ'.

      CLEAR: ls_balance,
             lv_inv_account.

      lv_inv_account = <fs_inv_range>-low.

      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          input  = lv_inv_account
        IMPORTING
          output = lv_inv_account.



**** Begin of A,Scotti 06.10.2026 *****
*      CALL FUNCTION 'FAGL_GET_ACCOUNT_BALANCE'
*        EXPORTING
*          id_ryear         = lv_prev_fyear
*          id_rbukrs        = lv_bukrs_cutover
*          id_racct         = lv_inv_account
*          id_rldnr         = '0L'
*          id_poper         = lv_prev_dec
*          id_include_cf    = 'X'
*        IMPORTING
*          es_balance       = ls_balance
*        EXCEPTIONS
*          no_balance_found = 1
*          OTHERS           = 2.
*
*      CASE sy-subrc.
*
*        WHEN 0.
*          APPEND VALUE #(
*            rbukrs = lv_bukrs_cutover
*            racct = lv_inv_account
*            rhcur = <fs_curr_inv>-waers
*            hsl = ls_balance-hsl
*          ) TO lt_inv_balance_pur.
*
*        WHEN 1.
*          APPEND VALUE #(
*            rbukrs = lv_bukrs_cutover
*            racct = lv_inv_account
*            rhcur = <fs_curr_inv>-waers
*            hsl = 0
*          ) TO lt_inv_balance_pur.
*
*        WHEN OTHERS.
*          MESSAGE |Error retrieving balance for account { lv_inv_account } and company code { lv_bukrs_cutover }|
*            TYPE 'E'.
*
*      ENDCASE.


* Cutover Purchase: all postings up to 31.12.N-1.
* Period 000 is excluded to avoid counting balance carryforward records.

* Begin of A.Scotti 06.10.2026
* Opening balance at 31.12.N-1 from balance carryforward of year N

*SELECT SUM( hsl )
*  FROM acdoca
*  WHERE rldnr = '0L'
*    AND rbukrs = @lv_bukrs_cutover
*    AND racct = @lv_inv_account
*    AND budat <= @lv_prev_year_end
*    AND poper <> '000'
*  INTO @DATA(lv_inv_hsl_pur).

* Begin of A.Scotti 06.10.2026
* Purchase opening balance:
* sum yearly movements up to N-1, excluding carry forward

DATA: lv_year_loop TYPE gjahr,
      lv_first_year TYPE gjahr,
      lv_inv_hsl_pur TYPE acdoca-hsl,
      lv_yearly_balance TYPE fagl_emu_s_bseg_amounts2.

CLEAR: lv_inv_hsl_pur,
       lv_first_year.

SELECT MIN( ryear )
  FROM acdoca
  WHERE rldnr = '0L'
    AND rbukrs = @lv_bukrs_cutover
    AND racct = @lv_inv_account
    AND poper <> '000'
    AND ryear <= @lv_prev_fyear
  INTO @lv_first_year.

IF lv_first_year IS NOT INITIAL.

  lv_year_loop = lv_first_year.

  WHILE lv_year_loop <= lv_prev_fyear.

    CLEAR lv_yearly_balance.

    CALL FUNCTION 'FAGL_GET_ACCOUNT_BALANCE'
      EXPORTING
        id_ryear = lv_year_loop
        id_rbukrs = lv_bukrs_cutover
        id_racct = lv_inv_account
        id_rldnr = '0L'
        id_poper = '016'
        id_include_cf = space
      IMPORTING
        es_balance = lv_yearly_balance
      EXCEPTIONS
        no_balance_found = 1
        OTHERS = 2.

    IF sy-subrc = 0.
      lv_inv_hsl_pur =
        lv_inv_hsl_pur + lv_yearly_balance-hsl.
    ENDIF.

    lv_year_loop = lv_year_loop + 1.

  ENDWHILE.

ENDIF.

APPEND VALUE #(
  rbukrs = lv_bukrs_cutover
  racct = lv_inv_account
  rhcur = <fs_curr_inv>-waers
  hsl = lv_inv_hsl_pur
) TO lt_inv_balance_pur.

* End of A.Scotti 06.10.2026

*APPEND VALUE #(
*  rbukrs = lv_bukrs_cutover
*  racct = lv_inv_account
*  rhcur = <fs_curr_inv>-waers
*  hsl = lv_inv_hsl_pur
*) TO lt_inv_balance_pur.

* End of A.Scotti 06.10.2026



    ENDLOOP.


* Begin of A.Scotti 05.10.2026
* Retrieve Inventory Overhead balances from dedicated set
DATA: lv_year_loop_ovh TYPE gjahr,
      lv_first_year_ovh TYPE gjahr,
      lv_inv_hsl_ovh TYPE acdoca-hsl,
      ls_yearly_balance_ovh TYPE fagl_emu_s_bseg_amounts2.

LOOP AT gr_hkont_inv_ovh ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_range>)
  WHERE sign = 'I'
    AND option = 'EQ'.

  CLEAR: lv_inv_account,
         lv_inv_hsl_ovh,
         lv_first_year_ovh,
         lv_year_loop_ovh,
         ls_yearly_balance_ovh.

  lv_inv_account = <fs_inv_ovh_range>-low.

  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      input = lv_inv_account
    IMPORTING
      output = lv_inv_account.

  SELECT MIN( ryear )
    FROM acdoca
    WHERE rldnr = '0L'
      AND rbukrs = @lv_bukrs_cutover
      AND racct = @lv_inv_account
      AND poper <> '000'
      AND ryear <= @lv_prev_fyear
    INTO @lv_first_year_ovh.

  IF lv_first_year_ovh IS NOT INITIAL.

    lv_year_loop_ovh = lv_first_year_ovh.

    WHILE lv_year_loop_ovh <= lv_prev_fyear.

      CLEAR ls_yearly_balance_ovh.

      CALL FUNCTION 'FAGL_GET_ACCOUNT_BALANCE'
        EXPORTING
          id_ryear = lv_year_loop_ovh
          id_rbukrs = lv_bukrs_cutover
          id_racct = lv_inv_account
          id_rldnr = '0L'
          id_poper = '016'
          id_include_cf = space
        IMPORTING
          es_balance = ls_yearly_balance_ovh
        EXCEPTIONS
          no_balance_found = 1
          OTHERS = 2.

      IF sy-subrc = 0.
        lv_inv_hsl_ovh =
          lv_inv_hsl_ovh + ls_yearly_balance_ovh-hsl.
      ENDIF.

      lv_year_loop_ovh = lv_year_loop_ovh + 1.

    ENDWHILE.

  ENDIF.

  APPEND VALUE #(
    rbukrs = lv_bukrs_cutover
    racct = lv_inv_account
    rhcur = <fs_curr_inv>-waers
    hsl = lv_inv_hsl_ovh
  ) TO lt_inv_balance_ovh.

ENDLOOP.

* End of A.Scotti 05.10.2026

  ENDLOOP.
*End of A.Scotti 30.09.2026 ****
* --- FIX: somma per società anziché totale unico ---
  TYPES: BEGIN OF ty_mat_sum,
           rbukrs   TYPE bukrs,
           stkvalmp TYPE acdoca-hsl,
           stkvalfr TYPE acdoca-hsl,
           stkvaldu TYPE acdoca-hsl,
         END OF ty_mat_sum.

  DATA lt_mat_sum TYPE SORTED TABLE OF ty_mat_sum WITH UNIQUE KEY rbukrs.

  LOOP AT lt_mat ASSIGNING FIELD-SYMBOL(<fs_mat>).
    ASSIGN lt_mat_sum[ rbukrs = <fs_mat>-rbukrs ] TO FIELD-SYMBOL(<fs_sum>).
    IF sy-subrc <> 0.
      INSERT VALUE #( rbukrs = <fs_mat>-rbukrs ) INTO TABLE lt_mat_sum ASSIGNING <fs_sum>.
    ENDIF.
    <fs_sum>-stkvalmp += <fs_mat>-stkvalmp.
    <fs_sum>-stkvalfr += <fs_mat>-stkvalfr.
    <fs_sum>-stkvaldu += <fs_mat>-stkvaldu.
  ENDLOOP.


* --- FINE FIX ---


*** Begin of A.Scotti 30.09.2026
* --- CASE 2: Cutover - Opening Inventory from accounting ---

  DATA:
    lv_std_fr_cut  TYPE acdoca-hsl,
    lv_std_du_cut  TYPE acdoca-hsl,
    lv_std_tot_cut TYPE acdoca-hsl,
    lv_inv_mat_cut TYPE acdoca-hsl,
    lv_inv_ovh_cut TYPE acdoca-hsl.

* Standard Freight / Duties percentages used for Overhead split
  SELECT a038~kschl,
         a038~bukrs,
         a038~datab,
         a038~datbi,
         konp~kbetr
    FROM a038
    INNER JOIN konp
      ON konp~knumh = a038~knumh
     AND konp~kappl = a038~kappl
     AND konp~kschl = a038~kschl
    WHERE a038~kappl = 'KA'
      AND ( a038~kschl = 'Z001'
         OR a038~kschl = 'Z002' )
      AND a038~datab <= @lv_date_start
      AND a038~datbi >= @gv_date_end
    INTO TABLE @DATA(lt_kzs2_cutover).

  LOOP AT lt_bukrs_cutover INTO lv_bukrs_cutover.

    CLEAR:
      lv_std_fr_cut,
      lv_std_du_cut,
      lv_std_tot_cut,
      lv_inv_mat_cut,
      lv_inv_ovh_cut.

* Begin of A.Scotti 05.10.2026
* Inventory Purchase from dedicated Z_INVENTORIES set

    LOOP AT lt_inv_balance_pur
      ASSIGNING FIELD-SYMBOL(<fs_inv_mat_cut>)
      WHERE rbukrs = lv_bukrs_cutover.

      lv_inv_mat_cut = lv_inv_mat_cut + <fs_inv_mat_cut>-hsl.

    ENDLOOP.

    IF lv_inv_mat_cut IS INITIAL.
      MESSAGE |Inventory Purchase balance not found for company code { lv_bukrs_cutover }|
        TYPE 'E'.
    ENDIF.


* Inventory Overhead from dedicated Z_INVENTORIES_OVH set

    LOOP AT lt_inv_balance_ovh
      ASSIGNING FIELD-SYMBOL(<fs_inv_ovh_cut>)
      WHERE rbukrs = lv_bukrs_cutover.

      lv_inv_ovh_cut = lv_inv_ovh_cut + <fs_inv_ovh_cut>-hsl.

    ENDLOOP.

    IF lv_inv_ovh_cut IS INITIAL.
      MESSAGE |Inventory Overhead balance not found for company code { lv_bukrs_cutover }|
        TYPE 'E'.
    ENDIF.

* End of A.Scotti 05.10.2026

* Standard Freight percentage - Z001
    READ TABLE lt_kzs2_cutover
      ASSIGNING FIELD-SYMBOL(<fs_std_fr_cut>)
      WITH KEY kschl = 'Z001'
               bukrs = lv_bukrs_cutover.

    IF sy-subrc = 0.
      lv_std_fr_cut = <fs_std_fr_cut>-kbetr / 10.
    ENDIF.

* Standard Duties percentage - Z002
    READ TABLE lt_kzs2_cutover
      ASSIGNING FIELD-SYMBOL(<fs_std_du_cut>)
      WITH KEY kschl = 'Z002'
               bukrs = lv_bukrs_cutover.

    IF sy-subrc = 0.
      lv_std_du_cut = <fs_std_du_cut>-kbetr / 10.
    ENDIF.

    lv_std_tot_cut = lv_std_fr_cut + lv_std_du_cut.

    IF lv_std_tot_cut IS INITIAL.
      MESSAGE |Standard Freight/Duties percentages not found for company code { lv_bukrs_cutover }|
        TYPE 'E'.
    ENDIF.

* Create / retrieve company entry in opening inventory totals
    ASSIGN lt_mat_sum[ rbukrs = lv_bukrs_cutover ] TO <fs_sum>.

    IF sy-subrc <> 0.
      INSERT VALUE #( rbukrs = lv_bukrs_cutover )
        INTO TABLE lt_mat_sum
        ASSIGNING <fs_sum>.
    ENDIF.

* Inventory Purchase
    <fs_sum>-stkvalmp = lv_inv_mat_cut.

* Split Inventory Overhead proportionally
    <fs_sum>-stkvalfr = lv_inv_ovh_cut * lv_std_fr_cut / lv_std_tot_cut.

    <fs_sum>-stkvaldu = lv_inv_ovh_cut * lv_std_du_cut / lv_std_tot_cut.

  ENDLOOP.
* --- END CASE 2: Cutover ---

*Begin of A.Scotti 31.09.2026 ****
*LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_pm>) WHERE poper  = gv_date_next+4(2)
*                                                            AND ryear   = gv_date_next(4)
*                                                            AND typeval = co_prevmonth.
  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_pm>) WHERE poper   = pa_poper
                                                             AND ryear   = pa_ryear
                                                             AND typeval = co_prevmonth.
    ASSIGN lt_mat_sum[ rbukrs = <fs_act_pm>-rbukrs ] TO <fs_sum>.
    IF sy-subrc = 0.
      IF <fs_act_pm>-typeexp = co_pm.
        <fs_act_pm>-hsl = <fs_sum>-stkvalmp.
      ELSEIF <fs_act_pm>-typeexp = co_fe.
        <fs_act_pm>-hsl = <fs_sum>-stkvalfr.
      ELSEIF <fs_act_pm>-typeexp = co_du.
        <fs_act_pm>-hsl = <fs_sum>-stkvaldu.
      ENDIF.
    ENDIF.
    <fs_act_pm>-poper = pa_poper.
    <fs_act_pm>-ryear = pa_ryear.
  ENDLOOP.

*** End of A.Scotti 30.09.2026


  "--- 2) Aggiungo una riga di subtotale per ogni (A,B)
  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut_collect>) WHERE typeval = co_prevmonth.
    MOVE-CORRESPONDING <fs_actfredut_collect> TO ls_actfredut.
    ls_actfredut-typeval   = co_cumulative.
    ls_actfredut-typeval_d = co_cumulative_long.
    CLEAR: ls_actfredut-racct, ls_actfredut-hsl.

    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_freightduty>) WHERE rbukrs  = ls_actfredut-rbukrs
                                                                    AND typeexp = ls_actfredut-typeexp
                                                                    AND typeval <> co_cumulative.
      IF ls_actfredut-rhcur IS INITIAL.
        ls_actfredut-rhcur = <fs_freightduty>-rhcur.
      ENDIF.
      ls_actfredut-hsl += <fs_freightduty>-hsl.
    ENDLOOP.

    APPEND ls_actfredut TO gt_actfredut.
    CLEAR ls_actfredut.

  ENDLOOP.

  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_frdu>) WHERE rhcur IS INITIAL.
    READ TABLE lt_curr ASSIGNING FIELD-SYMBOL(<fs_curr>) WITH KEY bukrs = <fs_frdu>-rbukrs.
    IF sy-subrc EQ 0.
      <fs_frdu>-rhcur = <fs_curr>-waers.
    ENDIF.
  ENDLOOP.

  SORT gt_actfredut.

****************************************************
* Fill table:
*     kzs2
****************************************************

  SELECT a038~kschl, a038~bukrs, a038~datab, a038~datbi, konp~kbetr
    FROM a038
    INNER JOIN konp ON konp~knumh = a038~knumh
                   AND konp~kappl = a038~kappl
                   AND konp~kschl = a038~kschl
    WHERE a038~kappl = 'KA'
    AND ( a038~kschl = 'Z001' OR a038~kschl = 'Z002' )
    AND a038~datab <= @lv_date_start
    AND a038~datbi >= @gv_date_end
    INTO TABLE @DATA(lt_kzs2).

  LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>) WHERE typeval = co_cumulative.
    CLEAR gs_actcost_prc.
    gs_actcost_prc-poper  = <fs_actfredut>-poper.
    gs_actcost_prc-ryear  = <fs_actfredut>-ryear.
    gs_actcost_prc-rbukrs = <fs_actfredut>-rbukrs.
    gs_actcost_prc-rhcur  = <fs_actfredut>-rhcur.
    gs_actcost_prc-pmprc  = 100.
    "STANDARD
    gs_actcost_prc-valtype = co_s.
    gs_actcost_prc-valtype_d = co_s_long.
    READ TABLE lt_kzs2 ASSIGNING FIELD-SYMBOL(<fs_kzs2>) WITH KEY kschl = 'Z001'
                                                                  bukrs = gs_actcost_prc-rbukrs.
    IF sy-subrc EQ 0.
      gs_actcost_prc-frprc = <fs_kzs2>-kbetr / 10.
      DATA(lv_frprc_standard) = gs_actcost_prc-frprc.
    ENDIF.
    READ TABLE lt_kzs2 ASSIGNING <fs_kzs2> WITH KEY kschl = 'Z002'
                                                    bukrs = gs_actcost_prc-rbukrs.
    IF sy-subrc EQ 0.
      gs_actcost_prc-duprc = <fs_kzs2>-kbetr / 10.
      DATA(lv_duprc_standard) = gs_actcost_prc-duprc.
    ENDIF.
    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc-valtype,
           gs_actcost_prc-frprc,
           gs_actcost_prc-duprc.
    "MONTHLY
    gs_actcost_prc-valtype = co_m.
    gs_actcost_prc-valtype_d = co_m_long.
    CLEAR: lv_hsl_month_fe,
           lv_hsl_month_du,
           lv_hsl_month_pm.

    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_fe>) WHERE poper   = <fs_actfredut>-poper
                                                               AND ryear   = <fs_actfredut>-ryear
                                                               AND rbukrs  = <fs_actfredut>-rbukrs
                                                               AND typeexp = co_fe
                                                               AND typeval = co_currmonth.
      lv_hsl_month_fe += <fs_act_fe>-hsl.
    ENDLOOP.
    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_act_du>) WHERE poper   = <fs_actfredut>-poper
                                                               AND ryear   = <fs_actfredut>-ryear
                                                               AND rbukrs  = <fs_actfredut>-rbukrs
                                                               AND typeexp = co_du
                                                               AND typeval = co_currmonth.
      lv_hsl_month_du += <fs_act_du>-hsl.
    ENDLOOP.
    LOOP AT gt_actfredut ASSIGNING <fs_act_pm> WHERE poper   = <fs_actfredut>-poper
                                                 AND ryear   = <fs_actfredut>-ryear
                                                 AND rbukrs  = <fs_actfredut>-rbukrs
                                                 AND typeexp = co_pm
                                                 AND typeval = co_currmonth.
      lv_hsl_month_pm += <fs_act_pm>-hsl.
    ENDLOOP.
    IF lv_hsl_month_pm IS NOT INITIAL.
      gs_actcost_prc-frprc = ( lv_hsl_month_fe / lv_hsl_month_pm ) * 100.
      gs_actcost_prc-duprc = ( lv_hsl_month_du / lv_hsl_month_pm ) * 100.
    ELSE.
      gs_actcost_prc-frprc = lv_hsl_month_fe.
      gs_actcost_prc-duprc = lv_hsl_month_du.
    ENDIF.

    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc-valtype,
           gs_actcost_prc-frprc,
           gs_actcost_prc-duprc.

    "CUMULATIVE
    gs_actcost_prc-valtype = co_c.
    gs_actcost_prc-valtype_d = co_c_long.
    READ TABLE gt_actfredut ASSIGNING <fs_act_fe> WITH KEY poper   = <fs_actfredut>-poper
                                                           ryear   = <fs_actfredut>-ryear
                                                           rbukrs  = <fs_actfredut>-rbukrs
                                                           typeexp = co_fe
                                                           typeval = co_cumulative.
    IF sy-subrc EQ 0.
      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
                                                             ryear   = <fs_actfredut>-ryear
                                                             rbukrs  = <fs_actfredut>-rbukrs
                                                             typeexp = co_pm
                                                             typeval = co_cumulative.
      IF sy-subrc EQ 0.
        IF <fs_act_pm>-hsl IS NOT INITIAL.
          gs_actcost_prc-frprc = ( <fs_act_fe>-hsl / <fs_act_pm>-hsl ) * 100.
        ELSE.
          gs_actcost_prc-frprc = <fs_act_fe>-hsl.
        ENDIF.
        DATA(lv_frprc_cumulative) = gs_actcost_prc-frprc.
      ENDIF.
    ENDIF.
    READ TABLE gt_actfredut ASSIGNING <fs_act_du> WITH KEY poper   = <fs_actfredut>-poper
                                                           ryear   = <fs_actfredut>-ryear
                                                           rbukrs  = <fs_actfredut>-rbukrs
                                                           typeexp = co_du
                                                           typeval = co_cumulative.
    IF sy-subrc EQ 0.
      READ TABLE gt_actfredut ASSIGNING <fs_act_pm> WITH KEY poper   = <fs_actfredut>-poper
                                                             ryear   = <fs_actfredut>-ryear
                                                             rbukrs  = <fs_actfredut>-rbukrs
                                                             typeexp = co_pm
                                                             typeval = co_cumulative.
      IF sy-subrc EQ 0.
        IF <fs_act_pm>-hsl IS NOT INITIAL.
          gs_actcost_prc-duprc = ( <fs_act_du>-hsl / <fs_act_pm>-hsl ) * 100.
        ELSE.
          gs_actcost_prc-duprc = <fs_act_du>-hsl.
        ENDIF.
        DATA(lv_duprc_cumulative) = gs_actcost_prc-duprc.
      ENDIF.
    ENDIF.
    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc-valtype,
           gs_actcost_prc-frprc,
           gs_actcost_prc-duprc.
    "DELTA
    gs_actcost_prc-valtype = co_d.
    gs_actcost_prc-valtype_d = co_d_long.
    gs_actcost_prc-frprc = lv_frprc_cumulative - lv_frprc_standard.
    gs_actcost_prc-duprc = lv_duprc_cumulative - lv_duprc_standard.
    APPEND gs_actcost_prc TO gt_actcost_prc.
    CLEAR: gs_actcost_prc,
           lv_frprc_cumulative,
           lv_frprc_standard,
           lv_duprc_cumulative,
           lv_duprc_standard.
  ENDLOOP.
  SORT gt_actcost_prc.
  DELETE ADJACENT DUPLICATES FROM gt_actcost_prc.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form get_percogs
*&---------------------------------------------------------------------*
FORM get_percogs.

  DATA: lv_totmpval TYPE acdoca-hsl,
        lv_dlfrtot  TYPE acdoca-hsl,
        lv_dldutot  TYPE acdoca-hsl.
  DATA: lt_prc TYPE TABLE OF ztco_act_perc,
        ls_prc TYPE ztco_act_perc.
  DATA: lt_act_exp TYPE TABLE OF ztco_act_exp,
        ls_act_exp TYPE ztco_act_exp.

****************************************************
* Fill tables:
*     z_plnactval
****************************************************

  SELECT DISTINCT *
    FROM zcds_actfredut_plnact_relev( p_poper = @pa_poper,
                                      p_ryear = @pa_ryear )
      WHERE rbukrs IN @so_bukrs
        AND matnr NOT LIKE 'SAV%'
        AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
        AND bklas IN @gr_bklas    "L.A. - Fix: Filter BKLAS with set
        INTO CORRESPONDING FIELDS OF TABLE @gt_plnactval.
  IF gt_plnactval[] IS NOT INITIAL.
    SELECT DISTINCT *
      FROM zcds_actfredut_plnact_keph_max( p_poper = @pa_poper,
                                           p_ryear = @pa_ryear,
                                           p_date  = @gv_date_end )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
          INTO TABLE @DATA(lt_keph).

    SELECT DISTINCT *
      FROM zcds_actfredut_plnact_mldoc( p_poper = @pa_poper,
                                        p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
          AND bklas IN @gr_bklas                               "L.A. - Fix: Filter BKLAS with set
          INTO TABLE @DATA(lt_mldoc).

    SELECT DISTINCT *
      FROM zcds_actfredut_plnact_mldoc_n( p_poper = @pa_poper,
                                          p_ryear = @pa_ryear )
        WHERE rbukrs IN @so_bukrs
          AND werks IN @so_werks                               "Modifica Gabriele Giovannangeli 19/05/2026
          AND bklas IN @gr_bklas                               "L.A. - Fix: Filter BKLAS with set
          INTO TABLE @DATA(lt_mldoc_zero).
    IF lt_mldoc_zero IS NOT INITIAL.
      SELECT DISTINCT *
        FROM zcds_actfredut_mldoc_zero( p_poper = @pa_poper,
                                        p_ryear = @pa_ryear )
            INTO TABLE @DATA(lt_mldoc_zero_quant).
    ENDIF.

    SELECT DISTINCT bukrs, butxt, waers
      FROM t001
        INTO TABLE @DATA(lt_bukrs)
          WHERE bukrs IN @so_bukrs[].


    DATA(lt_mldoc_tot) = lt_mldoc.
    APPEND LINES OF lt_mldoc_zero TO lt_mldoc_tot.
    IF lt_mldoc_tot[] IS NOT INITIAL.
      SELECT DISTINCT werks, name1
        FROM t001w
          FOR ALL ENTRIES IN @lt_mldoc_tot
            WHERE werks EQ @lt_mldoc_tot-werks
              INTO TABLE @DATA(lt_werks).
      SELECT DISTINCT bklas, bkbez
        FROM t025t
          FOR ALL ENTRIES IN @lt_mldoc_tot
            WHERE bklas EQ @lt_mldoc_tot-bklas
              INTO TABLE @DATA(lt_bklas).
    ENDIF.
    SORT lt_mldoc_tot BY poper ryear rbukrs werks matnr kalnr ASCENDING posart DESCENDING.
    DELETE ADJACENT DUPLICATES FROM lt_mldoc_tot COMPARING poper ryear rbukrs werks matnr kalnr.

*    SORT gt_plnactval BY rbukrs ASCENDING.
*    LOOP AT gt_plnactval ASSIGNING FIELD-SYMBOL(<fs_plnactval>).
    LOOP AT lt_mldoc_tot ASSIGNING FIELD-SYMBOL(<fs_plnactval>).
      CLEAR gs_matactval.
      MOVE-CORRESPONDING <fs_plnactval> TO gs_matactval.
      IF gs_matactval-bklas IS INITIAL.
        gs_matactval-bklas = 'ZFNG'.
      ENDIF.
****************************************************
* Fill tables:
*     z_matactval
****************************************************
      READ TABLE lt_bklas ASSIGNING FIELD-SYMBOL(<fs_bklas>) WITH KEY bklas = <fs_plnactval>-bklas.
      IF sy-subrc EQ 0.
        gs_matactval-bkbez = <fs_bklas>-bkbez.
      ENDIF.
      READ TABLE lt_bukrs ASSIGNING FIELD-SYMBOL(<fs_bukrs>) WITH KEY bukrs = <fs_plnactval>-rbukrs.
      IF sy-subrc EQ 0.
        gs_matactval-butxt = <fs_bukrs>-butxt.
        gs_matactval-rhcur = <fs_bukrs>-waers.
      ENDIF.
      READ TABLE lt_werks ASSIGNING FIELD-SYMBOL(<fs_werks>) WITH KEY werks = <fs_plnactval>-werks.
      IF sy-subrc EQ 0.
        gs_matactval-name1 = <fs_werks>-name1.
      ENDIF.
      READ TABLE gt_actcost_prc ASSIGNING FIELD-SYMBOL(<fs_actcost_prc>) WITH KEY poper   = <fs_plnactval>-poper
                                                                                  ryear   = <fs_plnactval>-ryear
                                                                                  rbukrs  = <fs_plnactval>-rbukrs
                                                                                  valtype = co_s.
      IF sy-subrc EQ 0.
        gs_matactval-stdfrprc = <fs_actcost_prc>-frprc.
        gs_matactval-stdduprc = <fs_actcost_prc>-duprc.
        gs_matactval-rhcur    = <fs_actcost_prc>-rhcur.
      ENDIF.
      READ TABLE gt_actcost_prc ASSIGNING <fs_actcost_prc> WITH KEY poper   = <fs_plnactval>-poper
                                                                    ryear   = <fs_plnactval>-ryear
                                                                    rbukrs  = <fs_plnactval>-rbukrs
                                                                    valtype = co_c.
      IF sy-subrc EQ 0.
        gs_matactval-cmlfrprc = <fs_actcost_prc>-frprc.
        gs_matactval-cmlduprc = <fs_actcost_prc>-duprc.
      ENDIF.
      READ TABLE gt_actcost_prc ASSIGNING <fs_actcost_prc> WITH KEY poper   = <fs_plnactval>-poper
                                                                    ryear   = <fs_plnactval>-ryear
                                                                    rbukrs  = <fs_plnactval>-rbukrs
                                                                    valtype = co_d.
      IF sy-subrc EQ 0.
        gs_matactval-dltfrprc = <fs_actcost_prc>-frprc.
        gs_matactval-dltduprc = <fs_actcost_prc>-duprc.
      ENDIF.
      READ TABLE lt_keph ASSIGNING FIELD-SYMBOL(<fs_keph>) WITH KEY poper  = <fs_plnactval>-poper
                                                                    ryear  = <fs_plnactval>-ryear
                                                                    rbukrs = <fs_plnactval>-rbukrs
                                                                    werks  = <fs_plnactval>-werks
                                                                    matnr  = <fs_plnactval>-matnr
                                                                    kalnr  = <fs_plnactval>-kalnr.
      IF sy-subrc EQ 0.
        gs_matactval-kst001 = <fs_keph>-kst001.
        gs_matactval-kst004 = <fs_keph>-kst004.
        gs_matactval-kst006 = <fs_keph>-kst006.
      ENDIF.

      READ TABLE lt_mldoc ASSIGNING FIELD-SYMBOL(<fs_mldoc>) WITH KEY poper  = <fs_plnactval>-poper
                                                                      ryear  = <fs_plnactval>-ryear
                                                                      rbukrs = <fs_plnactval>-rbukrs
                                                                      werks  = <fs_plnactval>-werks
                                                                      matnr  = <fs_plnactval>-matnr
                                                                      kalnr  = <fs_plnactval>-kalnr.
      IF sy-subrc EQ 0.
        gs_matactval-docref  = <fs_mldoc>-docref.
        gs_matactval-curtp   = <fs_mldoc>-curtp.
        gs_matactval-posart  = <fs_mldoc>-posart.
        gs_matactval-jahrper = <fs_mldoc>-jahrper.
        gs_matactval-lbkum   = <fs_mldoc>-lbkum.
        gs_matactval-totmpval = <fs_mldoc>-tot.
        IF gs_matactval-lbkum IS NOT INITIAL.
          IF gs_matactval-kst001 - ( gs_matactval-totmpval / gs_matactval-lbkum ) NE 0.
            gs_matactval-cmlmpval = abs( gs_matactval-kst001 - ( gs_matactval-totmpval / gs_matactval-lbkum ) ).
          ELSE.
            gs_matactval-cmlmpval = gs_matactval-kst001.
          ENDIF.
        ELSE.
          gs_matactval-cmlmpval = gs_matactval-kst001.
        ENDIF.
        gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
        gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
        gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
        gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
        gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
        gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
        gs_matactval-dltttval = gs_matactval-dluttval * <fs_mldoc>-lbkum.
        gs_matactval-dlfrtot  = gs_matactval-dltfrval * <fs_mldoc>-lbkum.
        gs_matactval-dldutot  = gs_matactval-dltduval * <fs_mldoc>-lbkum.
        gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
        gs_matactval-cmtttval = gs_matactval-cmuttval * <fs_mldoc>-lbkum.
        DATA(lv_check) = abap_true.
      ELSE.
        gs_matactval-cmlmpval = gs_matactval-kst001.
        gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
        gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
        gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
        gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
        gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
        gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
        gs_matactval-dltttval = gs_matactval-dluttval * gs_matactval-lbkum.
        gs_matactval-dlfrtot  = gs_matactval-dltfrval * gs_matactval-lbkum.
        gs_matactval-dldutot  = gs_matactval-dltduval * gs_matactval-lbkum.
        gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
        gs_matactval-cmtttval = gs_matactval-cmuttval * gs_matactval-lbkum.
      ENDIF.

      IF lv_check IS INITIAL.
        READ TABLE lt_mldoc_zero ASSIGNING FIELD-SYMBOL(<fs_mldoc_zero>) WITH KEY poper  = <fs_plnactval>-poper
                                                                                  ryear  = <fs_plnactval>-ryear
                                                                                  rbukrs = <fs_plnactval>-rbukrs
                                                                                  werks  = <fs_plnactval>-werks
                                                                                  matnr  = <fs_plnactval>-matnr
                                                                                  kalnr  = <fs_plnactval>-kalnr.
        IF sy-subrc EQ 0.
          gs_matactval-docref  = <fs_mldoc_zero>-docref.
          gs_matactval-curtp   = <fs_mldoc_zero>-curtp.
          gs_matactval-posart  = <fs_mldoc_zero>-posart.
          gs_matactval-jahrper = <fs_mldoc_zero>-jahrper.
*          gs_matactval-process = <fs_mldoc_zero>-process.
          READ TABLE lt_mldoc_zero_quant ASSIGNING FIELD-SYMBOL(<fs_quant>) WITH KEY kalnr   = <fs_plnactval>-kalnr.
*                                                                                     process = <fs_mldoc_zero>-process.
          IF sy-subrc EQ 0.
            gs_matactval-totmpval =  <fs_mldoc_zero>-totll.
            IF  abs( <fs_quant>-quant ) IS NOT INITIAL.
              IF ( gs_matactval-totmpval / <fs_quant>-quant ) NE 0.
                gs_matactval-cmlmpval = abs( gs_matactval-totmpval / <fs_quant>-quant ).
              ELSE.
                gs_matactval-cmlmpval = gs_matactval-kst001.
              ENDIF.
            ELSE.
              gs_matactval-cmlmpval = gs_matactval-kst001.
            ENDIF.
            gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
            gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
            gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
            gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
            gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
            gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
            gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
            gs_matactval-cmtttval = gs_matactval-cmuttval * gs_matactval-lbkum.
          ENDIF.
        ELSE.
          gs_matactval-cmlmpval = gs_matactval-kst001.
          gs_matactval-dlmpval  = gs_matactval-cmlmpval - gs_matactval-kst001.
          gs_matactval-cmlfrval = gs_matactval-cmlmpval * ( gs_matactval-cmlfrprc / 100 ).
          gs_matactval-dltfrval = gs_matactval-cmlfrval - gs_matactval-kst004.
          gs_matactval-cmlduval = gs_matactval-cmlmpval * ( gs_matactval-cmlduprc / 100 ).
          gs_matactval-dltduval = gs_matactval-cmlduval - gs_matactval-kst006.
          gs_matactval-dluttval = gs_matactval-dlmpval  + gs_matactval-dltfrval + gs_matactval-dltduval.
          gs_matactval-cmuttval = gs_matactval-cmlmpval + gs_matactval-cmlfrval + gs_matactval-cmlduval.
          gs_matactval-cmtttval = gs_matactval-cmuttval * gs_matactval-lbkum.
        ENDIF.
      ENDIF.

      gs_matactval-stkvalmp = gs_matactval-cmlmpval * gs_matactval-lbkum.
      gs_matactval-stkvalfr = gs_matactval-cmlfrval * gs_matactval-lbkum.
      gs_matactval-stkvaldu = gs_matactval-cmlduval * gs_matactval-lbkum.

      gs_matactval-mandt = 100.
      APPEND gs_matactval TO gt_matactval.
      CLEAR: gs_matactval, lv_check.
    ENDLOOP.

    MODIFY ztco_matactval FROM TABLE gt_matactval.

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
    LOOP AT gt_actcost_prc ASSIGNING FIELD-SYMBOL(<fs_prc>).
      MOVE-CORRESPONDING <fs_prc> TO ls_prc.
      APPEND ls_prc TO lt_prc.
      CLEAR ls_prc.
    ENDLOOP.
    MODIFY ztco_act_perc FROM TABLE lt_prc.

* Begin of A.Scotti 05.10.2026
* Currency decimals adjustment for Actual Expenses

    SELECT currkey, currdec
      FROM tcurx
      INTO TABLE @DATA(lt_tcurx_act).

    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut_curx>).

      DATA(lv_currdec_act) = 2.

      IF line_exists(
           lt_tcurx_act[
             currkey = <fs_actfredut_curx>-rhcur
           ]
         ).

        lv_currdec_act =
          lt_tcurx_act[
            currkey = <fs_actfredut_curx>-rhcur
          ]-currdec.

      ENDIF.

      IF lv_currdec_act <> 2.

        DATA(lv_factor_act) =
          SWITCH decfloat34(
            lv_currdec_act
            WHEN 0 THEN 100
            WHEN 1 THEN 10
            WHEN 3 THEN '0.1'
            WHEN 4 THEN '0.01'
            WHEN 5 THEN '0.001'
            ELSE 1
          ).

        <fs_actfredut_curx>-hsl =
          <fs_actfredut_curx>-hsl * lv_factor_act.

      ENDIF.

    ENDLOOP.

* End of A.Scotti 05.10.2026

    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>).
      MOVE-CORRESPONDING <fs_actfredut> TO ls_act_exp.
      ls_act_exp-mandt = sy-mandt.
      APPEND ls_act_exp TO lt_act_exp.
      CLEAR ls_act_exp.
    ENDLOOP.
    DELETE FROM ztco_act_exp WHERE rbukrs  IN @so_bukrs
                               AND poper  = @pa_poper
                               AND ryear  = @pa_ryear.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results
    COMMIT WORK AND WAIT.
    MODIFY ztco_act_exp FROM TABLE lt_act_exp.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results
    COMMIT WORK AND WAIT.
    " Conversione valute non-standard TCURX per ALV e posting
    " Standard = 2 decimali; fattore = 10 ** ( 2 - currdec )
    SELECT currkey, currdec
      FROM tcurx
      INTO TABLE @DATA(lt_tcurx).

    LOOP AT gt_matactval ASSIGNING FIELD-SYMBOL(<fs_curx>).
      DATA(lv_currdec) = 2.
      IF line_exists( lt_tcurx[ currkey = <fs_curx>-rhcur ] ).
        lv_currdec = lt_tcurx[ currkey = <fs_curx>-rhcur ]-currdec.
      ENDIF.
      IF lv_currdec <> 2.
        DATA(lv_factor) = SWITCH decfloat34( lv_currdec
          WHEN 0 THEN 100 WHEN 1 THEN 10
          WHEN 3 THEN '0.1' WHEN 4 THEN '0.01' WHEN 5 THEN '0.001'
          ELSE 1 ).
        <fs_curx>-kst001   = <fs_curx>-kst001   * lv_factor.
        <fs_curx>-kst004   = <fs_curx>-kst004   * lv_factor.
        <fs_curx>-kst006   = <fs_curx>-kst006   * lv_factor.
        <fs_curx>-cmlmpval = <fs_curx>-cmlmpval * lv_factor.
        <fs_curx>-dlmpval  = <fs_curx>-dlmpval  * lv_factor.
        <fs_curx>-cmlfrval = <fs_curx>-cmlfrval * lv_factor.
        <fs_curx>-dltfrval = <fs_curx>-dltfrval * lv_factor.
        <fs_curx>-cmlduval = <fs_curx>-cmlduval * lv_factor.
        <fs_curx>-dltduval = <fs_curx>-dltduval * lv_factor.
        <fs_curx>-dluttval = <fs_curx>-dluttval * lv_factor.
        <fs_curx>-dltttval = <fs_curx>-dltttval * lv_factor.
        <fs_curx>-dlfrtot  = <fs_curx>-dlfrtot  * lv_factor.
        <fs_curx>-dldutot  = <fs_curx>-dldutot  * lv_factor.
        <fs_curx>-cmuttval = <fs_curx>-cmuttval * lv_factor.
        <fs_curx>-cmtttval = <fs_curx>-cmtttval * lv_factor.
        <fs_curx>-totmpval = <fs_curx>-totmpval * lv_factor.
        <fs_curx>-stkvalmp = <fs_curx>-stkvalmp * lv_factor.
        <fs_curx>-stkvalfr = <fs_curx>-stkvalfr * lv_factor.
        <fs_curx>-stkvaldu = <fs_curx>-stkvaldu * lv_factor.
      ENDIF.
    ENDLOOP.

  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form save_db
*&---------------------------------------------------------------------*
FORM save_db.

  DATA: lt_post TYPE TABLE OF ztco_fredut_post,
        ls_post TYPE ztco_fredut_post.
**Begin L.A. - Fix: Add new Button in View results
*  DATA: lt_act_exp TYPE TABLE OF ztco_act_exp,
*        ls_act_exp TYPE ztco_act_exp.
*  DATA: lt_prc TYPE TABLE OF ztco_act_perc,
*        ls_prc TYPE ztco_act_perc.
**End L.A. - Fix: Add new Button in View results
  IF sy-batch IS NOT INITIAL.
    LOOP AT gt_output ASSIGNING FIELD-SYMBOL(<fs_output>).
      MOVE-CORRESPONDING <fs_output> TO ls_post.
      ls_post-type_post = 'RESULT'.
      ls_post-mandt = 100.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_matstockpost ASSIGNING FIELD-SYMBOL(<fs_matstockpost>).
      MOVE-CORRESPONDING <fs_matstockpost> TO ls_post.
      ls_post-type_post = 'STOCK'.
      ls_post-mandt = 100.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_acdoca ASSIGNING FIELD-SYMBOL(<fs_acdoca>).
      IF <fs_acdoca>-hsl IS INITIAL. "A.Scotti 06.10.2026
        CONTINUE.
      ENDIF.
      MOVE-CORRESPONDING <fs_acdoca> TO ls_post.
      ls_post-type_post = 'COGS'.
      ls_post-mandt = 100.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_consumi ASSIGNING FIELD-SYMBOL(<fs_consumi>).
      IF <fs_acdoca>-hsl IS INITIAL. "A.Scotti 06.10.2026
        CONTINUE.
      ENDIF.
      MOVE-CORRESPONDING <fs_consumi> TO ls_post.
      ls_post-type_post = 'CONSUMPTION'.
      ls_post-mandt = 100.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.
    LOOP AT gt_actclosing ASSIGNING FIELD-SYMBOL(<fs_actclosing>).
      MOVE-CORRESPONDING <fs_actclosing> TO ls_post.
      ls_post-type_post = 'ACTCLOSING'.
      ls_post-mandt = 100.
      APPEND ls_post TO lt_post.
      CLEAR ls_post.
    ENDLOOP.

**Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
*    LOOP AT gt_actcost_prc ASSIGNING FIELD-SYMBOL(<fs_prc>).
*      MOVE-CORRESPONDING <fs_prc> TO ls_prc.
*      APPEND ls_prc TO lt_prc.
*      CLEAR ls_prc.
*    ENDLOOP.
*    MODIFY ZTCO_ACT_PERC FROM TABLE lt_prc.

*    LOOP AT gt_actfredut ASSIGNING FIELD-SYMBOL(<fs_actfredut>).
*      MOVE-CORRESPONDING <fs_actfredut> TO ls_act_exp.
*      ls_act_exp-mandt = sy-mandt.
*      APPEND ls_act_exp TO lt_act_exp.
*      CLEAR ls_act_exp.
*    ENDLOOP.
*    MODIFY ztco_act_exp FROM TABLE lt_act_exp.
**End L.A. - Fix: Add "% Freight & Duties" Button in View results


* Begin of A.Scotti 05.10.2026
*    DELETE FROM ztco_fredut_post
*      WHERE rbukrs IN so_bukrs.                       "L.A. - Fix Table to properly show in "View Results" Records without deleting other companies
*
* Keep historical results of previous periods
    DELETE FROM ztco_fredut_post
      WHERE rbukrs IN @so_bukrs
        AND ryear = @pa_ryear
        AND poper = @pa_poper.
* End of A.Scotti 05.10.2026




    MODIFY ztco_fredut_post FROM TABLE lt_post.
    COMMIT WORK AND WAIT.


  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form retrieve_data
*&---------------------------------------------------------------------*
FORM retrieve_data.

  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_output
        WHERE type_post = 'RESULT'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "        AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*         AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026
  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_matstockpost
        WHERE type_post = 'STOCK'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "          AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026
  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_acdoca
        WHERE type_post = 'COGS'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "         AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026
  SELECT *
    FROM ztco_fredut_post
      INTO CORRESPONDING FIELDS OF TABLE gt_consumi
        WHERE type_post = 'CONSUMPTION'
          "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "         AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026

  SELECT *
   FROM ztco_fredut_post
     INTO CORRESPONDING FIELDS OF TABLE gt_actclosing
       WHERE type_post = 'ACTCLOSING'
         "L.A. - Fix: Apply filters for View Results mode
          AND rbukrs IN so_bukrs
          AND ryear = pa_ryear
          AND poper = pa_poper.
  "         AND bklas in gr_bklas.    "L.A. - Fix: Filter BKLAS with set
*          AND werks IN @so_werks. "Modifica Gabriele Giovannangeli 18/05/2026

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
  REFRESH gt_actcost_prc.
  SELECT *
   FROM ztco_act_perc
     INTO CORRESPONDING FIELDS OF TABLE gt_actcost_prc
       WHERE poper  = pa_poper
         AND ryear  = pa_ryear
         AND rbukrs IN so_bukrs.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results

  IF gt_output[] IS INITIAL AND gt_actcost_prc IS INITIAL.
    MESSAGE 'Data not found' TYPE 'S'DISPLAY LIKE 'E'.
  ENDIF.

  SORT gt_output BY poper werks ASCENDING.
  PERFORM print_table USING gt_output 'X' TEXT-c99.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form get_data_matactval
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM get_data_matactval .     "Modifica Gabriele Giovannangeli 19/05/2026

  REFRESH gt_matactval_cds.

  SELECT DISTINCT *
    FROM zcds_actfredut_rep( p_poper = @pa_poper,
                                      p_ryear = @pa_ryear )
      WHERE rbukrs IN @so_bukrs
        AND werks IN @so_werks
        AND bklas IN @gr_bklas     "L.A. - Fix: Filter BKLAS with set
      INTO CORRESPONDING FIELDS OF TABLE @gt_matactval_cds.

  " Conversione valute non-standard TCURX per ALV
  SELECT currkey, currdec
    FROM tcurx
    INTO TABLE @DATA(lt_tcurx_cds).

  LOOP AT gt_matactval_cds ASSIGNING FIELD-SYMBOL(<fs_curx_cds>).
    DATA(lv_currdec_cds) = 2.
    IF line_exists( lt_tcurx_cds[ currkey = <fs_curx_cds>-rhcur ] ).
      lv_currdec_cds = lt_tcurx_cds[ currkey = <fs_curx_cds>-rhcur ]-currdec.
    ENDIF.
    IF lv_currdec_cds <> 2.
      DATA(lv_factor_cds) = SWITCH decfloat34( lv_currdec_cds
        WHEN 0 THEN 100 WHEN 1 THEN 10
        WHEN 3 THEN '0.1' WHEN 4 THEN '0.01' WHEN 5 THEN '0.001'
        ELSE 1 ).
      <fs_curx_cds>-kst001   = <fs_curx_cds>-kst001   * lv_factor_cds.
      <fs_curx_cds>-kst004   = <fs_curx_cds>-kst004   * lv_factor_cds.
      <fs_curx_cds>-kst006   = <fs_curx_cds>-kst006   * lv_factor_cds.
      <fs_curx_cds>-cmlmpval = <fs_curx_cds>-cmlmpval * lv_factor_cds.
      <fs_curx_cds>-dlmpval  = <fs_curx_cds>-dlmpval  * lv_factor_cds.
      <fs_curx_cds>-cmlfrval = <fs_curx_cds>-cmlfrval * lv_factor_cds.
      <fs_curx_cds>-dltfrval = <fs_curx_cds>-dltfrval * lv_factor_cds.
      <fs_curx_cds>-cmlduval = <fs_curx_cds>-cmlduval * lv_factor_cds.
      <fs_curx_cds>-dltduval = <fs_curx_cds>-dltduval * lv_factor_cds.
      <fs_curx_cds>-dluttval = <fs_curx_cds>-dluttval * lv_factor_cds.
      <fs_curx_cds>-dltttval = <fs_curx_cds>-dltttval * lv_factor_cds.
      <fs_curx_cds>-dlfrtot  = <fs_curx_cds>-dlfrtot  * lv_factor_cds.
      <fs_curx_cds>-dldutot  = <fs_curx_cds>-dldutot  * lv_factor_cds.
      <fs_curx_cds>-cmuttval = <fs_curx_cds>-cmuttval * lv_factor_cds.
      <fs_curx_cds>-cmtttval = <fs_curx_cds>-cmtttval * lv_factor_cds.
      <fs_curx_cds>-totmpval = <fs_curx_cds>-totmpval * lv_factor_cds.
      <fs_curx_cds>-stkvalmp = <fs_curx_cds>-stkvalmp * lv_factor_cds.
      <fs_curx_cds>-stkvalfr = <fs_curx_cds>-stkvalfr * lv_factor_cds.
      <fs_curx_cds>-stkvaldu = <fs_curx_cds>-stkvaldu * lv_factor_cds.
      <fs_curx_cds>-totstmat = <fs_curx_cds>-totstmat * lv_factor_cds.
      <fs_curx_cds>-totstfre = <fs_curx_cds>-totstfre * lv_factor_cds.
      <fs_curx_cds>-totstdut = <fs_curx_cds>-totstdut * lv_factor_cds.
      <fs_curx_cds>-totst    = <fs_curx_cds>-totst    * lv_factor_cds.
      <fs_curx_cds>-totact   = <fs_curx_cds>-totact   * lv_factor_cds.
    ENDIF.
  ENDLOOP.
ENDFORM.
