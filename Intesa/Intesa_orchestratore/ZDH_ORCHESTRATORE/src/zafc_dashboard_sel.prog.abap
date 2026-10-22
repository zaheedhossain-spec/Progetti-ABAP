*&---------------------------------------------------------------------*
*& Include          ZAFC_DASHBOARD_SEL
*&---------------------------------------------------------------------*

SELECTION-SCREEN: BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.

SELECT-OPTIONS:
  so_trans FOR zafc_task-zid_transazione,
  so_bukrs FOR zafc_task-zlentity,
  so_perio FOR zafc_task-zperiodo,
  so_task  FOR zafc_task-zid_task.

PARAMETERS:
  p_tstat TYPE zafc_task-zstato_tecnico,
  p_lstat TYPE zafc_task-zstato_logico.

SELECTION-SCREEN: END OF BLOCK b1.

SELECTION-SCREEN: BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.

PARAMETERS p_vari TYPE disvariant-variant.

SELECTION-SCREEN: END OF BLOCK b2.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari.

  gs_variant-report = sy-repid.

  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = gs_variant
      i_save     = 'A'
    IMPORTING
      e_exit     = gv_exit
      es_variant = gs_variant
    EXCEPTIONS
      not_found  = 1
      OTHERS     = 2.

  IF sy-subrc = 0 AND gv_exit IS INITIAL.
    p_vari = gs_variant-variant.
  ENDIF.
