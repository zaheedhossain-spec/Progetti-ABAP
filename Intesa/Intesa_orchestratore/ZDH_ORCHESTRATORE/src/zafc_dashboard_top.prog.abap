*&---------------------------------------------------------------------*
*& Include          ZAFC_DASHBOARD_TOP
*&---------------------------------------------------------------------*

TABLES: zafc_task, zafc_step.

TYPES: BEGIN OF ty_data,
         zid_transazione    TYPE zafc_de_id_transazione,
         zlentity           TYPE bukrs,
         zperiodo           TYPE zafc_de_periodo,
         zid_task           TYPE zafc_de_taskid,
*         task_stato_tecnico TYPE zafc_de_stato_tec,
         task_stato_logico  TYPE zafc_de_stato_log,
         loghandle          TYPE balloghndl,
         itimstamp          TYPE zde_timestamp,
         zid_step           TYPE zafc_de_stepid,
         zjobname           TYPE btcjob,
         zjobcount          TYPE btcjobcnt,
         zchain_logid       TYPE rspc_logid,
         zdata              TYPE zafc_data,
         zora               TYPE zafc_ora,
         step_stato_tecnico TYPE zafc_de_stato_tec,
         step_stato_logico  TYPE zafc_de_stato_log,
         icon               TYPE icon_d,
         log                TYPE icon_d,
       END OF ty_data.

DATA gt_data TYPE TABLE OF ty_data.
DATA gt_old TYPE TABLE OF ty_data.

DATA:ty_lay1     TYPE lvc_s_layo,
     it_fieldcat TYPE lvc_t_fcat,
     ls_fieldcat TYPE lvc_s_fcat,
     go_docking  TYPE REF TO cl_gui_docking_container,
     c_alv1      TYPE REF TO cl_gui_alv_grid,
     c_cont1     TYPE REF TO cl_gui_custom_container,
     gt_exclude  TYPE ui_functions,
     gs_exclude  TYPE ui_func.

DATA: gr_docking_container TYPE REF TO cl_gui_docking_container.
DATA: gr_document TYPE REF TO cl_dd_document.
DATA: line_header TYPE sdydo_text_element.

DATA: gs_variant TYPE disvariant,
      gv_exit    TYPE char1.

DATA: gt_fcat     TYPE lvc_t_fcat,
      gt_fcat_log TYPE slis_t_fieldcat_alv.
