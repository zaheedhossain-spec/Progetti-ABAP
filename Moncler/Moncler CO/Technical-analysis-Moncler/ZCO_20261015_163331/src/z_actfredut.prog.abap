*&---------------------------------------------------------------------*
*& Report Z_ACTFREDUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT z_actfredut.

INCLUDE z_actfredut_top.
INCLUDE z_actfredut_f01.
INCLUDE z_actfredut_f02.
INCLUDE z_actfredut_f03.

INITIALIZATION.
  PERFORM set_init_data.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    IF screen-group1 = 'SIM'.
      IF p_s2 = 'X'.
        screen-active = 1.   " mostra
      ELSE.
        screen-active = 0.   " nasconde
      ENDIF.
      MODIFY SCREEN.
    ENDIF.

"Begin L.A. - Fix: Add ALV Layout selection in "Revaluation table results"
*    IF screen-group1 = 'LAY'.
*      IF p_s4 = 'X'.
*        screen-active = 1.
*      ELSE.
*        screen-active = 0.
*      ENDIF.
*      MODIFY SCREEN.
*    ENDIF.
  ENDLOOP.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_layo.
  PERFORM salv_layout.
"End L.A. - Fix: Add ALV Layout selection in "Revaluation table results"

START-OF-SELECTION.

  PERFORM auth_check.

  CASE 'X'.
    WHEN p_s1.
      PERFORM get_data.
      PERFORM print_data.

    WHEN p_s2.
      PERFORM get_data.
      PERFORM post.
      PERFORM save_db.

      SORT gt_output BY poper werks ASCENDING.
      PERFORM print_table USING gt_output 'X' TEXT-c99.

    WHEN p_s3.
      PERFORM retrieve_data.

*Inizio modifiche Gabriele Giovannangeli 19/05/2026
    WHEN p_s4.
      PERFORM get_data_matactval.
      IF gt_matactval_cds[] IS NOT INITIAL.
        PERFORM print_table USING gt_matactval_cds 'X' TEXT-c08.
      ENDIF.
*Fine modifiche Gabriele Giovannangeli 19/05/2026

    WHEN OTHERS.
  ENDCASE.
