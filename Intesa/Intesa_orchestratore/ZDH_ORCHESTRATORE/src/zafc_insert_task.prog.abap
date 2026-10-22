*&---------------------------------------------------------------------*
*& Report ZAFC_INSERT_TASK
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zafc_insert_task.

TYPES: BEGIN OF gty_task,
         sel(1),
         zlentity TYPE bukrs,
         zid_task TYPE zafc_de_taskid,
       END OF gty_task.


DATA: gt_task     TYPE STANDARD TABLE OF gty_task,
      go_out      TYPE REF TO cl_gui_alv_grid,
      go_continer TYPE REF TO cl_gui_custom_container,
      gt_fcat     TYPE slis_t_fieldcat_alv,
      gv_periodo  TYPE pvarfield,
      gs_layout   TYPE slis_layout_alv.



START-OF-SELECTION.

  SELECT *
    FROM zafc_step_cust
    INTO TABLE @DATA(gt_cust).

  SORT gt_cust BY zlentity zid_task.

  DELETE ADJACENT DUPLICATES FROM gt_cust COMPARING zlentity zid_task.

  gt_task = CORRESPONDING #( gt_cust ).

  gt_fcat = VALUE #( ( tabname = 'GT_TASK' fieldname = 'ZLENTITY'  seltext_s = 'Entity'   )
                     ( tabname = 'GT_TASK' fieldname = 'ZID_TASK'  seltext_s = 'ID Task'  )
*                     ( tabname = 'GT_TASK' fieldname = 'CHECK'  key_sel = abap_true )<
                    ).

  gs_layout = VALUE #( box_fieldname = 'SEL' ).
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      is_layout                = gs_layout
      it_fieldcat              = gt_fcat
      i_callback_program       = sy-repid
      i_callback_pf_status_set = 'STATO_GUI'
      i_callback_user_command  = 'USER_COMMAND'
    TABLES
      t_outtab                 = gt_task.




END-of-SELECTION.

FORM stato_gui USING param.
  SET PF-STATUS 'STATO_GUI'.
ENDFORM.

FORM user_command USING param1 param2.
  DATA lv_id TYPE zafc_de_id_transazione.
  CASE sy-ucomm.
    WHEN '&BACK' OR '&CANCEL' OR '&EXIT'.
      LEAVE PROGRAM.
    WHEN '&EXECUTE'.

      CALL FUNCTION 'POPUP_TO_GET_ONE_VALUE'
        EXPORTING
          textline1   = 'Inserire Periodo'
*         textline2   = space
*         textline3   = space
          titel       = 'popup'
          valuelength = 6
        IMPORTING
*         answer      =
          value1      = gv_periodo
        .

     CHECK gv_periodo IS NOT INITIAL.

      SELECT MAX( zid_transazione )
        INTO lv_id
        FROM zafc_task.

      LOOP AT gt_task INTO DATA(ls_task) WHERE sel = abap_true.
        ADD 1 TO lv_id.
        CONDENSE lv_id NO-GAPS.
        zcl_afc_db=>create_task(
          EXPORTING
            iv_id_task        =  ls_task-zid_task
            iv_lentity        =  ls_task-zlentity
            iv_periodo        =  CONV #( gv_periodo )
            iv_id_transazione =  lv_id
*        RECEIVING
*          rv_error          =
        ).
      ENDLOOP.
*	WHEN OTHERS.
  ENDCASE.

ENDFORM.
