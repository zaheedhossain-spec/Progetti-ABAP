*&---------------------------------------------------------------------*
*& Report ZAFC_TASK_CHECKER
*&---------------------------------------------------------------------*
*&
*&  AFC Task Checker
*&
*&  Verifica lo stato tecnico dello step e se supera il tempo massimo
*&  di esecuzione ammesso.
*&---------------------------------------------------------------------*
REPORT zafc_task_checker.

START-OF-SELECTION.

  zcl_afc_task_checker=>execute( ).

END-OF-SELECTION.
