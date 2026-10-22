*&---------------------------------------------------------------------*
*& Include          ZREP_CHECK_QUERY_L3_TOP
*&---------------------------------------------------------------------*
TYPES:
  BEGIN OF ty_passo,
    ddtext TYPE val_text,
  END OF ty_passo,

  BEGIN OF ty_cluster,
    ddtext TYPE val_text,
  END OF ty_cluster,

  BEGIN OF ty_entity,
    domvalue_l TYPE domvalue_l,
  END OF ty_entity,

  BEGIN OF ty_interfaccia,
    zinterfaccia TYPE zde_interfaccia,
  END OF ty_interfaccia,

  BEGIN OF ls_overview_ext,
    client                TYPE ztb_qry_overview-client,
    id_run                TYPE ztb_qry_overview-id_run,
    id_controllo          TYPE ztb_qry_overview-id_controllo,
    entity                TYPE ztb_qry_overview-entity,
    calmonth              TYPE ztb_qry_overview-calmonth,
    query                 TYPE ztb_qry_overview-query,
    zinterfaccia          TYPE ztb_qry_overview-zinterfaccia,
    zpasso                TYPE ztb_qry_overview-zpasso,
    timestamp_run         TYPE ztb_qry_overview-timestamp_run,
    timestamp_run_fin     TYPE ztb_qry_overview-timestamp_run_fin,
    zesecuzione           TYPE ztb_qry_overview-zesecuzione,
    timestamp             TYPE ztb_qry_overview-timestamp,
    nome_controllo        TYPE ztb_qry_overview-nome_controllo,
    descrizione_controllo TYPE ztb_qry_overview-descrizione_controllo,
    esito                 TYPE ztb_qry_overview-esito,
    zstato                TYPE ztb_qry_overview-zstato,
    zesiti_ko             TYPE ztb_qry_overview-zesiti_ko,
    zesiti_warning        TYPE ztb_qry_overview-zesiti_warning,
    z_cluster             TYPE ztb_qry_overview-z_cluster,
    sort_order            TYPE i, " Campo ausiliario per l'ordinamento
  END OF ls_overview_ext.

DATA: gt_overview_ext TYPE TABLE OF ls_overview_ext,
      gs_overview_ext TYPE ls_overview_ext.

*  DATA: gt_overview TYPE TABLE OF ztb_qry_overview,
DATA gs_overview_200 TYPE ztb_qry_overview.
DATA gs_overview_300 TYPE ztb_qry_overview.

DATA: BEGIN OF gt_overview OCCURS 0.
        INCLUDE STRUCTURE ztb_qry_overview.
*        DATA: dataora TYPE p.
*        DATA: dataora TYPE tzntstmps.
      DATA: END OF gt_overview.

DATA: gv_subrc,
      gv_sql_string         TYPE string,
      gv_sql_insert         TYPE string,
      gv_timestamp(14),
      gv_timestamp_run(14),
      gv_timestamp_run_fin(14),
      gv_id_run(32),
      gv_esito(10),
      gv_calmonth(6),
      gv_zesecuzione(5),
      gv_check_controllo(1).

DATA: cc_100           TYPE REF TO cl_gui_custom_container,
      cont_for_dyn_100 TYPE scrfname VALUE 'CC_100',
      grid_100         TYPE REF TO cl_gui_alv_grid.

DATA: cc_200           TYPE REF TO cl_gui_custom_container,
      cont_for_dyn_200 TYPE scrfname VALUE 'CC_200',
      grid_200         TYPE REF TO cl_gui_alv_grid,
      gt_stable_h      TYPE lvc_s_stbl,
      gv_last_esec(1).

DATA: cc_300           TYPE REF TO cl_gui_custom_container,
      cont_for_dyn_300 TYPE scrfname VALUE 'CC_300',
      grid_300         TYPE REF TO cl_gui_alv_grid.

DATA: gt_fieldcat_tab_1 TYPE lvc_t_fcat,
      gt_fieldcat_tab_2 TYPE lvc_t_fcat,
      gt_fieldcat_tab_3 TYPE lvc_t_fcat,
      gs_layout         TYPE lvc_s_layo,
      gt_toolbar_excl   TYPE ui_functions,
      gt_passo          TYPE TABLE OF ty_passo,
      gt_cluster        TYPE TABLE OF ty_cluster,
      gt_compagnia      TYPE TABLE OF ty_entity,
      gt_interfaccia    TYPE TABLE OF  ty_interfaccia,
      interfaccietab    TYPE TABLE OF ztb_qry_anag-zinterfaccia.

DATA: btn_esec(30).

*  DATA: o_events TYPE REF TO cl_salv_events_table.

CLASS lcl_events DEFINITION.
  PUBLIC SECTION.
    METHODS:
      on_double_click FOR EVENT double_click
                  OF cl_gui_alv_grid
        IMPORTING e_row
                  e_column
                  es_row_no,

      handle_toolbar FOR EVENT toolbar OF cl_gui_alv_grid
        IMPORTING e_object e_interactive,

      handle_user_command FOR EVENT user_command OF cl_gui_alv_grid
        IMPORTING e_ucomm.

ENDCLASS.

DATA    gr_events_d100 TYPE REF TO lcl_events.