*&---------------------------------------------------------------------*
*& Include          ZAFC_DASHBOARD_TOP
*&---------------------------------------------------------------------*

TABLES: zafc_task, zafc_step.

DATA: gt_data TYPE TABLE OF zafc_dashboard,
      gt_old  TYPE TABLE OF zafc_dashboard.

DATA gt_modified_rows TYPE lvc_t_row.

DATA: ty_lay1    TYPE lvc_s_layo,
      c_alv1     TYPE REF TO cl_gui_alv_grid,
      gt_exclude TYPE ui_functions.

DATA: gs_variant TYPE disvariant,
      gv_exit    TYPE char1.

DATA: gt_fcat     TYPE lvc_t_fcat,
      gt_fcat_log TYPE slis_t_fieldcat_alv.

DATA: gv_show_spoolid TYPE tsp01-rqident.
