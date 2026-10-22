*&---------------------------------------------------------------------*
*& Include          Z_ACTFREDUT_F01
*&---------------------------------------------------------------------*

  CLASS lcl_handle_events DEFINITION DEFERRED.
*---------------------------------------------------------------------*
*       CLASS lcl_handle_events DEFINITION
*---------------------------------------------------------------------*
* define a local class for handling events of cl_salv_table
*---------------------------------------------------------------------*
  CLASS lcl_handle_events DEFINITION.
    PUBLIC SECTION.
      METHODS:
        on_user_command FOR EVENT added_function OF cl_salv_events
          IMPORTING e_salv_function.
  ENDCLASS.                    "lcl_handle_events DEFINITION

*---------------------------------------------------------------------*
*       CLASS lcl_handle_events IMPLEMENTATION
*---------------------------------------------------------------------*
* implement the events for handling the events of cl_salv_table
*---------------------------------------------------------------------*
  CLASS lcl_handle_events IMPLEMENTATION.
    METHOD on_user_command.
      PERFORM handle_user_command. " USING e_salv_function.
    ENDMETHOD.                    "on_user_command
  ENDCLASS.                    "lcl_handle_events IMPLEMENTATION

*&---------------------------------------------------------------------*
*& Form print_table
*&---------------------------------------------------------------------*
  FORM print_table USING p_table  TYPE table
                         p_print
                         p_title.

    DATA: ls_key     TYPE salv_s_layout_key,
          lo_columns TYPE REF TO cl_salv_columns_table,
          lo_column  TYPE REF TO cl_salv_column,
          go_layout  TYPE REF TO cl_salv_layout,
          go_display TYPE REF TO cl_salv_display_settings,
          go_table   TYPE REF TO cl_salv_table,
          go_events  TYPE REF TO cl_salv_events_table,
          lv_title   TYPE lvc_title.

    lv_title = p_title.

*    SORT p_table DESCENDING.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = go_table
                                CHANGING  t_table      = p_table ).
        go_table->get_display_settings( )->set_list_header( value = lv_title ).
        lo_columns = go_table->get_columns( ).

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
        TRY.
            lo_column = lo_columns->get_column( 'TYPEEXP' ).
            lo_column->set_visible( abap_false ).
          CATCH cx_root.
        ENDTRY.
*End L.A. - Fix: Add "% Freight & Duties" Button in View results
        lo_columns->set_optimize( ).

        TYPES: BEGIN OF wa_descr,
                 c TYPE fieldname,
                 s TYPE scrtext_s,
                 m TYPE scrtext_m,
                 l TYPE scrtext_l,
               END OF wa_descr.
        DATA: lt_descr TYPE TABLE OF wa_descr.
        FREE: lt_descr.
        lt_descr = VALUE #( ( c = 'ICON'      s = 'ICON'       m = 'ICON'                 l = 'ICON'                             )
                            ( c = 'HSL'       s = 'Imp. in DS' m = 'Amnt in Comp Cd Crcy' l = 'Amount in Company Code Currency'  )
                            ( c = 'POPER'     s = 'Period'     m = 'Posting period'       l = 'Posting period'                   )
                            ( c = 'RACCT'     s = 'Account'    m = 'Account Number'       l = 'Account Number'                   )
                            ( c = 'RHCUR'     s = 'CoCurr'     m = 'Company Code Currency' l = 'Company Code Currency'           ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'TYPEVAL'   s = 'Value type' m = 'Value type'           l = 'Value type'                       )
                            ( c = 'TYPEVAL_D' s = 'Vtype desc' m = 'Value type descr.'    l = 'Value type description'           )
                            ( c = 'TYPEEXP'   s = 'Cost type'  m = 'Cost type'            l = 'Cost type'                        )
                            ( c = 'TYPEEXP_D' s = 'Ctype desc' m = 'Cost type descr.'     l = 'Cost type description'            )
                            ( c = 'VALTYPE'   s = 'Eval. Type' m = 'Evaluation type'      l = 'Evaluation type'                  )
                            ( c = 'VALTYPE_D' s = 'Etype desc' m = 'Evaluat. type descr.' l = 'Evaluation type description'      )
                            ( c = 'RYEAR'     s = 'Year'       m = 'G/L Fiscal Year'      l = 'G/L Fiscal Year'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'RBUKRS'    s = 'CoCode'     m = 'Company Code'         l = 'Company Code'                     )
                            ( c = 'WERKS'     s = 'Plant'      m = 'Plant'                l = 'Plant'                            )
                            ( c = 'MATNR'     s = 'Material'   m = 'Material'             l = 'Material'                         )
                            ( c = 'KALNR'     s = 'CENo'       m = 'Cost EstimateNo'      l = 'Cost Estimate Number'             )
                            ( c = 'LBKUM'     s = 'StockQty'   m = 'Total Stock'          l = 'Stock Qty'                        ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'PMPRC'     s = '% Material' m = '% Material'           l = '% Material'                       )
                            ( c = 'FRPRC'     s = '% Freight'  m = '% Freight'            l = '% Freight'                        )
                            ( c = 'DUPRC'     s = '% Duties'   m = '% Duties'             l = '% Duties'                         )
                            ( c = 'STDFRPRC'  s = '%StdFr'     m = '% Freight Standard'   l = '% Freight Std'                    ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'CMLFRPRC'  s = '%ActFr'     m = '% Freight Cumulative' l = '% Freight Act'                    ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLTFRPRC'  s = '%DifFr'     m = '% Freight Delta'      l = '% Freight Delta'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'STDDUPRC'  s = '%StdDut'    m = '% Duties Standard'    l = '% Duties Std'                     ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'CMLDUPRC'  s = '%ActDut'    m = '% Duties Cumulative'  l = '% Duties Act'                     ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLTDUPRC'  s = '%DifDut'    m = '% Duties Delta'       l = '% Duties Delta'                   ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'KST001'    s = 'UniStdMat'  m = 'Uni Std Material'     l = 'Uni Std Material'                 ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'KST004'    s = 'UniStdFr'   m = 'Uni Std Freight'      l = 'Uni Std Freight'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'KST006'    s = 'UniStdDut'  m = 'Uni Std Duties'       l = 'Uni Std Duties'                   ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'CMLFRVAL'  s = 'UniActFr'   m = 'Uvalue Fcumulative'   l = 'Uni Act Freight'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLTFRVAL'  s = 'UniDifFr'   m = 'Uvalue Fdelta'        l = 'Uni Delta Freight'                ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'CMLDUVAL'  s = 'UniActDut'  m = 'Uvalue Dcumulative'   l = 'Uni Act Duties'                   ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLTDUVAL'  s = 'UniDifDut'  m = 'Uvalue Ddelta'        l = 'Uni Delta Duties'                 ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'CMLMPVAL'  s = 'UniActMat'  m = 'Uvalue Mcumulative'   l = 'Uni Act Material'                 ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLMPVAL'   s = 'UniDifMat'  m = 'Uvalue Mdelta'        l = 'Uni Delta Material'               ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'TOTMPVAL'  s = 'StokDifMat' m = 'Total value Material' l = 'Stock Delta Material'             ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLUTTVAL'  s = 'UniDifTot'  m = 'Totalvalue unitdelta' l = 'Uni Delta Total'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLFRTOT'   s = 'StockDifFr' m = 'Total Freight delta'  l = 'Stock Delta Freight'              ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLDUTOT'   s = 'StokDifDut' m = 'Total Duties delta'   l = 'Stock Delta Duties'               ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DLTTTVAL'  s = 'StokDifTot' m = 'Total value delta'    l = 'Stock Delta Total'                ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'DOCREF'    s = 'DocRef'     m = 'Document Reference'   l = 'Document Reference'               )
                            ( c = 'CURTP'     s = 'CurrT/ValV' m = 'Crcy Type/Valn View'  l = 'Currency Type and Valuation View' )
                            ( c = 'POSART'    s = 'Item type'  m = 'Item type'            l = 'Item type'                        )
                            ( c = 'JAHRPER'   s = 'YearPeriod' m = 'Year Period'          l = 'Year Period'                      )
                            ( c = 'CMUTTVAL'  s = 'UniActTot'  m = 'Totalvalue unitcumul' l = 'Uni Act Total'                    ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'CMTTTVAL'  s = 'StokActTot' m = 'Totalvalue cumulativ' l = 'Stock Act Total'                  ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'TYPE'      s = 'Reval type' m = 'Revaluation type'     l = 'Revaluation type'                 )
                            ( c = 'STKVALMP'  s = 'StokActMat' m = 'Stock Act Material'   l = 'Stock Act Material'               ) "Modifica Gabriele Giovannangeli 22/05/2026
                            ( c = 'STKVALFR'  s = 'StockActFr' m = 'Stock Act Freight'    l = 'Stock Act Freight'                )
                            ( c = 'STKVALDU'  s = 'StockActDu' m = 'Stock Act Duties'     l = 'Stock Act Duties'                 )
                            ( c = 'ZCOUNT'    s = 'Line nr.'   m = 'Line number'          l = 'Line number'                      )
                            ( c = 'TOTSTMAT'  s = 'TotalStdM.' m = 'Total Standard Mat.'  l = 'Total Standard Material'          ) "Modifica Gabriele Giovannangeli 20/05/2026
                            ( c = 'TOTSTFRE'  s = 'TotalStdF.' m = 'Total Standard Fre.'  l = 'Total Standard Freight'           ) "Modifica Gabriele Giovannangeli 20/05/2026
                            ( c = 'TOTSTDUT'  s = 'TotalStdD.' m = 'Total Standard Dut.'  l = 'Total Standard Duties'            ) "Modifica Gabriele Giovannangeli 20/05/2026
                            ( c = 'TOTST'     s = 'Total Std.' m = 'Total Standard'       l = 'Total Standard'                   ) "Modifica Gabriele Giovannangeli 20/05/2026
                            ( c = 'TOTACT'    s = 'TotalAct'   m = 'Total Actual'         l = 'Total Actual'                     ) "Modifica Gabriele Giovannangeli 20/05/2026
                            ( c = 'MATVARPERC' s = '% Var Mat.' m = '% Variance Material' l = '% Variance Material'              ) "Modifica Gabriele Giovannangeli 21/05/2026
                            ( c = 'FREVARPERC' s = '% Var Fre.' m = '% Variance Freight'  l = '% Variance Freight'               ) "Modifica Gabriele Giovannangeli 21/05/2026
                            ( c = 'DUTVARPERC' s = '% Var Dut.' m = '% Variance Duties'   l = '% Variance Duties'                ) "Modifica Gabriele Giovannangeli 21/05/2026
                            ( c = 'TOTVARPERC' s = '& Tot Var.' m = '% Total Act Variance'  l = '% Total Actual Variance'        ) "Modifica Gabriele Giovannangeli 25/05/2026
                            ( c = 'TYPEEXP'    s = 'Type'      m = 'Cost Type'            l = 'Cost Type'                        ) "Modifica Luca Animati 17/07/2026
*Begin of A.Scotti 31.09.2026 ****

( c = 'PREV_VALUE'
  s = 'Prev FY'
  m = 'Previous FY Cum Stk'
  l = 'Previous FY cumulative stock values' )

( c = 'PREV_PERC'
  s = '% Std'
  m = '% Standard'
  l = '% Standard' )

( c = 'CURR_VALUE'
  s = 'YTD Purch.'
  m = 'YTD Purchase Values'
  l = 'YTD Purchase Values' )

( c = 'CURR_PERC'
  s = '%YTD Purch'
  m = '% YTD Purch. Values'
  l = '% YTD Purchase Values' )

( c = 'CUM_VALUE'
  s = 'Sum Cum.'
  m = 'Sum Cumulative'
  l = 'Sum Cumulative Values' )

( c = 'CUM_PERC'
  s = '% Sum Cum'
  m = '% Sum Cumulative'
  l = '% Sum Cumulative Values' )

( c = 'TYPEEXP_D'
  s = 'Type'
  m = 'Cost Type'
  l = 'Cost Type' )

( c = 'PURCH_PERC'
  s = '% Prev FY'
  m = '% Prev FY Cum Stock'
  l = '% Previous FY cumulative stock value' )

*                            ( c = 'PREV_VALUE' s = 'Prev. per. Cum'  m = 'Prev. period Cum Stk' l = 'Previous period cumulative stock values') "Modifica Luca Animati 17/07/2026
**                           ( c = 'PREV_PERC'  s = '% Prev'    m = '% Previous'           l = '% Previous Stock'                 ) "Modifica Luca Animati 20/07/2026
*                            ( c = 'PREV_PERC'  s = '% Std'     m = '% Standard'           l = '% Standard'                       ) "Modifica Luca Animati 17/07/2026
*"                           ( c = 'CURR_VALUE' s = 'Curr Val'  m = 'Current Stock'        l = 'Current Stock Value'              ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CURR_VALUE' s = 'Curr. per. purch.'  m = 'Curr. per. purch. val.' l = 'Current Period Purchase Values')
*"                           ( c = 'CURR_PERC'  s = '% Curr'    m = '% Current'            l = '% Current Stock'                  ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CURR_PERC'  s = '% Curr. per. purch.' m = '% Curr. per. purch. val.' l = '% Current Period Purchase Values')
*"                           ( c = 'CUM_VALUE'  s = 'Cum Val'   m = 'Cumulative Stock'     l = 'Cumulative Stock Value'           ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CUM_VALUE'  s = 'Sum cum. val.'   m = 'Sum Cumulative Values'  l = 'Sum Cumulative Values'   )
*"                           ( c = 'CUM_PERC'   s = '% Cum'     m = '% Cumulative'         l = '% Cumulative Stock'               ) "Modifica Luca Animati 17/07/2026
*                            ( c = 'CUM_PERC'   s = '% Sum cum. val.'   m = '% Sum Cumulative Values'  l = '% Sum Cumulative Values'               )
*                            ( c = 'TYPEEXP_D'  s = 'Type'      m = 'Cost Type'            l = 'Cost Type'                        ) "Modifica Luca Animati 20/07/2026
*       "                    ( c = 'PURCH_PERC' s = 'Purc % Prev.'  m = 'Purch % Prev Stock'  l = 'Purchase % Previous Stock'     )
*                            ( c = 'PURCH_PERC' s = '% prev. per. cum. stock'  m = '% prev. per. cum. stock val.'  l = '% Previous period cumulative stock values') "Modifica Luca Animati 20/07/2026
                          ).

** End of A.Scotti 31.09.2026

        LOOP AT lt_descr INTO DATA(ls_descr).
          TRY.
              lo_column = lo_columns->get_column( ls_descr-c ).
              lo_column->set_short_text( ls_descr-s ).
              lo_column->set_medium_text( ls_descr-m ).
              lo_column->set_long_text( ls_descr-l ).
            CATCH cx_root.
          ENDTRY.
        ENDLOOP.

        " Configurazione layout
        ls_key-report = sy-repid.
        go_layout = go_table->get_layout( ).
        go_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
        go_layout->set_key( ls_key ).

        "L.A. - Fix: Add ALV Layout selection in "Revaluation table results"
        IF p_layo IS NOT INITIAL AND p_s4 IS NOT INITIAL.
          go_layout->set_initial_layout( p_layo ).
        ENDIF.

        " Impostazioni di visualizzazione
        go_display = go_table->get_display_settings( ).
        go_display->set_striped_pattern( abap_true ).

        " Abilita le funzioni ALV
        go_table->get_functions( )->set_all( abap_true ).
        go_table->get_functions( )->set_view_excel( abap_false ).

        IF p_s1 IS NOT INITIAL.
          go_table->set_screen_status(
            pfstatus      = 'STANDARD'
            report        = sy-repid ).

        ELSEIF p_s4 IS NOT INITIAL.    "Modifica Gabriele Giovannangeli 20/05/2026
          go_table->set_screen_status(
          pfstatus        = 'STANDARD_REPORT'
          report          = sy-repid ).

*Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
        ELSEIF p_s3 IS NOT INITIAL.
          go_table->set_screen_status(
          pfstatus        = 'STANDARD_POST_VIEW'
          report          = sy-repid ).
*End L.A. - Fix: Add "% Freight & Duties" Button in View results

        ELSE.
          go_table->set_screen_status(
            pfstatus      = 'STANDARD_POST'
            report        = sy-repid ).
        ENDIF.

        DATA lr_events TYPE REF TO cl_salv_events_table.

        lr_events = go_table->get_event( ).

        DATA gr_events    TYPE REF TO lcl_handle_events.

        CREATE OBJECT gr_events.

        SET HANDLER gr_events->on_user_command FOR lr_events.

        DATA lr_selections TYPE REF TO cl_salv_selections.

        ls_key-report = sy-repid.
        go_table->get_functions( )->set_all( abap_true ).
        go_table->display( ).

      CATCH cx_salv_msg.
    ENDTRY.

  ENDFORM.

*&---------------------------------------------------------------------*
*& Form set_init_data
*&---------------------------------------------------------------------*
  FORM set_init_data.

    DATA: lv_kokrs  TYPE kokrs,
          lv_gjahr  TYPE gjahr,
          lv_period TYPE poper.

    lv_gjahr = sy-datum(4).
    lv_period = sy-datum+4(2).

* get previous period
    CALL METHOD cl_fagl_r_obj_co_services=>get_previous_period
      EXPORTING
        iv_kokrs           = lv_kokrs
        iv_gjahr           = lv_gjahr
        iv_period          = lv_period
        iv_periv           = 'K0'
      IMPORTING
        ev_previous_period = pa_poper
        ev_gjahr           = pa_ryear
      EXCEPTIONS
        error_occured      = 1
        OTHERS             = 2.

    SELECT valsign valoption valfrom valto
      INTO TABLE gr_hkont_fre
        FROM setleaf
    WHERE setname = co_fre.
    SELECT valsign valoption valfrom valto
      INTO TABLE gr_hkont_dut
        FROM setleaf
    WHERE setname = co_dut.
    SELECT valsign valoption valfrom valto
      INTO TABLE gr_hkont_pur
        FROM setleaf
    WHERE setname = co_pur.

*Begin of A.Scotti 30.09.2026 ****
    SELECT valsign valoption valfrom valto
      INTO TABLE gr_hkont_inv
        FROM setleaf
    WHERE setname = co_inv.
*End of A.Scotti 30.09.2026 ****


*Begin of A.Scotti 05.10.2026 ****
SELECT valsign valoption valfrom valto
  INTO TABLE gr_hkont_inv_ovh
  FROM setleaf
  WHERE setname = co_inv_ovh.
*End of A.Scotti 05.10.2026 ****

*Begin L.A. - Fix: Filter BKLAS with set
    SELECT *
      FROM setleaf
      INTO TABLE @DATA(lt_setleaf)
     WHERE setname = 'ZCO_ACTFREDUT_BKLASINCL'.
    LOOP AT lt_setleaf INTO DATA(ls_setleaf).
      APPEND VALUE #(
        sign   = 'I'
        option = 'EQ'
        low    = ls_setleaf-valfrom
      ) TO gr_bklas.
    ENDLOOP.
*End L.A. - Fix: Filter BKLAS with set

    IF gr_hkont_fre[] IS INITIAL OR gr_hkont_dut[] IS INITIAL OR gr_hkont_pur[] IS INITIAL
      OR gr_hkont_inv[] IS INITIAL  OR gr_hkont_inv_ovh[] IS INITIAL.. "Mod A.Scotti 30.09.2026
      MESSAGE TEXT-e01 TYPE 'E' DISPLAY LIKE 'I'.
      RETURN.
    ENDIF.

  ENDFORM.

*&---------------------------------------------------------------------*
*& Form prepare_output
*&---------------------------------------------------------------------*
  FORM prepare_output  USING pv_type
                             ps_objkey
                             ps_return TYPE bapiret2
                             lv_count
                             lv_plant
                             ls_documentheader TYPE bapiache09
                             lv_reval.

    DATA: ls_output TYPE ty_output.
    FREE: ls_output.

    IF ps_return-type CA 'AEX'.
      MESSAGE ID ps_return-id TYPE ps_return-type NUMBER ps_return-number
           WITH ps_return-message_v1 ps_return-message_v2 ps_return-message_v3 ps_return-message_v4 INTO ls_output-message.
    ENDIF.

*@08@  ICON_GREEN_LIGHT
*@09@  ICON_YELLOW_LIGHT
*@0A@  ICON_RED_LIGHT
*@EB@  ICON_LIGHT_OUT
    CASE pv_type.
      WHEN 'E'.
        ls_output-icon  = '@0A@'.
      WHEN 'S'.
        ls_output-icon  = '@08@'.
        ls_output-message = 'Accounting registration successfully completed'.
        ls_output-belnr  = ps_objkey(10).
      WHEN 'W'.
        ls_output-icon  = '@09@'.
      WHEN OTHERS.
        ls_output-icon  = '@EB@'.
    ENDCASE.
    ls_output-poper  = ls_documentheader-fis_period.
    ls_output-ryear  = ls_documentheader-fisc_year.
    ls_output-rbukrs = ls_documentheader-comp_code.
    ls_output-werks  = lv_plant.
    ls_output-posnr  = lv_count.
    ls_output-type   = lv_reval.
    IF ls_output-belnr IS INITIAL.
      gv_doc += 1.
      ls_output-belnr  = |Doc.test{ gv_doc }|.
    ENDIF.
    APPEND ls_output TO gt_output.

  ENDFORM.

*&---------------------------------------------------------------------*
*& Form print_data
*&---------------------------------------------------------------------*
  FORM print_data.

    PERFORM print_table USING gt_actfredut   p_s1 TEXT-c01. "ACTFREDUT_TAB
    PERFORM print_table USING gt_actcost_prc p_s1 TEXT-c02. "ACTCOST_PRC
    PERFORM print_table USING gt_plnactval   p_s1 TEXT-c03. "PLNACTVAL
    PERFORM print_table USING gt_matactval   p_s1 TEXT-c04. "MATACTVAL

  ENDFORM.

*Begin L.A. - Fix: Add new Button in View results
*Form to fill gt_act_recap to be visualized by the % Freight & Duties button
  FORM build_act_recap.

* Begin of A.Scotti 05.10.2026
*    DATA: lt_act_exp  TYPE TABLE OF ztco_act_exp,
*          lt_act_prc  TYPE TABLE OF ztco_act_perc,
*          ls_purchase LIKE gs_act_recap.

DATA: lt_act_exp TYPE TABLE OF ztco_act_exp,
      lt_act_prc TYPE TABLE OF ztco_act_perc,
      ls_purchase LIKE gs_act_recap,
      lv_prev_purchase_value TYPE acdoca-hsl.
* End of A.Scotti 05.10.2026

    CLEAR: lt_act_prc, lt_act_exp, ls_purchase.
    REFRESH gt_act_recap.

*Filter records selected by parameters and select options
    SELECT *
      FROM ztco_act_exp
      INTO TABLE lt_act_exp
      WHERE poper  = pa_poper
        AND ryear  = pa_ryear
        AND rbukrs IN so_bukrs.

    SELECT *
      FROM ztco_act_perc
      INTO TABLE lt_act_prc
      WHERE poper  = pa_poper
        AND ryear  = pa_ryear
        AND rbukrs IN so_bukrs.

* SELECT *
*   FROM ztco_act_exp as exp JOIN ztco_act_perc as perc
*   ON  exp~poper eq perc~poper
*   AND exp~ryear eq perc~ryear
*   AND exp~rbukrs eq perc~rbukrs.

    LOOP AT lt_act_exp ASSIGNING FIELD-SYMBOL(<fs_exp>).

      READ TABLE gt_act_recap ASSIGNING FIELD-SYMBOL(<fs_recap>)
        WITH KEY poper   = <fs_exp>-poper
                 ryear   = <fs_exp>-ryear
                 rbukrs  = <fs_exp>-rbukrs
                 typeexp = <fs_exp>-typeexp.
      IF sy-subrc <> 0.
        CLEAR gs_act_recap.
        gs_act_recap-poper   = <fs_exp>-poper.
        gs_act_recap-ryear   = <fs_exp>-ryear.
        gs_act_recap-rbukrs  = <fs_exp>-rbukrs.
        gs_act_recap-typeexp = <fs_exp>-typeexp.
        CASE <fs_exp>-typeexp.
          WHEN co_pm.
*                gs_act_recap-typeexp_d = 'PURCHASE'.
            gs_act_recap-typeexp_d = 'INV/PURCHASE'. "Mod A.Scotti 31.09.2026
          WHEN co_fe.
            gs_act_recap-typeexp_d = 'FREIGHT'.
          WHEN co_du.
            gs_act_recap-typeexp_d = 'DUTIES'.
        ENDCASE.
        gs_act_recap-rhcur   = <fs_exp>-rhcur.
        APPEND gs_act_recap TO gt_act_recap.

        READ TABLE gt_act_recap ASSIGNING <fs_recap>
          INDEX lines( gt_act_recap ).
      ENDIF.
      CASE <fs_exp>-typeval.
        WHEN co_prevmonth.
          <fs_recap>-prev_value = <fs_exp>-hsl.
        WHEN co_currmonth.
          "somma cumulata YTD
          <fs_recap>-curr_value = <fs_recap>-curr_value + <fs_exp>-hsl.

        WHEN co_cumulative.
          <fs_recap>-cum_value = <fs_exp>-hsl.
      ENDCASE.
    ENDLOOP.

    LOOP AT gt_act_recap ASSIGNING FIELD-SYMBOL(<fs_recap2>).

      READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_std>)
        WITH KEY poper  = <fs_recap2>-poper
                 ryear  = <fs_recap2>-ryear
                 rbukrs = <fs_recap2>-rbukrs
                 valtype = co_s.
      IF sy-subrc = 0.
        CASE <fs_recap2>-typeexp.
          WHEN co_pm.
            <fs_recap2>-prev_perc = <fs_std>-pmprc.
          WHEN co_fe.
            <fs_recap2>-prev_perc = <fs_std>-frprc.
          WHEN co_du.
            <fs_recap2>-prev_perc = <fs_std>-duprc.
        ENDCASE.
      ENDIF.


** Begin of A.Scotti 01.10.2026

**------------------New "Purchase % Prevoius Stock" Field Assignment----------------
**      READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_std_perc>)
**       WITH KEY poper   = <fs_recap2>-poper
**                ryear   = <fs_recap2>-ryear
**                rbukrs  = <fs_recap2>-rbukrs
**                valtype = co_s.
**      IF sy-subrc = 0.
**        CASE <fs_recap2>-typeexp.
**          WHEN co_pm.
*          IF lv_prev_value IS INITIAL OR lv_prev_value EQ 0.
*            <fs_recap2>-purch_perc = 0.
*          ELSE.
**        START Jacopo Casonatto PwC 03.08.2026 11:10:04
**        <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / lv_prev_value ) * 100.
*            IF <fs_recap2>-typeexp EQ 'FE'.
*              <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / lv_prev_value_cm ) * 100.
*            ELSEIF <fs_recap2>-typeexp EQ 'DU'.
*              <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / lv_prev_value_cm ) * 100.
*            ELSE.
*              <fs_recap2>-purch_perc = ( <fs_recap2>-prev_value / <fs_recap2>-prev_value ) * 100.
*            ENDIF.
*
**        END Jacopo Casonatto PwC 03.08.2026 11:10:14
*          ENDIF.
*
**          WHEN co_fe.
**            <fs_recap2>-purch_perc = <fs_std_perc>-frprc
**                                   / <fs_std_perc>-pmprc * 100.
**          WHEN co_du.
**            <fs_recap2>-purch_perc = <fs_std_perc>-duprc
**                                   / <fs_std_perc>-pmprc * 100.
**        ENDCASE.
**      ENDIF.
**------------------End New field----------------

**------------------ Previous FY cumulative stock percentage ----------------
*
*      READ TABLE gt_act_recap
*        ASSIGNING FIELD-SYMBOL(<fs_recap_pm_prev>)
*        WITH KEY poper = <fs_recap2>-poper
*                 ryear = <fs_recap2>-ryear
*                 rbukrs = <fs_recap2>-rbukrs
*                 typeexp = co_pm.
*
*      IF sy-subrc = 0
*         AND <fs_recap_pm_prev>-prev_value IS NOT INITIAL.
*
*        CASE <fs_recap2>-typeexp.
*
*          WHEN co_pm.
*            <fs_recap2>-purch_perc = 100.
*
*          WHEN co_fe.
*            <fs_recap2>-purch_perc =
*              ( <fs_recap2>-prev_value /
*                <fs_recap_pm_prev>-prev_value ) * 100.
*
*          WHEN co_du.
*            <fs_recap2>-purch_perc =
*              ( <fs_recap2>-prev_value /
*                <fs_recap_pm_prev>-prev_value ) * 100.
*
*        ENDCASE.
*
*      ELSE.
*
*        <fs_recap2>-purch_perc = 0.
*
*      ENDIF.
*
**------------------ End Previous FY cumulative stock percentage ----------------

*------------------ Previous FY cumulative stock percentage ----------------
* Begin of A.Scotti 05.10.2026
* Calculate Previous FY percentage separately for each company code

      CLEAR lv_prev_purchase_value.

      LOOP AT lt_act_exp ASSIGNING FIELD-SYMBOL(<fs_exp_prev_pm>)
        WHERE poper = <fs_recap2>-poper
          AND ryear = <fs_recap2>-ryear
          AND rbukrs = <fs_recap2>-rbukrs
          AND typeexp = co_pm
          AND typeval = co_prevmonth.

        lv_prev_purchase_value =
          lv_prev_purchase_value + <fs_exp_prev_pm>-hsl.

      ENDLOOP.

      IF lv_prev_purchase_value IS NOT INITIAL.

        CASE <fs_recap2>-typeexp.

          WHEN co_pm.
            <fs_recap2>-purch_perc = 100.

          WHEN co_fe.
            <fs_recap2>-purch_perc =
              ( <fs_recap2>-prev_value /
                lv_prev_purchase_value ) * 100.

          WHEN co_du.
            <fs_recap2>-purch_perc =
              ( <fs_recap2>-prev_value /
                lv_prev_purchase_value ) * 100.

        ENDCASE.

      ELSE.

        <fs_recap2>-purch_perc = 0.

      ENDIF.

* End of A.Scotti 05.10.2026
*------------------ End Previous FY cumulative stock percentage ----------------




*** END of Mod. A.Scotti 01.10.2026

      READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_month>)
        WITH KEY poper  = <fs_recap2>-poper
                 ryear  = <fs_recap2>-ryear
                 rbukrs = <fs_recap2>-rbukrs
                 valtype = co_m.
      IF sy-subrc = 0.
        CASE <fs_recap2>-typeexp.
          WHEN co_pm.
            <fs_recap2>-curr_perc = <fs_month>-pmprc.
          WHEN co_fe.
            <fs_recap2>-curr_perc = <fs_month>-frprc.
          WHEN co_du.
            <fs_recap2>-curr_perc = <fs_month>-duprc.
        ENDCASE.
      ENDIF.

      READ TABLE lt_act_prc ASSIGNING FIELD-SYMBOL(<fs_cum>)
        WITH KEY poper  = <fs_recap2>-poper
                 ryear  = <fs_recap2>-ryear
                 rbukrs = <fs_recap2>-rbukrs
                 valtype = co_c.
      IF sy-subrc = 0.
        CASE <fs_recap2>-typeexp.
          WHEN co_pm.
            <fs_recap2>-cum_perc = <fs_cum>-pmprc.
          WHEN co_fe.
            <fs_recap2>-cum_perc = <fs_cum>-frprc.
          WHEN co_du.
            <fs_recap2>-cum_perc = <fs_cum>-duprc.
        ENDCASE.
      ENDIF.
    ENDLOOP.

  ENDFORM.
*End L.A. - Fix: Add new Button in View results

  "Begin L.A. - Fix: Add ALV Layout selection in "Revaluation table results"
  FORM salv_layout.

    DATA ls_variant TYPE disvariant.

    ls_variant-report = sy-repid.
    CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
      EXPORTING
        is_variant    = ls_variant
        i_save        = 'A'
      IMPORTING
        es_variant    = ls_variant
      EXCEPTIONS
        not_found     = 1
        program_error = 2
        OTHERS        = 3.
    IF sy-subrc = 0.
      p_layo = ls_variant-variant.
    ENDIF.
  ENDFORM.
  "End L.A. - Fix: Add ALV Layout selection in "Revaluation table results"


*&---------------------------------------------------------------------*
*& Form handle_user_command
*&---------------------------------------------------------------------*
  FORM handle_user_command .

    CASE sy-ucomm.
      WHEN '&TB1'.
        PERFORM print_table USING gt_actfredut    'X' TEXT-c01.
      WHEN '&TB2'.
        PERFORM print_table USING gt_actcost_prc  'X' TEXT-c02.
      WHEN '&TB3'.
        PERFORM print_table USING gt_plnactval    'X' TEXT-c03.
      WHEN '&TB4'.
        PERFORM print_table USING gt_matactval    'X' TEXT-c04.
      WHEN '&TB5'.
        PERFORM print_table USING gt_matstockpost 'X' TEXT-c05.
      WHEN '&TB6'.
        PERFORM print_table USING gt_acdoca       'X' TEXT-c06.
      WHEN '&TB7'.
        PERFORM print_table USING gt_consumi      'X' TEXT-c07.
      WHEN '&TB8'.
        PERFORM print_table USING gt_actclosing   'X' TEXT-c09.
*     Begin L.A. - Fix: Add "% Freight & Duties" Button in View results
      WHEN '&TB9'.
        PERFORM build_act_recap.
        PERFORM print_table USING gt_act_recap    'X' TEXT-c10.
*     End L.A. - Fix: Add "% Freight & Duties" Button in View results
      WHEN '&TB0'.
        PERFORM print_table USING gt_output       'X' TEXT-c08.
      WHEN '&BACK'.
        LEAVE TO TRANSACTION 'ZCO_ACTFREDUT'.
      WHEN '&EXIT'.
        LEAVE PROGRAM.
      WHEN OTHERS.
    ENDCASE.

  ENDFORM.
