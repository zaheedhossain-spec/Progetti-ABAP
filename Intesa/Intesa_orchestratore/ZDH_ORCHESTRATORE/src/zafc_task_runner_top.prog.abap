*&---------------------------------------------------------------------*
*& Include          ZAFC_TASK_RUNNER_TOP
*&---------------------------------------------------------------------*
DATA: lv_ok    TYPE abap_bool,
      lv_exit  TYPE abap_bool,
      lt_tasks TYPE zafc_task_t,
      ls_task  TYPE zafc_task,
      lt_steps TYPE zafc_step_t,
      lo_step  TYPE REF TO zcl_afc_step.
