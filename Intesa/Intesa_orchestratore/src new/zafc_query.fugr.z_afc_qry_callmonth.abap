FUNCTION z_afc_qry_callmonth.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     REFERENCE(IS_STEP) TYPE  ZAFC_STEP
*"     REFERENCE(IS_TASK) TYPE  ZAFC_TASK
*"     REFERENCE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     REFERENCE(TT_PARAMS) TYPE  TT_PARAMS
*"----------------------------------------------------------------------

** Estrazione del solo parametro callmonth da parametri AFC

  tt_params = VALUE #( BASE tt_params ( name = c_callmonth value = is_task-zperiodo ) ).


ENDFUNCTION.
