*----------------------------------------------------------------------*
***INCLUDE ZAFC_TASK_RUNNER_GET_OPEN_TF01.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form GET_OPEN_TASKS
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM get_open_tasks .

  CLEAR: lt_tasks, lt_tasks[].
  CALL METHOD zcl_afc_task=>get_task_list
*  EXPORTING
*    ir_stato_log =
*    ir_stato_tec =
    RECEIVING
      rt_task = lt_tasks.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form GET_OPEN_TASK_STEP
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM get_open_task_step .

  CLEAR: lt_steps, lt_steps[].
  CALL METHOD zcl_afc_task=>get_task_step_list
    EXPORTING
      iv_id_transazione = ls_task-zid_transazione
      iv_id_task        = ls_task-zid_task
*     ir_stato_log      =
*     ir_stato_tec      =
    RECEIVING
      rt_step           = lt_steps.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form FINAL_CHECK
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LO_STEP
*&      <-- LV_EXIT
*&---------------------------------------------------------------------*
FORM final_check  USING    po_step  TYPE REF TO zcl_afc_step
                  CHANGING pv_ok.

  CALL METHOD po_step->initial_check
    RECEIVING
      rv_status = pv_ok.

  "Se abap_true = OK, se abap_false = KO

ENDFORM.
*&---------------------------------------------------------------------*
*& Form INITIAL_CHECK
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> LO_STEP
*&      <-- LV_EXIT
*&---------------------------------------------------------------------*
FORM initial_check  USING    po_step  TYPE REF TO zcl_afc_step
                    CHANGING pv_ok.

  CALL METHOD po_step->initial_check( ).

ENDFORM.
*&---------------------------------------------------------------------*
*& Form SUBMIT
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM submit USING po_step TYPE REF TO zcl_afc_step.

  CALL METHOD po_step->submit.

ENDFORM.
