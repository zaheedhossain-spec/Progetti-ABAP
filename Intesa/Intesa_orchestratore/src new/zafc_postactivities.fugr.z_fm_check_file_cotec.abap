FUNCTION Z_FM_CHECK_FILE_COTEC .
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IS_STEP) TYPE  ZAFC_STEP
*"     VALUE(IS_CUST) TYPE  ZAFC_STEP_CUST
*"  EXPORTING
*"     VALUE(EV_STATUS) TYPE  ABAP_BOOL
*"     VALUE(EV_MESSAGE) TYPE  ZAFC_DE_MESSAGE
*"----------------------------------------------------------------------

* Variabili lettura variante
  DATA: lv_report  LIKE rsvar-report,
        lv_variant LIKE rsvar-variant,
        lt_valutab TYPE TABLE OF rsparams,
        ls_valutab TYPE rsparams,
        lv_zflowid TYPE ztb_flow_def-zflow_id,
        lv_lent    TYPE ztb_flow_def-zlentity,
        lv_sys     TYPE ztb_flow_def-zsource_sys,
        lt_file_list TYPE STANDARD TABLE OF EPS2FILI,
        lv_cnt_file TYPE i.

* Variabili lettura da tabella ZTB_FLOW_DEF
  TYPES: BEGIN OF ty_files_adso,
          scenario TYPE char4,
          calmonth TYPE char6,
          idflusso TYPE char10,
          nomefile TYPE char100,
        END OF ty_files_adso.

  DATA lt_files_adso TYPE TABLE OF ty_files_adso.

* Variabili lettura AL11
  DATA: lt_files_al11 TYPE TABLE OF salfldir,
        lt_files_filtered_al11 TYPE TABLE OF salfldir,
        lv_directory TYPE salfile-longname,
        lv_pattern TYPE string.

* 1° Fase: Lettura Variante
  CLEAR: lv_report,
         lv_variant,
         lt_valutab,
         lt_valutab[],
         ls_valutab.

  lv_report  = is_cust-z_step_name.
  lv_variant = is_cust-z_step_variant.

  CALL FUNCTION 'RS_VARIANT_CONTENTS'
    EXPORTING
      report               = lv_report
      variant              = lv_variant
    TABLES
      valutab              = lt_valutab
    EXCEPTIONS
      variant_non_existent = 1
      variant_obsolete     = 2
      OTHERS               = 3.

  IF sy-subrc <> 0.
    ev_status = zcl_afc_db=>cv_log_onhold. "ERROR
*    ev_message = 'Errore lettura variante'.
    MESSAGE e017(ZAFC_MSG) INTO ev_message.
    RETURN.
  ENDIF.

  CLEAR: lv_zflowid,
         lv_lent,
         lv_sys.

  CLEAR ls_valutab.
  READ TABLE lt_valutab INTO ls_valutab WITH KEY selname = 'P_FLOW'.
  IF sy-subrc EQ 0.
    lv_zflowid = ls_valutab-low.
  ENDIF.

  CLEAR ls_valutab.
  READ TABLE lt_valutab INTO ls_valutab WITH KEY selname = 'S_LENT'.
  IF sy-subrc EQ 0.
    lv_lent = ls_valutab-low.
  ENDIF.

  CLEAR ls_valutab.
  READ TABLE lt_valutab INTO ls_valutab WITH KEY selname = 'P_SYS'.
  IF sy-subrc EQ 0.
    lv_sys = ls_valutab-low.
  ENDIF.

* 2° Fase: Lettura da files da tabella ZTB_FLOW_DEF
* Estraggo il nome della tabella che mi interessa in base alla variante (ZTT_NAME)
  SELECT SINGLE f~ztt_name, f~zvt_name
    FROM ztb_flow_def AS f
    WHERE f~zlentity = @lv_lent
      AND f~zsource_sys = @lv_sys
      AND f~zflow_id = @lv_zflowid
      AND f~ztracc_id = '001'
  INTO ( @DATA(lv_ztt_name), @DATA(lv_zvt_name) ).

  IF sy-subrc <> 0.
    ev_status = zcl_afc_db=>cv_log_onhold. "ERROR
*    ev_message = 'Errore lettura tabella ZTB_FLOW_DEF'.
    MESSAGE e018(ZAFC_MSG) INTO ev_message.
    RETURN.
  ENDIF.

* Estraggo periodo testata del task (ZPERIODO)
  SELECT SINGLE t~zperiodo
    FROM zafc_task AS t
      WHERE t~zid_transazione = @is_step-zid_transazione
  INTO @DATA(lv_zperiodo).

  IF sy-subrc <> 0.
    ev_status = zcl_afc_db=>cv_log_onhold. "ERROR
*    ev_message = 'Errore lettura zperiodo'.
    MESSAGE e019(ZAFC_MSG) INTO ev_message.
    RETURN.
  ENDIF.

* Estraggo la lista di file presenti nell' ADSO
  SELECT DISTINCT lfd~scenario, lfd~calmonth, lfd~idflusso, lfd~nomefile
    FROM (lv_ztt_name) AS lfd
      WHERE lfd~calmonth = @lv_zperiodo
        AND lfd~scenario = '0001'
  INTO TABLE @lt_files_adso.

* 3° Fase: Lettura files da AL11, dopo aver estratto le righe da questo pattern fisso, devo filtrare le righe in base al mio specifico caso
  lv_directory = '/usr/sap/trans/SAPH0/SDI_File/ISA/SIGMA/DH'.

*  CALL FUNCTION 'RZL_READ_DIR_LOCAL' "MFO nome file 32 char
*    EXPORTING
*      name     = lv_directory
*    TABLES
*      file_tbl = lt_files_al11.

CALL FUNCTION 'EPS2_GET_DIRECTORY_LISTING'
  EXPORTING
    iv_dir_name            = lv_directory
  TABLES
    dir_list               = lt_file_list
  EXCEPTIONS
    invalid_eps_subdir     = 1
    sapgparam_failed       = 2
    build_directory_failed = 3
    no_authorization       = 4
    read_directory_failed  = 5
    too_many_read_errors   = 6
    empty_directory_list   = 7
    others                 = 8
  .

  IF sy-subrc <> 0.
    ev_status = zcl_afc_db=>cv_log_onhold. "ERROR
*    ev_message = 'Errore lettura da AL11'.
    MESSAGE e020(ZAFC_MSG) INTO ev_message.
    RETURN.
  ENDIF.

  CLEAR lv_pattern.

  lv_pattern = |{ lv_zvt_name }_{ lv_zperiodo }*|.

*  LOOP AT lt_files_al11 INTO DATA(ls_files_al11).
*    IF ls_files_al11-name CP lv_pattern.
*      APPEND ls_files_al11 TO lt_files_filtered_al11.
*    ENDIF.
*  ENDLOOP.

LOOP AT lt_file_list INTO DATA(ls_file).
  IF ls_file-name CP lv_pattern.
    add 1 to  lv_cnt_file.
  ENDIF.
ENDLOOP.

* 4° Fase: confronto tra le righe delle 2 tabelle
*  IF lines( lt_files_adso ) = lines( lt_files_filtered_al11 ).
  IF lines( lt_files_adso ) = lv_cnt_file.
    ev_status = zcl_afc_db=>cv_log_completed. "OK
    CLEAR ev_message.
  ELSE.
    ev_status = zcl_afc_db=>cv_log_comp_err. "KO
*    ev_message = 'Acquisizione file incompleta'.
    MESSAGE e021(ZAFC_MSG) INTO ev_message.
  ENDIF.


*------------------ Pezzo di codice per verificare se ogni file nell'ADSO sia presente in AL11

*  DATA: lv_mismatch TYPE abap_bool.
*
** Controllo ADSO -> AL11
*  LOOP AT lt_files_adso INTO DATA(ls_file_adso).
*
*    READ TABLE lt_files_filtered_al11 WITH KEY name = ls_file_adso-nomefile TRANSPORTING NO FIELDS.
*
*    IF sy-subrc <> 0.
*      lv_mismatch = abap_true.
*      EXIT.
*    ENDIF.
*
*  ENDLOOP.

*------------------ Pezzo di codice per verificare se ogni file nell'ADSO sia presente in AL11


ENDFUNCTION.
