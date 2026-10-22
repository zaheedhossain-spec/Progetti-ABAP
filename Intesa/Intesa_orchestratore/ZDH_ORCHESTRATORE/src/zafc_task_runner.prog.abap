*&---------------------------------------------------------------------*
*& Report ZAFC_TASK_RUNNER
*&---------------------------------------------------------------------*
*&
*&  AFC Task Runner
*&
*& Avvia l'elaborazione dei task AFC tramite la classe ZCL_AFC_TASK_RUNNER.
*& Gestisce l'esecuzione degli step e l'aggiornamento degli stati dei task.
*&---------------------------------------------------------------------*
REPORT zafc_task_runner.

START-OF-SELECTION.

  zcl_afc_task_runner=>execute( ).

END-OF-SELECTION.
