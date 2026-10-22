*&---------------------------------------------------------------------*
*& Include          ZCO_PLANNED_PRC_STATUS_TOP
*&---------------------------------------------------------------------*
TABLES: marc.
TYPES: ty_material TYPE ztco_mat_status,
       tty_material TYPE TABLE OF ztco_mat_status,
       tty_log     TYPE TABLE OF ztco_plnpricelog.
DATA: gv_task_completed TYPE i.
