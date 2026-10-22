*&---------------------------------------------------------------------*
*& Report ZAFC2PAPMRUN
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zafc2papmrun.

PARAMETERS:
  env_id   TYPE /nxi/p1_dte_env_id OBLIGATORY MEMORY ID env_id VALUE CHECK,
  ver      TYPE /nxi/p1_dte_ver OBLIGATORY MEMORY ID ver VALUE CHECK,
  cu_fid   TYPE /nxi/p1_dte_cu_fid,
  proc_id  TYPE /nxi/p1_dte_proc_id MEMORY ID proc_id VALUE CHECK,
  activity TYPE /nxi/p1_dte_activity MEMORY ID activity VALUE CHECK,
  fid      TYPE /nxi/p1_dte_fid MEMORY ID fid VALUE CHECK,
  run_id   TYPE /nxi/p1_dte_run_id MEMORY ID run_id VALUE CHECK,
  be_id    TYPE /nxi/p1_dte_be_id MEMORY ID be_id VALUE CHECK,
  run_type TYPE /nxi/p1_dte_run_type MEMORY ID run_type DEFAULT 'RUN' VALUE CHECK,
  pack_id  TYPE /nxi/p1_dte_package_id MEMORY ID pack_id, "If package id is given, then at least 1 param or sel needs to be there
*  pack_par TYPE /nxi/p1_dte_package_param MEMORY ID pack_par,
  pack_par TYPE /nxi/p1_dte_package_param,
*  pack_sel TYPE /nxi/p1_dte_package_sel MEMORY ID pack_sel,
  pack_sel TYPE /nxi/p1_dte_package_sel,
  run_mode TYPE /nxi/p1_dte_run_mode MEMORY ID dialog,
  synch    TYPE rspc_synchronous MEMORY ID synch DEFAULT 'X',
  result   TYPE abap_bool AS CHECKBOX MEMORY ID result.


DATA:
  l_run_id         TYPE /nxi/p1_dte_run_id,
  l_str_f_r        TYPE /nxi/tp1f_r,
  l_str_f          TYPE /nxi/tp1f,
  l_str_fcupa      TYPE /nxi/tp1fcupa,
  l_fid            TYPE /nxi/p1_dte_fid,
  l_cu_fid         TYPE /nxi/p1_dte_cu_fid,
  l_pcu_fid        TYPE /nxi/p1_dte_cu_fid,
  l_count          TYPE int8,
  l_ref_tab        TYPE REF TO data,
  l_str_log_filter TYPE  bal_s_lfil,
  l_str_extn       TYPE bal_s_extn,
  l_tab_log_header TYPE balhdr_t,
  l_dialog         TYPE boolean,
  l_str_layout     TYPE slis_layout_alv,
  l_tab_msg        TYPE  bapiret2_tab,
  l_tab_al         TYPE STANDARD TABLE OF /nxi/tp1al,
  lt_return_values TYPE TABLE OF ddshretval,
  ls_return_values TYPE ddshretval,
  l_rc             TYPE sy-subrc,
  l_shlp           TYPE shlp_descr,
  ls_interface     TYPE ddshiface,
  lt_val           TYPE STANDARD TABLE OF rsselread.

*** Orchestratore - Inizio
DATA: lv_run       TYPE zafc_papm_run,
      lv_run_state TYPE /nxi/p1_dte_run_state,
      lv_jobcount  TYPE tbtcm-jobcount,
      lv_jobname   TYPE tbtcm-jobname,
      lv_stepcount TYPE tbtcm-stepcount.
*** Orchestratore - Fine

FIELD-SYMBOLS:
  <l_tab_data> TYPE STANDARD TABLE.


*##############################################################################
AT SELECTION-SCREEN ON VALUE-REQUEST FOR env_id.
*##############################################################################

  CLEAR l_shlp.
* fill SH structure
  CALL FUNCTION 'F4IF_GET_SHLP_DESCR'
    EXPORTING
      shlpname = '/NXI/P1_SH_ENV'
      shlptype = 'SH'
    IMPORTING
      shlp     = l_shlp.

* define return values
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'ENV_ID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'VER' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.

* call SH
  CALL FUNCTION 'F4IF_START_VALUE_REQUEST'
    EXPORTING
      shlp          = l_shlp
      disponly      = ' '
      maxrecords    = 500
      multisel      = ' '
      cucol         = sy-cucol
      curow         = sy-curow
    IMPORTING
      rc            = l_rc
    TABLES
      return_values = lt_return_values.

* get selected values
  IF l_rc = 0.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'ENV_ID'.
    env_id = ls_return_values-fieldval.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'VER'.

    lt_val = VALUE #( ( name = 'VER' kind = 'P' fieldvalue = ls_return_values-fieldval ) ).

    CALL FUNCTION 'RS_SELECTIONSCREEN_UPDATE'
      EXPORTING
        program       = sy-repid
      TABLES
        updatevalues  = lt_val
      EXCEPTIONS
        no_high_field = 1
        OTHERS        = 2.
    IF sy-subrc IS NOT INITIAL.
      RETURN.
    ENDIF.
  ENDIF.

*##############################################################################
AT SELECTION-SCREEN ON VALUE-REQUEST FOR cu_fid.
*##############################################################################
  CLEAR l_shlp.
* fill SH structure
  CALL FUNCTION 'F4IF_GET_SHLP_DESCR'
    EXPORTING
      shlpname = '/NXI/P1_SH_FID'
      shlptype = 'SH'
    IMPORTING
      shlp     = l_shlp.

* define return values
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'ENV_ID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'VER' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'FID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'F_TYPE' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.

* get values of other parameters
  CLEAR lt_val.
  lt_val = VALUE #( ( name = 'ENV_ID' kind = 'P' )
                    ( name = 'VER'    kind = 'P' )
                    ( name = 'CU_FID' kind = 'P' ) ) .

  CALL FUNCTION 'RS_SELECTIONSCREEN_READ'
    EXPORTING
      program     = sy-repid
    TABLES
      fieldvalues = lt_val.

  READ TABLE lt_val INTO DATA(ls_val) WITH KEY name = 'ENV_ID'.
  IF ls_val-fieldvalue IS NOT INITIAL.
    APPEND VALUE #( shlpname = '/NXI/P1_SH_FID' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
    READ TABLE lt_val INTO ls_val WITH KEY name = 'VER'.
    IF sy-subrc IS INITIAL.
      APPEND VALUE #( shlpname = '/NXI/P1_SH_FID' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
      READ TABLE lt_val INTO ls_val WITH KEY name = 'CU_FID'.
      IF sy-subrc IS INITIAL AND ls_val-fieldvalue IS NOT INITIAL.
        APPEND VALUE #( shlpname = '/NXI/P1_SH_FID' shlpfield = 'FID'   option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
      ENDIF.
    ENDIF.
  ENDIF.
  APPEND VALUE #( shlpname = '/NXI/P1_SH_FID' shlpfield = 'F_TYPE' option = 'EQ' sign = 'I' low = 'CU' ) TO l_shlp-selopt.

* call SH
  CALL FUNCTION 'F4IF_START_VALUE_REQUEST'
    EXPORTING
      shlp          = l_shlp
      disponly      = ' '
      maxrecords    = 500
      multisel      = ' '
      cucol         = sy-cucol
      curow         = sy-curow
    IMPORTING
      rc            = l_rc
    TABLES
      return_values = lt_return_values.

* get selected values
  IF l_rc = 0.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'FID'.
    cu_fid = ls_return_values-fieldval.
    CLEAR lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'ENV_ID'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'VER'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.

    CALL FUNCTION 'RS_SELECTIONSCREEN_UPDATE'
      EXPORTING
        program       = sy-repid
      TABLES
        updatevalues  = lt_val
      EXCEPTIONS
        no_high_field = 1
        OTHERS        = 2.
    IF sy-subrc IS NOT INITIAL.
      RETURN.
    ENDIF.
  ENDIF.

*##############################################################################
AT SELECTION-SCREEN ON VALUE-REQUEST FOR proc_id.
*##############################################################################

  CLEAR l_shlp.
* fill SH structure
  CALL FUNCTION 'F4IF_GET_SHLP_DESCR'
    EXPORTING
      shlpname = '/NXI/P1_SH_PROC_ID_INST'
      shlptype = 'SH'
    IMPORTING
      shlp     = l_shlp.

* define return values
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'ENV_ID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'VER' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'FID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'PROC_ID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
* get values of other parameters
  CLEAR lt_val.
  lt_val = VALUE #( ( name = 'ENV_ID' kind = 'P' )
                    ( name = 'VER'    kind = 'P' )
                    ( name = 'CU_FID'    kind = 'P' ) ) .

  CALL FUNCTION 'RS_SELECTIONSCREEN_READ'
    EXPORTING
      program     = sy-repid
    TABLES
      fieldvalues = lt_val.

  READ TABLE lt_val INTO DATA(ls_val) WITH KEY name = 'ENV_ID'.
  IF ls_val-fieldvalue IS NOT INITIAL.
    APPEND VALUE #( shlpname = '/NXI/P1_SH_PROC_ID_INST' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
    READ TABLE lt_val INTO ls_val WITH KEY name = 'VER'.
    IF sy-subrc IS INITIAL.
      APPEND VALUE #( shlpname = '/NXI/P1_SH_PROC_FID' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
      READ TABLE lt_val INTO ls_val WITH KEY name = 'FID'.
      IF sy-subrc IS INITIAL.
        APPEND VALUE #( shlpname = '/NXI/P1_SH_PROC_FID' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
      ENDIF.
    ENDIF.
  ENDIF.

* call SH
  CALL FUNCTION 'F4IF_START_VALUE_REQUEST'
    EXPORTING
      shlp          = l_shlp
      disponly      = ' '
      maxrecords    = 500
      multisel      = ' '
      cucol         = sy-cucol
      curow         = sy-curow
    IMPORTING
      rc            = l_rc
    TABLES
      return_values = lt_return_values.

* get selected values
  IF l_rc = 0.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'PROC_ID'.
    proc_id = ls_return_values-fieldval.
    CLEAR lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'ENV_ID'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'VER'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'FID'.
    APPEND VALUE #( name = 'CU_FID' kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.

    CALL FUNCTION 'RS_SELECTIONSCREEN_UPDATE'
      EXPORTING
        program       = sy-repid
      TABLES
        updatevalues  = lt_val
      EXCEPTIONS
        no_high_field = 1
        OTHERS        = 2.
    IF sy-subrc IS NOT INITIAL.
      RETURN.
    ENDIF.
  ENDIF.

*##############################################################################
AT SELECTION-SCREEN ON VALUE-REQUEST FOR activity.
*##############################################################################

  CLEAR l_shlp.
* fill SH structure
  CALL FUNCTION 'F4IF_GET_SHLP_DESCR'
    EXPORTING
      shlpname = '/NXI/P1_SH_ACTIVITY'
      shlptype = 'SH'
    IMPORTING
      shlp     = l_shlp.

* define return values
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'ENV_ID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'VER' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'FID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'PROC_ID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'ACTIVITY' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
* get values of other parameters
  CLEAR lt_val.
  lt_val = VALUE #( ( name = 'ENV_ID'  kind = 'P' )
                    ( name = 'VER'     kind = 'P' )
                    ( name = 'CU_FID'     kind = 'P' )
                    ( name = 'PROC_ID' kind = 'P' ) ) .

  CALL FUNCTION 'RS_SELECTIONSCREEN_READ'
    EXPORTING
      program     = sy-repid
    TABLES
      fieldvalues = lt_val.

  READ TABLE lt_val INTO DATA(ls_val) WITH KEY name = 'ENV_ID'.
  IF ls_val-fieldvalue IS NOT INITIAL.
    APPEND VALUE #( shlpname = '/NXI/P1_SH_ACTIVITY' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
    READ TABLE lt_val INTO ls_val WITH KEY name = 'VER'.
    IF sy-subrc IS INITIAL.
      APPEND VALUE #( shlpname = '/NXI/P1_SH_ACTIVITY' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
      READ TABLE lt_val INTO ls_val WITH KEY name = 'FID'.
      IF sy-subrc IS INITIAL.
        APPEND VALUE #( shlpname = '/NXI/P1_SH_PROC_FID' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
        READ TABLE lt_val INTO ls_val WITH KEY name = 'PROC_ID'.
        IF sy-subrc IS INITIAL.
          APPEND VALUE #( shlpname = '/NXI/P1_SH_ACTIVITY' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

* call SH
  CALL FUNCTION 'F4IF_START_VALUE_REQUEST'
    EXPORTING
      shlp          = l_shlp
      disponly      = ' '
      maxrecords    = 500
      multisel      = ' '
      cucol         = sy-cucol
      curow         = sy-curow
    IMPORTING
      rc            = l_rc
    TABLES
      return_values = lt_return_values.

* get selected values
  IF l_rc = 0.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'ACTIVITY'.
    activity = ls_return_values-fieldval.
    CLEAR lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'ENV_ID'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'VER'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'FID'.
    APPEND VALUE #( name = 'CU_FID' kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'PROC_ID'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.

    CALL FUNCTION 'RS_SELECTIONSCREEN_UPDATE'
      EXPORTING
        program       = sy-repid
      TABLES
        updatevalues  = lt_val
      EXCEPTIONS
        no_high_field = 1
        OTHERS        = 2.
    IF sy-subrc IS NOT INITIAL.
      RETURN.
    ENDIF.
  ENDIF.

*##############################################################################
AT SELECTION-SCREEN ON VALUE-REQUEST FOR fid.
*##############################################################################
  CLEAR l_shlp.
* fill SH structure
  CALL FUNCTION 'F4IF_GET_SHLP_DESCR'
    EXPORTING
      shlpname = '/NXI/P1_SH_FID'
      shlptype = 'SH'
    IMPORTING
      shlp     = l_shlp.

* define return values
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'ENV_ID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'VER' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.
  READ TABLE l_shlp-interface WITH KEY shlpfield = 'FID' INTO ls_interface.
  IF sy-subrc = 0.
    ls_interface-valfield = 'X'.
    MODIFY l_shlp-interface FROM ls_interface INDEX sy-tabix.
  ENDIF.

* get values of other parameters
  CLEAR lt_val.
  lt_val = VALUE #( ( name = 'ENV_ID' kind = 'P' )
                    ( name = 'VER'    kind = 'P' ) ) .

  CALL FUNCTION 'RS_SELECTIONSCREEN_READ'
    EXPORTING
      program     = sy-repid
    TABLES
      fieldvalues = lt_val.

  READ TABLE lt_val INTO DATA(ls_val) WITH KEY name = 'ENV_ID'.
  IF ls_val-fieldvalue IS NOT INITIAL.
    APPEND VALUE #( shlpname = '/NXI/P1_SH_FID' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
    READ TABLE lt_val INTO ls_val WITH KEY name = 'VER'.
    IF sy-subrc IS INITIAL.
      APPEND VALUE #( shlpname = '/NXI/P1_SH_FID' shlpfield = ls_val-name option = 'EQ' sign = 'I' low = ls_val-fieldvalue ) TO l_shlp-selopt.
    ENDIF.
  ENDIF.

* call SH
  CALL FUNCTION 'F4IF_START_VALUE_REQUEST'
    EXPORTING
      shlp          = l_shlp
      disponly      = ' '
      maxrecords    = 500
      multisel      = ' '
      cucol         = sy-cucol
      curow         = sy-curow
    IMPORTING
      rc            = l_rc
    TABLES
      return_values = lt_return_values.

* get selected values
  IF l_rc = 0.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'FID'.
    fid = ls_return_values-fieldval.
    CLEAR lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'ENV_ID'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.
    READ TABLE lt_return_values INTO ls_return_values WITH KEY fieldname = 'VER'.
    APPEND VALUE #( name = ls_return_values-fieldname kind = 'P' fieldvalue = ls_return_values-fieldval ) TO lt_val.

    CALL FUNCTION 'RS_SELECTIONSCREEN_UPDATE'
      EXPORTING
        program       = sy-repid
      TABLES
        updatevalues  = lt_val
      EXCEPTIONS
        no_high_field = 1
        OTHERS        = 2.
    IF sy-subrc IS NOT INITIAL.
      RETURN.
    ENDIF.
  ENDIF.

*##############################################################################
START-OF-SELECTION.
*##############################################################################
  IF fid IS NOT INITIAL.
    SELECT SINGLE * FROM /nxi/tp1f INTO l_str_f
      WHERE env_id = env_id
        AND ver    = ver
        AND fid    = fid.
    IF sy-subrc IS NOT INITIAL.
      IF sy-batch <> 'X'. "Dialog mode
        MESSAGE i068(/nxi/p1_fw).
        RETURN.
      ELSE.
        MESSAGE e068(/nxi/p1_fw).
      ENDIF.
    ELSE.
      l_fid = fid.
      l_cu_fid = l_str_f-pcu_fid.
    ENDIF.
  ELSEIF activity IS NOT INITIAL.
    SELECT SINGLE * FROM /nxi/tp1fcupa INTO l_str_fcupa
      WHERE env_id = env_id
        AND ver    = ver
        AND fid    = cu_fid
        AND proc_id = proc_id
        AND activity = activity.
    IF sy-subrc IS NOT INITIAL.
      IF sy-batch <> 'X'. "Dialog mode
        MESSAGE i370(/nxi/p1_fw).
        RETURN.
      ELSE.
        MESSAGE e370(/nxi/p1_fw).
      ENDIF.
    ELSE.
      l_fid = l_str_fcupa-activity_fid.
      l_cu_fid = cu_fid.
    ENDIF.
  ELSE.
    IF sy-subrc IS NOT INITIAL.
      IF sy-batch <> 'X'. "Dialog mode
        MESSAGE i369(/nxi/p1_fw).
        RETURN.
      ELSE.
        MESSAGE e369(/nxi/p1_fw).
      ENDIF.
    ENDIF.
  ENDIF.

  IF proc_id IS NOT INITIAL.
    IF l_cu_fid <> cu_fid.
      l_pcu_fid = l_fid.
      DO 100 TIMES.
        SELECT SINGLE pcu_fid FROM /nxi/tp1f INTO l_pcu_fid
          WHERE env_id = env_id
                AND ver    = ver
                AND fid    = l_pcu_fid.
        IF sy-subrc IS INITIAL.
          IF l_cu_fid = l_pcu_fid.
            EXIT.
          ENDIF.
        ELSE.
          EXIT.
        ENDIF.
      ENDDO.
      IF l_cu_fid <> l_pcu_fid.
        IF sy-batch <> 'X'. "Dialog mode
          MESSAGE i372(/nxi/p1_fw) WITH proc_id cu_fid fid.
          RETURN.
        ELSE.
          MESSAGE e372(/nxi/p1_fw) WITH proc_id cu_fid fid.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

  IF /nxi/cl_p1_app_helper=>is_active( EXPORTING iv_env_id = env_id iv_ver = ver iv_fid = l_fid ) = abap_false.
    IF sy-batch <> 'X'. "Dialog mode
      MESSAGE i232(/nxi/p1_fw) WITH l_fid.
      RETURN.
    ELSE.
      MESSAGE e232(/nxi/p1_fw) WITH l_fid.
    ENDIF.
  ENDIF.

*** Orchestratore - Inizio
  IF sy-batch IS NOT INITIAL.
** lettura job id
    CLEAR: lv_jobcount,
           lv_jobname,
           lv_stepcount.

    CALL FUNCTION 'GET_JOB_RUNTIME_INFO'
      IMPORTING
*       EVENTID         =
*       EVENTPARM       =
*       EXTERNAL_PROGRAM_ACTIVE       =
        jobcount        = lv_jobcount
        jobname         = lv_jobname
        stepcount       = lv_stepcount
      EXCEPTIONS
        no_runtime_info = 1
        OTHERS          = 2.
    IF sy-subrc <> 0.
* Implement suitable error handling here
*  message
    ENDIF.

  ENDIF.
*** Orchestratore - fine


  IF run_id IS INITIAL.
    l_run_id = cl_system_uuid=>create_uuid_c32_static( ).
  ELSE.
    l_run_id = run_id.
  ENDIF.

  CALL FUNCTION '/NXI/P1_FW_RUN_FUNCTION_PC'
    EXPORTING
      i_env_id           = env_id
      i_ver              = ver
      i_proc_id          = proc_id
      i_activity         = activity
      i_fid              = l_fid
      i_run_id           = l_run_id
      i_be_id            = be_id
      i_run_type         = run_type
      i_package_id       = pack_id
      i_package_param    = pack_par
      i_package_sel      = pack_sel
      i_run_mode         = run_mode
      i_rspc_synchronous = synch
    IMPORTING
      e_tab_msg          = l_tab_msg.

** Orchestratore - Inizio
  IF sy-batch IS NOT INITIAL.
    CLEAR: lv_run_state.
** Valuta esito funzione
    lv_run_state = 'OK'.
    READ TABLE l_tab_msg TRANSPORTING NO FIELDS WITH KEY type = 'W'.
    IF sy-subrc = 0.
      lv_run_state = 'WARNING'.
    ENDIF.
    READ TABLE l_tab_msg TRANSPORTING NO FIELDS WITH KEY type = 'E'.
    IF sy-subrc = 0.
      lv_run_state = 'ERROR'.
    ENDIF.
    READ TABLE l_tab_msg TRANSPORTING NO FIELDS WITH KEY type = 'A'.
    IF sy-subrc = 0.
      lv_run_state = 'ABORT'.
    ENDIF.

* Salvo log elaborazione per Task runner
    CLEAR: lv_run.
    lv_run-jobcount   = lv_jobcount.
    lv_run-jobname    = lv_jobname.
*  lv_run-guid       = lv_str_app-str_al-guid.
    lv_run-run_id     = l_run_id.
    lv_run-run_state  = lv_run_state.
*  lv_run-balloghndl = lv_str_app-str_al-balloghndl.
    lv_run-proc_id    = proc_id.
    lv_run-activity   = activity.
    lv_run-run_type   = run_type.
    lv_run-erdat      = sy-datum.
    lv_run-erzet      = sy-uzeit.
    MODIFY zafc_papm_run FROM lv_run.
  ENDIF.
** Orchestratore - Fine

  IF sy-batch <> 'X'. "Dialog mode, so show result


    IF lines( l_tab_msg ) > 0.

      DATA(l_tab_msg_bal) =  /nxi/cl_p1_fw_helper=>map_message_bapiret2_to_bal( i_tab_bapi_msg = l_tab_msg ).

      DATA: l_str_log_handle TYPE balloghndl,
            l_tab_log_handle TYPE bal_t_logh,
            l_str_log        TYPE bal_s_log.

      l_str_log-object    = '/NXI/P1'.
      l_str_log-subobject = '/NXI/P1_RUN'.
      l_str_log-alprog    = sy-cprog.
      l_str_log-aluser    = sy-uname.
      l_str_log-extnumber = l_run_id.
* create an initial log file
      CALL FUNCTION 'BAL_LOG_CREATE'
        EXPORTING
          i_s_log      = l_str_log
        IMPORTING
          e_log_handle = l_str_log_handle
        EXCEPTIONS
          OTHERS       = 1.
      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                 WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.

      LOOP AT l_tab_msg_bal ASSIGNING FIELD-SYMBOL(<l_str_msg_bal>).


        CALL FUNCTION 'BAL_LOG_MSG_ADD'
          EXPORTING
            i_log_handle = l_str_log_handle
            i_s_msg      = <l_str_msg_bal>
          EXCEPTIONS
            OTHERS       = 1.
        IF sy-subrc <> 0.
          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                   WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
        ENDIF.

        APPEND l_str_log_handle TO l_tab_log_handle.
        CALL FUNCTION 'BAL_DB_SAVE'
          EXPORTING
            i_t_log_handle = l_tab_log_handle.

      ENDLOOP.

    ENDIF.



    l_str_extn-sign = 'I'.
    l_str_extn-option = 'EQ'.
    l_str_extn-low = l_run_id.
    APPEND l_str_extn TO l_str_log_filter-extnumber.

    CALL FUNCTION 'BAL_DB_SEARCH'
      EXPORTING
*       I_CLIENT           = SY-MANDT
        i_s_log_filter     = l_str_log_filter
*       I_T_SEL_FIELD      =
      IMPORTING
        e_t_log_header     = l_tab_log_header
      EXCEPTIONS
        log_not_found      = 1
        no_filter_criteria = 2
        OTHERS             = 3.
    IF sy-subrc <> 0.
* Implement suitable error handling here
    ENDIF.

    IF l_tab_log_header IS NOT INITIAL.
      CALL FUNCTION 'BAL_DB_LOAD'
        EXPORTING
          i_t_log_header = l_tab_log_header
*         I_T_LOG_HANDLE =
*         I_T_LOGNUMBER  =
*         I_CLIENT       = SY-MANDT
*         I_DO_NOT_LOAD_MESSAGES              = ' '
*         I_EXCEPTION_IF_ALREADY_LOADED       =
*         I_LOCK_HANDLING                     = 2
*   IMPORTING
*         E_T_LOG_HANDLE =
*         E_T_MSG_HANDLE =
*         E_T_LOCKED     =
*   EXCEPTIONS
*         NO_LOGS_SPECIFIED                   = 1
*         LOG_NOT_FOUND  = 2
*         LOG_ALREADY_LOADED                  = 3
*         OTHERS         = 4
        .
      IF sy-subrc <> 0.
* Implement suitable error handling here
      ENDIF.

      CALL FUNCTION 'BAL_DSP_LOG_DISPLAY'
*        EXPORTING
*         I_S_DISPLAY_PROFILE  =
*         i_t_log_handle       = l_log_handle
*         I_T_MSG_HANDLE       =
*         I_S_LOG_FILTER       =
*         I_S_MSG_FILTER       =
*         I_T_LOG_CONTEXT_FILTER              =
*         I_T_MSG_CONTEXT_FILTER              =
*         I_AMODAL             = ' '
*         I_SRT_BY_TIMSTMP     = ' '
*         I_MSG_CONTEXT_FILTER_OPERATOR       = 'A'
*     IMPORTING
*         E_S_EXIT_COMMAND     =
        EXCEPTIONS
          profile_inconsistent = 1
          internal_error       = 2
          no_data_available    = 3
          no_authority         = 4
          OTHERS               = 5.
      IF sy-subrc <> 0.
      ENDIF.
    ENDIF.


    IF  result = 'X'.
      SELECT SINGLE * FROM /nxi/tp1f_r INTO l_str_f_r WHERE env_id = env_id AND ver = ver AND fid = l_fid.
      IF sy-subrc = 0 AND l_str_f_r-ddic_table <> ''.
        SELECT COUNT( * ) INTO l_count FROM (l_str_f_r-ddic_table)
        WHERE fs_per_proc_id_ = proc_id AND fs_per_activity_ = activity.
        IF l_count < 2000000.
          CREATE DATA l_ref_tab TYPE STANDARD TABLE OF (l_str_f_r-ddic_table).
          ASSIGN l_ref_tab->* TO <l_tab_data>.
          SELECT * FROM (l_str_f_r-ddic_table) INTO TABLE <l_tab_data>
          WHERE fs_per_proc_id_ = proc_id AND fs_per_activity_ = activity.

          l_str_layout-colwidth_optimize = 'X'.

          DATA l_tab_field_catalogue TYPE  slis_t_fieldcat_alv.
          CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
            EXPORTING
              i_structure_name = CONV tabname( l_str_f_r-ddic_table )
            CHANGING
              ct_fieldcat      = l_tab_field_catalogue.
          LOOP AT l_tab_field_catalogue ASSIGNING FIELD-SYMBOL(<l_str_fcat>) WHERE seltext_l = '' AND seltext_m = '' AND seltext_s = ''.
            <l_str_fcat>-seltext_l = <l_str_fcat>-fieldname.
          ENDLOOP.
          CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
            EXPORTING
*             I_INTERFACE_CHECK                 = ' '
*             I_BYPASSING_BUFFER                = ' '
*             I_BUFFER_ACTIVE  = ' '
*             I_CALLBACK_PROGRAM                = sy-repid
*             I_CALLBACK_PF_STATUS_SET          = ' '
*             I_CALLBACK_USER_COMMAND           = ' '
*             I_CALLBACK_TOP_OF_PAGE            = ' '
*             I_CALLBACK_HTML_TOP_OF_PAGE       = ' '
*             I_CALLBACK_HTML_END_OF_LIST       = ' '
              i_structure_name = CONV tabname( l_str_f_r-ddic_table )
*             I_BACKGROUND_ID  = ' '
*             I_GRID_TITLE     =
*             I_GRID_SETTINGS  =
              is_layout        = l_str_layout
              it_fieldcat      = l_tab_field_catalogue
*             IT_EXCLUDING     =
*             IT_SPECIAL_GROUPS                 =
*             IT_SORT          =
*             IT_FILTER        =
*             IS_SEL_HIDE      =
*             I_DEFAULT        = 'X'
              i_save           = 'X'
*             IS_VARIANT       =
*             IT_EVENTS        =
*             IT_EVENT_EXIT    =
*             IS_PRINT         =
*             IS_REPREP_ID     =
*             I_SCREEN_START_COLUMN             = 0
*             I_SCREEN_START_LINE               = 0
*             I_SCREEN_END_COLUMN               = 0
*             I_SCREEN_END_LINE                 = 0
*             I_HTML_HEIGHT_TOP                 = 0
*             I_HTML_HEIGHT_END                 = 0
*             IT_ALV_GRAPHICS  =
*             IT_HYPERLINK     =
*             IT_ADD_FIELDCAT  =
*             IT_EXCEPT_QINFO  =
*             IR_SALV_FULLSCREEN_ADAPTER        =
* IMPORTING
*             E_EXIT_CAUSED_BY_CALLER           =
*             ES_EXIT_CAUSED_BY_USER            =
            TABLES
              t_outtab         = <l_tab_data>
            EXCEPTIONS
              program_error    = 1
              OTHERS           = 2.
          IF sy-subrc <> 0.
* Implement suitable error handling here
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.

*    IF browser = 'X'.
*      DATA:
*        l_str_parameter TYPE ihttpnvp,
*        l_tab_parameter TYPE tihttpnvp,
*        l_url           TYPE string,
*        l_url_c(1000)   TYPE c,
*        l_local_url     TYPE string,
*        l_host          TYPE string,
*        l_port          TYPE string,
*        l_protocol      TYPE string.
*
*      l_str_parameter-name  = 'sap-client'. l_str_parameter-value = sy-mandt. APPEND l_str_parameter TO l_tab_parameter.
*      l_str_parameter-name  = 'ApplType'. l_str_parameter-value = 'P1_F_EXECUTION'. APPEND l_str_parameter TO l_tab_parameter.
*      l_str_parameter-name  = 'Key'. l_str_parameter-value = |{ env_id };{ ver };;{ proc_id };{ activity };;{ l_run_id };{ pack_id };{ run_type };|.
*      APPEND l_str_parameter TO l_tab_parameter.
*
*      CALL METHOD cl_http_ext_webapp=>create_url_for_bsp_application
*        EXPORTING
*          bsp_application      = '/NXI/P1_PROCESSFLOW'
*          bsp_start_page       = 'index.html'
*          bsp_start_parameters = l_tab_parameter
*        IMPORTING
*          protocol             = l_protocol
*          host                 = l_host
*          port                 = l_port
*          local_url            = l_local_url.
*
*      l_url = |{ l_protocol }://{ l_host }:{ l_port }{ l_local_url }|.
*      l_url_c = l_url.
*
*      CALL FUNCTION 'CALL_BROWSER'
*        EXPORTING
*          url                    = l_url_c
**         WINDOW_NAME            = ' '
**         NEW_WINDOW             = ' '
**         BROWSER_TYPE           =
**         CONTEXTSTRING          =
*        EXCEPTIONS
*          frontend_not_supported = 1
*          frontend_error         = 2
*          prog_not_found         = 3
*          no_batch               = 4
*          unspecified_error      = 5
*          OTHERS                 = 6.
*      IF sy-subrc <> 0.
** Implement suitable error handling here
*      ENDIF.
*    ENDIF.

  ELSE.

    SELECT * FROM /nxi/tp1al INTO TABLE l_tab_al WHERE run_id = l_run_id. "#EC CI_NOFIELD
    IF line_exists( l_tab_al[ run_state = 'ABORT' ] ).
      MESSAGE e020(/nxi/p1_fw) WITH fid.
    ENDIF.

  ENDIF.
