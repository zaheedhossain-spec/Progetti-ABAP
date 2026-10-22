FUNCTION z_afc_qry_vsp.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_STEP) TYPE  ZAFC_STEP
*"     REFERENCE(IS_TASK) TYPE  ZAFC_TASK
*"     REFERENCE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     REFERENCE(TT_PARAMS) TYPE  TT_PARAMS
*"----------------------------------------------------------------------

** Estrazione parametri verifica files VSP
**  %%CALMONTH%% --> da parametro AFC
**  %%ZFLOW_ID%% --> da variante di lancio del programma
**  %%ADSO%% 	 --> da tabella ZTB_FLOW_DEF"

  DATA: lv_report  LIKE rsvar-report,
        lv_variant LIKE rsvar-variant,
        lt_valutab TYPE TABLE OF rsparams,
        ls_valutab TYPE rsparams,
        lv_zflowid TYPE ztb_flow_def-zflow_id,
        lv_lent    TYPE ztb_flow_def-zlentity,
        lv_sys     TYPE ztb_flow_def-zsource_sys.

** CALLMONTH
  tt_params = VALUE #( BASE tt_params ( name = c_callmonth value = is_task-zperiodo ) ).

** analizzo valianti del report ZREP_PROCESS_FILE
  CLEAR: lv_report, lv_variant,
         lt_valutab, lt_valutab[],
         ls_valutab.

  lv_report  = is_cust-z_step_name.
  lv_variant = is_cust-z_step_variant.
  CALL FUNCTION 'RS_VARIANT_CONTENTS'
    EXPORTING
      report               = lv_report
      variant              = lv_variant
*     MOVE_OR_WRITE        = 'W'
*     NO_IMPORT            = ' '
*     EXECUTE_DIRECT       = ' '
* IMPORTING
*     SP                   =
    TABLES
*     L_PARAMS             =
*     L_PARAMS_NONV        =
*     L_SELOP              =
*     L_SELOP_NONV         =
      valutab              = lt_valutab
*     VALUTABL             =
*     OBJECTS              =
*     FREE_SELECTIONS_DESC =
*     FREE_SELECTIONS_VALUE       =
*     FREE_SELECTIONS_OBJ  =
    EXCEPTIONS
      variant_non_existent = 1
      variant_obsolete     = 2
      OTHERS               = 3.
  IF sy-subrc <> 0.
* Implement suitable error handling here
    RETURN.
  ENDIF.

  CLEAR: lv_zflowid,
         lv_lent,
         lv_sys.

  CLEAR ls_valutab.
  READ TABLE lt_valutab INTO ls_valutab WITH KEY selname = 'P_FLOW'.
  IF sy-subrc EQ 0.
    lv_zflowid = ls_valutab-low.
  ENDIF.

  CLEAR ls_valutab.
  READ TABLE lt_valutab INTO ls_valutab WITH KEY selname = 'S_LENT'.
  IF sy-subrc EQ 0.
    lv_lent = ls_valutab-low.
  ENDIF.

  CLEAR ls_valutab.
  READ TABLE lt_valutab INTO ls_valutab WITH KEY selname = 'P_SYS'.
  IF sy-subrc EQ 0.
    lv_sys = ls_valutab-low.
  ENDIF.

** FLOWID
  tt_params = VALUE #( BASE tt_params ( name = c_zflow_id value = lv_zflowid ) ).

  SELECT SINGLE * INTO @DATA(ls_flow)
    FROM ztb_flow_def
   WHERE zlentity = @lv_lent
     AND zsource_sys = @lv_sys
     AND zflow_id = @lv_zflowid.
  IF sy-subrc EQ 0.
    tt_params = VALUE #( BASE tt_params ( name = c_adso value = ls_flow-ztt_name ) ).
  ENDIF.

ENDFUNCTION.
