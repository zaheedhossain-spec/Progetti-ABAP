*&---------------------------------------------------------------------*
*& Report ZREP_EXEC_SQL_QUERY_FROM_TXT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zrep_check_query_l3.

TABLES ztb_qry_anag.

SELECTION-SCREEN BEGIN OF BLOCK b01. "WITH FRAME TITLE TEXT-001.
*PARAMETERS: p_path TYPE string LOWER CASE DEFAULT '/usr/sap/trans/SAPH0/SDI_File/' OBLIGATORY.
*PARAMETERS: p_file TYPE char100 LOWER CASE OBLIGATORY. " Enter any name for the text editor
*SELECT-OPTIONS: so_query FOR ztb_qry_anag-query NO INTERVALS.
PARAMETERS: p_entity TYPE zde_legal_entity. "OBLIGATORY.
SELECT-OPTIONS: so_cntrl FOR ztb_qry_anag-id_controllo.
SELECT-OPTIONS: so_inter FOR ztb_qry_anag-zinterfaccia.
SELECT-OPTIONS: so_clust FOR ztb_qry_anag-z_cluster.
PARAMETERS: p_calmon TYPE char6." DEFAULT sy-datum(6).
*PARAMETERS: p_passo TYPE zde_passo_cu OBLIGATORY DEFAULT '00'.
*PARAMETERS: p_passo TYPE val_text OBLIGATORY DEFAULT '0' VISIBLE LENGTH 10.
PARAMETERS: p_passo TYPE val_text VISIBLE LENGTH 10.
PARAMETERS: r1 RADIOBUTTON GROUP rad1 DEFAULT 'X' USER-COMMAND usercomm,
            r2 RADIOBUTTON GROUP rad1.
PARAMETERS: p_dipend AS CHECKBOX." DEFAULT ''.

SELECTION-SCREEN BEGIN OF LINE.

SELECTION-SCREEN POSITION 1.

SELECTION-SCREEN COMMENT 1(79) TEXT-001.

SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN END OF BLOCK b01.

INCLUDE zrep_check_query_l3_top.
INCLUDE zrep_check_query_l3_pbo.
INCLUDE zrep_check_query_l3_pai.

AT SELECTION-SCREEN OUTPUT.

  LOOP AT SCREEN.
    IF r2 = 'X'.
      IF screen-name = 'P_FLAG'.
        screen-active = '1'.
      ENDIF.
      IF screen-name = 'P_DIPEND'.
        screen-active = '1'.
      ENDIF.
      MODIFY SCREEN.
    ELSE.
      IF screen-name = 'P_FLAG'.
        screen-active = '0'.
      ENDIF.
      IF screen-name = 'P_DIPEND'.
        screen-active = '0'.
      ENDIF.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

*  set calmonth in base all'entity
  SELECT SINGLE a~periodo_elab
   FROM ztb_appl_if17_00 AS a INNER JOIN ztb_lentity_map AS b ON zio_legen = b~zlentity_code
    WHERE b~zlentity = @p_entity
     INTO @p_calmon.
* se entity è BR devo prendere il calmon di ISV
  IF sy-subrc NE 0 AND p_entity EQ 'BR'.
    SELECT SINGLE a~periodo_elab
   FROM ztb_appl_if17_00 AS a INNER JOIN ztb_lentity_map AS b ON zio_legen = b~zlentity_code
    WHERE b~zlentity = 'ISV'
     INTO @p_calmon.
  ENDIF.
* set passo in base all'entity
  SELECT SINGLE zpasso
    FROM ztb_appl_if17_14
     INTO @p_passo
     WHERE zio_legen = @p_entity.
*se entity è BR devo prendere il passo di ISV
  IF sy-subrc NE 0 AND p_entity EQ 'BR'.
    SELECT SINGLE zpasso
     FROM ztb_appl_if17_14
      INTO @p_passo
      WHERE zio_legen = 'ISV'.
  ENDIF.

  IF sy-subrc EQ 0.
    CALL FUNCTION 'CONVERSION_EXIT_ZPASS_OUTPUT'
      EXPORTING
        input  = p_passo
      IMPORTING
        output = p_passo.
  ENDIF.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_entity.
  PERFORM on_value_request_p_entity.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR so_cntrl-low.
  PERFORM on_value_request_so_cntrl.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR so_cntrl-high.
  PERFORM on_value_request_so_cntrl.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR so_inter-low.
  PERFORM on_value_request_so_inter.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR so_inter-high.
  PERFORM on_value_request_so_inter.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_passo.
  PERFORM on_value_request_p_passo.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR so_clust-low.
  PERFORM on_value_request_so_clust.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR so_clust-high.
  PERFORM on_value_request_so_clust.


START-OF-SELECTION.

  IF p_entity IS INITIAL.
    MESSAGE 'Alimentare tutti i campi obbligatori' TYPE 'I'.
    EXIT.
  ENDIF.

  IF r2 EQ 'X'. "esegui programma

    PERFORM check_controlli.

    IF gv_check_controllo IS NOT INITIAL.
      EXIT.
    ENDIF.


    LOOP AT so_clust.

      IF so_clust-low IS NOT INITIAL.

        CALL FUNCTION 'CONVERSION_EXIT_ZCLUSTER_INPUT'
          EXPORTING
            input  = so_clust-low
          IMPORTING
            output = so_clust-low.

        MODIFY so_clust.

      ENDIF.

      IF so_clust-high IS NOT INITIAL.

        CALL FUNCTION 'CONVERSION_EXIT_ZCLUSTER_INPUT'
          EXPORTING
            input  = so_clust-high
          IMPORTING
            output = so_clust-high.

        MODIFY so_clust.

      ENDIF.

    ENDLOOP.

* check sul calmonth
    SELECT SINGLE a~periodo_elab
       FROM ztb_appl_if17_00 AS a INNER JOIN ztb_lentity_map AS b ON zio_legen = b~zlentity_code
        WHERE a~periodo_elab = @p_calmon
          AND b~zlentity = @p_entity
         INTO @gv_calmonth.
    IF sy-subrc NE 0 AND p_entity EQ 'BR'. "controllo aggiuntivo per entity BR
      SELECT SINGLE periodo_elab
       FROM ztb_appl_if17_00
        WHERE periodo_elab = @p_calmon
          AND zio_legen = 'Y3568'
         INTO @gv_calmonth.
    ENDIF.

    IF sy-subrc EQ 0.

      CALL FUNCTION 'CONVERSION_EXIT_ZPASS_INPUT'
        EXPORTING
          input  = p_passo
        IMPORTING
          output = p_passo.

*   CHECK sul passo
      SELECT SINGLE zpasso
        FROM ztb_appl_if17_14
         INTO @DATA(lv_passo)
         WHERE zio_legen = @p_entity
           AND zpasso = @p_passo.
      IF sy-subrc NE 0 AND p_entity EQ 'BR'.
        SELECT SINGLE zpasso
         FROM ztb_appl_if17_14
          INTO @lv_passo
          WHERE zio_legen = 'ISV'
            AND zpasso = @p_passo.
      ENDIF.
      IF sy-subrc EQ 0.
*gestione interdipendenze
        IF p_dipend IS NOT INITIAL.

          DATA: lt_to_process TYPE TABLE OF ztb_interdep_l3-zinter_target,
                lt_processed  TYPE TABLE OF ztb_interdep_l3-zinter_target,
                lv_count      TYPE i.

* Seleziona tutte le righe dalla tabella in base all'entity e al flag
          SELECT zinter_target, zinter_dipendente
            FROM ztb_interdep_l3
            INTO TABLE @DATA(lt_interdep)
            WHERE entity EQ @p_entity
            AND zflag_enable EQ 'X'.

          IF sy-subrc EQ 0.
            SORT lt_interdep ASCENDING BY zinter_dipendente.

            " Aggiungi l'input iniziale alla tabella da processare
            APPEND so_inter-low TO lt_to_process.

            DESCRIBE TABLE lt_to_process LINES lv_count.

            WHILE lv_count > 0.
              " Ottieni il primo elemento da processare
              READ TABLE lt_to_process INTO DATA(lv_to_process) INDEX 1.
              DELETE lt_to_process INDEX 1.

              " Controlla se l'elemento è già stato processato
              DATA(lv_already_processed) = abap_false.
              LOOP AT lt_processed INTO DATA(lv_processed).
                IF lv_processed = lv_to_process.
                  lv_already_processed = abap_true.
                  EXIT.
                ENDIF.
              ENDLOOP.

              IF lv_already_processed = abap_true.
                DESCRIBE TABLE lt_to_process LINES lv_count.
                CONTINUE.
              ENDIF.

              " Aggiungi l'elemento ai processati
              APPEND lv_to_process TO lt_processed.

              " Trova tutte le dipendenze dell'elemento corrente
              LOOP AT lt_interdep INTO DATA(ls_interdep)
                WHERE zinter_target = lv_to_process.

                " Aggiungi la dipendenza a so_inter
                MOVE 'I' TO so_inter-sign.
                MOVE 'EQ' TO so_inter-option.
                MOVE ls_interdep-zinter_dipendente TO so_inter-low.
                MOVE '' TO so_inter-high.
                APPEND so_inter TO so_inter[].
                CLEAR so_inter.

                " Aggiungi la dipendenza alla tabella da processare
                APPEND ls_interdep-zinter_dipendente TO lt_to_process.

              ENDLOOP.

              DESCRIBE TABLE lt_to_process LINES lv_count.
            ENDWHILE.

            " Ordina l'output e rimuovi duplicati
            SORT so_inter[] BY low.
            DELETE ADJACENT DUPLICATES FROM so_inter COMPARING low.

          ENDIF.
        ENDIF.

        SELECT SINGLE zstato
          FROM ztb_qry_overview
          INTO @DATA(lv_checkstato)
          WHERE entity EQ @p_entity
          AND id_controllo IN @so_cntrl[]
            AND zinterfaccia IN @so_inter[]
*          AND calmonth EQ @p_calmon
*          AND zpasso EQ @p_passo
            AND zstato EQ '@42@'.
        IF sy-subrc NE 0.

* estrazione delle query da eseguire
          IF so_clust IS INITIAL.
            SELECT *
              FROM ztb_qry_anag
               INTO TABLE @DATA(gt_anag)
                 WHERE entity EQ @p_entity
                   AND id_controllo  IN @so_cntrl[]
*           AND query  IN @so_query
                   AND zinterfaccia  IN @so_inter[]
                   AND zflag_enable EQ 'X'
                    ORDER BY id_controllo.
          ELSE.
            SELECT *
                FROM ztb_qry_anag
                 INTO TABLE @gt_anag
                   WHERE entity EQ @p_entity
                     AND id_controllo  IN @so_cntrl[]
*           AND query  IN @so_query
                     AND zinterfaccia  IN @so_inter[]
                     AND zflag_enable EQ 'X'
                     AND z_cluster IN @so_clust[]
                      ORDER BY id_controllo.
          ENDIF.
          IF sy-subrc EQ 0.
*     Estrazione lista campi tabella esiti
            PERFORM estrazione_campi_esiti USING p_entity
                                                 gv_calmonth
                                                 p_passo
                                           CHANGING gv_sql_insert
                                                    gv_id_run
                                                    gv_timestamp_run
                                                    gv_timestamp_run_fin.

            LOOP AT gt_anag INTO DATA(gs_anag).
              CLEAR: gv_subrc, gv_sql_string, gv_timestamp, gv_zesecuzione.
*        Estrazione dal file della query
*         PERFORM read_text_file  USING gs_anag
*                                 CHANGING gv_subrc
*                                          gv_sql_string.

*         IF gv_sql_string IS NOT INITIAL.
*          Creazione stringa SQL
              PERFORM review_sql_code   USING gs_anag
                                              gv_sql_insert
                                              p_calmon
                                        CHANGING gv_sql_string
                                                 gv_timestamp
                                                 gv_zesecuzione.

*          Update OVERVIEW con query in corso
              PERFORM update_overview USING  gv_calmonth
                                             gs_anag
                                             gv_timestamp
                                             gv_id_run
                                             p_passo
                                             gv_timestamp_run
                                             gv_timestamp_run_fin
                                             gv_zesecuzione.

              APPEND gs_anag-zinterfaccia TO interfaccietab.
            ENDLOOP.

            SORT interfaccietab ASCENDING.

            DELETE ADJACENT DUPLICATES FROM interfaccietab.

            PERFORM start_job USING gv_sql_string
                             gv_id_run
                             gs_anag
                             gv_timestamp
                             gv_timestamp_run
                             gv_timestamp_run_fin
                             gv_zesecuzione
                             gv_calmonth
                             p_passo.


          ELSE.
            MESSAGE 'Interfaccia e/o id controllo e/o cluster non presenti in anagrafica' TYPE 'I'.
          ENDIF.
        ELSE.
          MESSAGE TEXT-002 TYPE 'I'.
        ENDIF.
      ELSE.
        MESSAGE 'Compagnia e/o passo non presenti nel dominio' TYPE 'I'.
      ENDIF.
    ELSE.
      MESSAGE 'Periodo errato' TYPE 'I'.
    ENDIF.

  ELSE. "visualizza overview

    PERFORM check_controlli.

    IF gv_check_controllo IS NOT INITIAL.
      EXIT.
    ENDIF.

    CALL SCREEN 100.

  ENDIF.

END-OF-SELECTION.
*&---------------------------------------------------------------------*
*& Form READ_TEXT_FILE
*&---------------------------------------------------------------------*
FORM read_text_file  USING ls_anag TYPE ztb_qry_anag
                     CHANGING p_subrc
                              p_sql_string TYPE string.


  DATA: lv_file         TYPE string,
        lv_file_row     TYPE string,
        lt_file_content TYPE TABLE OF string,
        lv_sql_string   TYPE string.

  FIELD-SYMBOLS <hex_container> TYPE x.

  lv_file = ls_anag-path && '/' && ls_anag-nome_file.

  OPEN DATASET lv_file FOR INPUT IN TEXT MODE ENCODING DEFAULT WITH WINDOWS LINEFEED.

  IF sy-subrc NE 0.
    WRITE |Dataset: { lv_file } does not exist|.
    EXIT.
  ELSE.
    CLEAR p_sql_string.

    DO.
      READ DATASET lv_file INTO lv_file_row .
      IF sy-subrc EQ 0.
        APPEND lv_file_row TO lt_file_content.
        p_sql_string = p_sql_string && | | && lv_file_row.
      ELSE.
        EXIT.
      ENDIF.
      CLEAR lv_file_row.
    ENDDO.

    CLOSE DATASET lv_file.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form EXECUTE_SQL_CODE
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM execute_sql_code USING p_sql_string
                      CHANGING lv_esito.
*

  TYPES: BEGIN OF ty_error_msg,
           filename(100)       TYPE c,
           error_code(4)       TYPE c,
           error_message(1024) TYPE c,
         END OF ty_error_msg,
         tt_error_msg TYPE TABLE OF ty_error_msg.

  DATA: lo_db_manager TYPE REF TO zcl_db_manager,
        lt_error_msg  TYPE tt_error_msg.

  CLEAR lv_esito.
  CREATE OBJECT lo_db_manager.

  TRY.
*    CALL METHOD lo_db_manager->get_data_query
*      EXPORTING
*        iv_sql_string = p_sql_string
*      IMPORTING
*        ev_count      = p_count
*        et_data_query = lt_data
*        et_error_msg  = lt_error_msg.
*   Esecuzione della query
      CALL METHOD lo_db_manager->run_sql
        EXPORTING
          iv_sql_string = p_sql_string
        IMPORTING
          et_error_msg  = lt_error_msg.

    CATCH cx_amdp_error INTO DATA(amdp_error).

  ENDTRY.

  READ TABLE lt_error_msg INTO DATA(ls_check_error) INDEX 1.
  IF sy-subrc EQ 0.
    lv_esito = 'ERROR'.
*   Esito KO -> Scrivere LOG Error
    LOOP AT lt_error_msg INTO DATA(ls_error_msg).
*      IF sy-tabix EQ 1.
*        WRITE  ls_error_msg-error_message.
      PERFORM write_message USING ls_error_msg-error_message.
*      ELSE.
*        WRITE '/' && ls_error_msg-error_message.
*      ENDIF.

    ENDLOOP.
  ELSE.
    IF amdp_error IS BOUND.
      lv_esito = 'ERROR'.
      DATA(lv_message) = amdp_error->get_longtext( ).
      WRITE lv_message.
    ELSE.
      WRITE 'Query executed without errors'.
    ENDIF.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form WRITE_MESSAGE
*&---------------------------------------------------------------------*
FORM write_message  USING p_error_msg.

  CONSTANTS: ca_len TYPE i VALUE 64.

  DATA lv_split TYPE i.

  DO 16 TIMES. "1024 / 64 = 16
    IF p_error_msg+lv_split(ca_len) IS NOT INITIAL.
      WRITE / p_error_msg+lv_split(ca_len).
      ADD ca_len TO lv_split.
    ELSE.
      EXIT.
    ENDIF.
  ENDDO.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form REVIEW_SQL_CODE
*&---------------------------------------------------------------------*
FORM review_sql_code  USING ls_anag TYPE ztb_qry_anag
                            p_sql_insert
                            lv_calmonth
                   CHANGING p_sql_string
                            lv_timestamp
                            lv_zesecuzione.

  DATA: lo_struct_descr TYPE REF TO cl_abap_structdescr,
        lv_build_alias  TYPE string,
        lv_where_string TYPE string,
        lv_sql_insert   TYPE string.
*        wa_comp TYPE abap_compdescr.
  CONSTANTS: lc_separator(2)    TYPE c VALUE '||'.
  FIELD-SYMBOLS <fs_fieldvalue> TYPE any.

*  lo_struct_descr ?= cl_abap_typedescr=>describe_by_data( ls_anag ).
*  LOOP AT lo_struct_descr->components INTO DATA(ls_comp).
*    IF ls_comp-name(5) EQ 'CAMPO'.
*      ASSIGN COMPONENT ls_comp-name OF STRUCTURE ls_anag TO <fs_fieldvalue>.
*      IF <fs_fieldvalue> IS INITIAL.
*        lv_build_alias = |{ lv_build_alias }, '{ <fs_fieldvalue> }' AS { ls_comp-name }|.
**        EXIT.
*      ELSE.
*        IF lv_build_alias IS INITIAL.
*          lv_build_alias = |"{ <fs_fieldvalue> }" AS { ls_comp-name }|.
*          lv_where_string = |"{ <fs_fieldvalue> }"|.
*        ELSE.
*          lv_build_alias = |{ lv_build_alias }, "{ <fs_fieldvalue> }" AS { ls_comp-name }|.
*          lv_where_string = |{ lv_where_string } { lc_separator } "{ <fs_fieldvalue> }"|.
*        ENDIF.
*      ENDIF.
**    else.
*    ENDIF.
*  ENDLOOP.
* timestamp dell'esecuizone della query
  CONCATENATE sy-datum sy-uzeit INTO lv_timestamp.
* numero di esecuzione
  SELECT MAX( zesecuzione )
    FROM ztb_qry_overview
     INTO @DATA(lv_esecuzione)
     WHERE entity       EQ @ls_anag-entity
       AND calmonth     EQ @lv_calmonth
  AND id_controllo EQ @ls_anag-id_controllo.
  IF sy-subrc EQ 0.
    ADD 1 TO lv_esecuzione.
    lv_zesecuzione =  lv_esecuzione.
  ELSE. "prima esecuzione
    lv_zesecuzione =  '1'.
  ENDIF.
  lv_zesecuzione = |{ lv_zesecuzione ALPHA = IN }|.

*  lv_sql_insert = p_sql_insert.
**  aggiorno con le informazione della singola query
*  REPLACE ALL OCCURRENCES OF '%%IDCNTRL%%' IN lv_sql_insert WITH ls_anag-id_controllo.
*  REPLACE ALL OCCURRENCES OF '%%QUERY%%' IN lv_sql_insert WITH ls_anag-query.
*  REPLACE ALL OCCURRENCES OF '%%TMSTMP%%' IN lv_sql_insert WITH lv_timestamp.
*  REPLACE ALL OCCURRENCES OF '%%INTERF%%' IN lv_sql_insert WITH ls_anag-zinterfaccia.
*  REPLACE ALL OCCURRENCES OF '%%ESECUZIONE%%' IN lv_sql_insert WITH lv_zesecuzione.
*  REPLACE ALL OCCURRENCES OF '%%NOMECONT%%' IN lv_sql_insert WITH ls_anag-nome_controllo.
** concateno la query da eseguire
*  p_sql_string = |{ lv_sql_insert } { lv_build_alias } from ( { p_sql_string } ) WHERE ({ lv_where_string }) <> ''|.



ENDFORM.
*&---------------------------------------------------------------------*
*& Form MODIFY_OVERVIEW
*&---------------------------------------------------------------------*
FORM modify_overview USING p_calmonth
                            ls_anag TYPE ztb_qry_anag
                            lv_timestamp
                            lv_id_run
                            lv_esito
                            lv_passo
                            lv_timestamp_run
                            lv_zesecuzione.

  DATA ls_qry_overview TYPE ztb_qry_overview.

  CLEAR ls_qry_overview.

  SELECT SINGLE MAX( id_record )
    FROM ztb_qry_esiti
     INTO @DATA(lv_count)
      WHERE entity    EQ @ls_anag-entity
        AND calmonth  EQ @p_calmonth
        AND query     EQ @ls_anag-query
  AND timestamp EQ @lv_timestamp.
  IF lv_esito IS INITIAL.
    IF lv_count EQ 0.
      lv_esito = 'OK'.
      ls_qry_overview-zstato = '@5B@'.
    ELSE.
      lv_esito = 'KO'.
      ls_qry_overview-zstato = '@5C@'.
    ENDIF.
  ELSE.
    ls_qry_overview-zstato = '@5C@'.
  ENDIF.
  ls_qry_overview-client = sy-mandt.
  ls_qry_overview-id_run = lv_id_run.
  ls_qry_overview-id_controllo = ls_anag-id_controllo.
  ls_qry_overview-entity = ls_anag-entity.
  ls_qry_overview-calmonth = p_calmonth.
  ls_qry_overview-query = ls_anag-query.
  ls_qry_overview-timestamp = lv_timestamp.
  ls_qry_overview-zinterfaccia = ls_anag-zinterfaccia.
  ls_qry_overview-zpasso = lv_passo.
  ls_qry_overview-timestamp_run = lv_timestamp_run.
  ls_qry_overview-zesecuzione = lv_zesecuzione.
  ls_qry_overview-nome_controllo = ls_anag-nome_controllo.
  ls_qry_overview-descrizione_controllo = ls_anag-descrizione_controllo.
  ls_qry_overview-esito = lv_esito.
*  ls_qry_overview-zcount = lv_count.

  MODIFY ztb_qry_overview FROM ls_qry_overview.
  IF sy-subrc EQ 0.
    COMMIT WORK.
  ENDIF.





*  SELECT MAX( id_record )
*    FROM ztb_qry_esiti
*      INTO @DATA(lv_max_record).
*  IF lv_max_record IS NOT INITIAL.
*    ADD 1 TO lv_max_record.
*    lv_max_record = |{ lv_max_record ALPHA = OUT }|.
*  ELSE.
*    lv_max_record = '1'.
*  ENDIF.
*
*  MOVE-CORRESPONDING lt_data TO lt_qry_esiti.
*  MODIFY lt_qry_esiti
*   FROM VALUE #( CLIENT   = sy-mandt
*                ENTITY    = ls_anag-entity
*                CALMONTH  = p_calmonth
*                QUERY     = ls_anag-query
*                ID_RECORD = lv_max_record
*                TIMESTAMP = ls_qry_overview-timestamp )
*   TRANSPORTING CLIENT
*                ENTITY
*                CALMONTH
*                QUERY
*                ID_RECORD
*                TIMESTAMP
*   WHERE CAMPO01 IS NOT INITIAL.

*  MODIFY ZTB_QRY_ESITI FROM lt_qry_esiti.
*  IF sy-subrc EQ 0.
*    COMMIT WORK.
*  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form ESTRAZIONE_CAMPI_ESITI
*&---------------------------------------------------------------------*
FORM estrazione_campi_esiti  USING lv_entity
                                   lv_calmon
                                   lv_passo
                             CHANGING p_sql_insert
                                      lv_id_run
                                      lv_timestamp_run
                                      lv_timestamp_run_fin.

  DATA lv_timestamp(14).

* SELECT fieldname
*   FROM dd03l
*    WHERE tabname = 'ZTB_QRY_ESITI'
*     ORDER BY position
*      INTO TABLE @DATA(lt_fieldname).

* ID Run
  TRY.
      lv_id_run = cl_system_uuid=>create_uuid_x16_static( ).
    CATCH cx_uuid_error.
  ENDTRY.
* timestampo run
  CONCATENATE sy-datum sy-uzeit INTO lv_timestamp_run.
  CONCATENATE sy-datum sy-uzeit INTO lv_timestamp_run_fin.

*  p_sql_insert = 'INSERT INTO "SAPHANADB"."ZTB_QRY_ESITI"("CLIENT", "ID_RUN", "ID_CONTROLLO", "ENTITY", "CALMONTH", "QUERY", "ID_RECORD", "TIMESTAMP", "ZINTERFACCIA", "ZPASSO",'
*                 && | | && '"TIMESTAMP_RUN", "ZESECUZIONE", "NOME_CONTROLLO", "CAMPO00" "CAMPO01", "CAMPO02", "CAMPO03",'
*                 && | | && '"CAMPO04", "CAMPO05", "CAMPO06", "CAMPO07", "CAMPO08", "CAMPO09", "CAMPO10", "CAMPO11", "CAMPO12", "CAMPO13", "CAMPO14", "CAMPO15",'
*                 && | | && '"CAMPO16", "CAMPO17", "CAMPO18", "CAMPO19", "CAMPO20", "CAMPO21", "CAMPO22", "CAMPO23", "CAMPO24", "CAMPO25", "CAMPO26", "CAMPO27",'
*                 && | | && '"CAMPO28", "CAMPO29", "CAMPO30", "CAMPO31", "CAMPO32", "CAMPO33", "CAMPO34", "CAMPO35" ) SELECT'.
*
*
*   LOOP AT lt_fieldname INTO DATA(ls_fieldname).
*     CASE ls_fieldname-fieldname.
*       WHEN 'CLIENT'.
*        p_sql_insert = |{ p_sql_insert } '{ sy-mandt }' AS { ls_fieldname-fieldname }, |.
*      WHEN 'ID_RUN'.
*        p_sql_insert = |{ p_sql_insert } '{ lv_id_run }' AS { ls_fieldname-fieldname }, |.
*      WHEN 'ID_CONTROLLO'.
*        p_sql_insert = |{ p_sql_insert } '%%IDCNTRL%%' AS { ls_fieldname-fieldname }, |.
*       WHEN 'ENTITY'.
*        p_sql_insert = |{ p_sql_insert } '{ lv_entity }' AS { ls_fieldname-fieldname }, |.
*       WHEN 'CALMONTH'.
*        p_sql_insert = |{ p_sql_insert } '{ lv_calmon }' AS { ls_fieldname-fieldname }, |.
*       WHEN 'QUERY'.
*        p_sql_insert = |{ p_sql_insert } '%%QUERY%%' AS { ls_fieldname-fieldname }, |.
*       WHEN 'ID_RECORD'.
*        p_sql_insert = |{ p_sql_insert } LPAD(ROW_NUMBER ( ) OVER(  ), 10, '0') AS { ls_fieldname-fieldname }, |.
*       WHEN 'TIMESTAMP'.
*        p_sql_insert = |{ p_sql_insert } '%%TMSTMP%%' AS { ls_fieldname-fieldname }, |.
*      WHEN 'ZINTERFACCIA'.
*        p_sql_insert = |{ p_sql_insert } '%%INTERF%%' AS { ls_fieldname-fieldname }, |.
*      WHEN 'ZPASSO'.
*        p_sql_insert = |{ p_sql_insert } '{ lv_passo }' AS { ls_fieldname-fieldname }, |.
*      WHEN 'TIMESTAMP_RUN'.
*        p_sql_insert = |{ p_sql_insert } '{ lv_timestamp_run }' AS { ls_fieldname-fieldname }, |.
*      WHEN 'ZESECUZIONE'.
*        p_sql_insert = |{ p_sql_insert } '%%ESECUZIONE%%' AS { ls_fieldname-fieldname }, |.
*      WHEN 'NOME_CONTROLLO'.
*        p_sql_insert = |{ p_sql_insert } '%%NOMECONT%%' AS { ls_fieldname-fieldname }, |.
*     ENDCASE.
*
*   ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form ON_VALUE_REQUEST_P_ENTITY
*&---------------------------------------------------------------------*
FORM on_value_request_p_entity .
  SELECT DISTINCT domvalue_l
    FROM dd07t
     INTO TABLE gt_compagnia
      WHERE domname EQ 'ZDOM_LEGAL_ENTITY'
  AND ( domvalue_l NE 'ISL' AND domvalue_l NE 'CRG' AND domvalue_l NE 'COM' ).
*        AND ddlanguage EQ 'E'.

  IF sy-subrc EQ 0.
    DATA lt_return TYPE TABLE OF ddshretval.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
*       DDIC_STRUCTURE  = ' '
        retfield        = 'domvalue_l'
*       PVALKEY         = ' '
        dynpprog        = sy-repid
        dynpnr          = '1000'
        dynprofield     = 'p_entity'
*       STEPL           = 0
*       WINDOW_TITLE    =
*       VALUE           = ' '
        value_org       = 'S'
*       MULTIPLE_CHOICE = ' '
*       DISPLAY         = ' '
*       CALLBACK_PROGRAM       = ' '
*       CALLBACK_FORM   = ' '
*       CALLBACK_METHOD =
*       MARK_TAB        =
*       IMPORTING
*       USER_RESET      =
      TABLES
        value_tab       = gt_compagnia
*       FIELD_TAB       =
        return_tab      = lt_return
*       DYNPFLD_MAPPING =
      EXCEPTIONS
        parameter_error = 1
        no_values_found = 2
        OTHERS          = 3.
    .
*      IF sy-subrc <> 0.
**   Implement suitable error handling here
*      ENDIF.
*
    IF lt_return IS INITIAL.
      EXIT.
    ENDIF.

    DATA(lv_p_entity) = lt_return[ 1 ]-fieldval.
*  set calmonth in base all'entity
    SELECT SINGLE a~periodo_elab
     FROM ztb_appl_if17_00 AS a INNER JOIN ztb_lentity_map AS b ON zio_legen = b~zlentity_code
      WHERE b~zlentity = @lv_p_entity
    INTO @p_calmon.
*    set passo in base all'entity
    SELECT SINGLE zpasso
      FROM ztb_appl_if17_14
       INTO @p_passo
    WHERE zio_legen = @lv_p_entity.

*se entity è BR bisogna prendere il passo di ISV
    IF sy-subrc NE 0 AND lv_p_entity EQ 'BR'.
      SELECT SINGLE zpasso
       FROM ztb_appl_if17_14
        INTO @p_passo
      WHERE zio_legen = 'ISV'.
    ENDIF.

    CALL FUNCTION 'CONVERSION_EXIT_ZPASS_OUTPUT'
      EXPORTING
        input  = p_passo
      IMPORTING
        output = p_passo.

    DATA lt_dynp_upd TYPE TABLE OF dynpread.
    DATA ls_dynp_upd TYPE dynpread.

    CLEAR: lt_dynp_upd, ls_dynp_upd.
    ls_dynp_upd-fieldname = 'P_ENTITY'.
    ls_dynp_upd-fieldvalue = lv_p_entity.
    APPEND ls_dynp_upd TO lt_dynp_upd.
    CLEAR ls_dynp_upd.
    ls_dynp_upd-fieldname = 'P_CALMON'.
    ls_dynp_upd-fieldvalue = p_calmon.
    APPEND ls_dynp_upd TO lt_dynp_upd.
    CLEAR ls_dynp_upd.
    ls_dynp_upd-fieldname = 'P_PASSO'.
    ls_dynp_upd-fieldvalue = p_passo.
    APPEND ls_dynp_upd TO lt_dynp_upd.
    CLEAR ls_dynp_upd.

    CALL FUNCTION 'DYNP_VALUES_UPDATE'
      EXPORTING
        dyname               = sy-repid
        dynumb               = '1000'
      TABLES
        dynpfields           = lt_dynp_upd
      EXCEPTIONS
        invalid_abapworkarea = 1
        invalid_dynprofield  = 2
        invalid_dynproname   = 3
        invalid_dynpronummer = 4
        invalid_request      = 5
        no_fielddescription  = 6
        undefind_error       = 7
        OTHERS               = 8.
*      IF sy-subrc <> 0.
**       Implement suitable error handling here
*      ENDIF.

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form ON_VALUE_REQUEST_SO_INTER
*&---------------------------------------------------------------------*
FORM on_value_request_so_inter .

  DATA lt_dynp_upd TYPE TABLE OF dynpread.
  DATA ls_dynp_upd TYPE dynpread.
  CLEAR: lt_dynp_upd, ls_dynp_upd.
  ls_dynp_upd-fieldname = 'P_ENTITY'.
  APPEND ls_dynp_upd TO lt_dynp_upd.
  CLEAR ls_dynp_upd.
  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      dyname               = sy-repid
      dynumb               = '1000'
*     TRANSLATE_TO_UPPER   = ' '
*     REQUEST              = ' '
*     PERFORM_CONVERSION_EXITS             = ' '
*     PERFORM_INPUT_CONVERSION             = ' '
*     DETERMINE_LOOP_INDEX = ' '
*     START_SEARCH_IN_CURRENT_SCREEN       = ' '
*     START_SEARCH_IN_MAIN_SCREEN          = ' '
*     START_SEARCH_IN_STACKED_SCREEN       = ' '
*     START_SEARCH_ON_SCR_STACKPOS         = ' '
*     SEARCH_OWN_SUBSCREENS_FIRST          = ' '
*     SEARCHPATH_OF_SUBSCREEN_AREAS        = ' '
    TABLES
      dynpfields           = lt_dynp_upd
    EXCEPTIONS
      invalid_abapworkarea = 1
      invalid_dynprofield  = 2
      invalid_dynproname   = 3
      invalid_dynpronummer = 4
      invalid_request      = 5
      no_fielddescription  = 6
      invalid_parameter    = 7
      undefind_error       = 8
      double_conversion    = 9
      stepl_not_found      = 10
      OTHERS               = 11.
*  IF sy-subrc <> 0.
** Implement suitable error handling here
*  ENDIF.

  DATA(lv_p_entity) = lt_dynp_upd[ 1 ]-fieldvalue.

  IF lv_p_entity IS INITIAL.
    SELECT DISTINCT zinterfaccia
     FROM ztb_qry_anag
    INTO TABLE gt_interfaccia.
  ELSE.
    SELECT DISTINCT zinterfaccia
    FROM ztb_qry_anag
     INTO TABLE @gt_interfaccia
    WHERE entity EQ @lv_p_entity.
  ENDIF.

  SORT gt_interfaccia BY zinterfaccia ASCENDING.

  IF sy-subrc EQ 0.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
*       DDIC_STRUCTURE         = ' '
        retfield    = 'zinterfaccia'
*       PVALKEY     = ' '
        dynpprog    = sy-repid
        dynpnr      = '1000'
        dynprofield = 'so_inter'
*       STEPL       = 0
*       WINDOW_TITLE           =
*       VALUE       = ' '
        value_org   = 'S'
*       MULTIPLE_CHOICE        = ' '
*       DISPLAY     = ' '
*       CALLBACK_PROGRAM       = ' '
*       CALLBACK_FORM          = ' '
*       CALLBACK_METHOD        =
*       MARK_TAB    =
*     IMPORTING
*       USER_RESET  =
      TABLES
        value_tab   = gt_interfaccia
*       FIELD_TAB   =
*       RETURN_TAB  = IT_RETURN.
*       DYNPFLD_MAPPING        =
*    EXCEPTIONS
*       PARAMETER_ERROR        = 1
*       NO_VALUES_FOUND        = 2
*       OTHERS      = 3.
      .
*    IF sy-subrc <> 0.
** Implement suitable error handling here
*    ENDIF.

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form ON_VALUE_REQUEST_P_PASSO
*&---------------------------------------------------------------------*
FORM on_value_request_p_passo .

  SELECT DISTINCT ddtext
  FROM dd07t
   INTO TABLE gt_passo
    WHERE domname EQ 'ZDOM_PASSO_CU'
  AND ddlanguage EQ 'I'.

  IF sy-subrc EQ 0.
    DATA lt_return TYPE TABLE OF ddshretval.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
*       DDIC_STRUCTURE  = ' '
*       retfield        = 'domvalue_l'
        retfield        = 'ddtext'
*       PVALKEY         = ' '
        dynpprog        = sy-repid
        dynpnr          = '1000'
        dynprofield     = 'p_passo'
*       STEPL           = 0
*       WINDOW_TITLE    =
*       VALUE           = ' '
        value_org       = 'S'
*       MULTIPLE_CHOICE = ' '
*       DISPLAY         = ' '
*       CALLBACK_PROGRAM       = ' '
*       CALLBACK_FORM   = ' '
*       CALLBACK_METHOD =
*       MARK_TAB        =
*       IMPORTING
*       USER_RESET      =
      TABLES
        value_tab       = gt_passo
*       FIELD_TAB       =
        return_tab      = lt_return
*       DYNPFLD_MAPPING =
      EXCEPTIONS
        parameter_error = 1
        no_values_found = 2
        OTHERS          = 3.
    .
*      IF sy-subrc <> 0.
**   Implement suitable error handling here
*      ENDIF.

    IF lt_return IS INITIAL.
      EXIT.
    ENDIF.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form ON_VALUE_REQUEST_SO_CNTRL
*&---------------------------------------------------------------------*
FORM on_value_request_so_cntrl .

  SELECT DISTINCT id_controllo, nome_controllo
  FROM ztb_qry_anag
    WHERE id_controllo IS NOT INITIAL
  INTO TABLE @DATA(lt_so_cntrl).

  SORT lt_so_cntrl BY id_controllo ASCENDING.

  IF sy-subrc EQ 0.

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
*       DDIC_STRUCTURE         = ' '
        retfield    = 'id_controllo'
*       PVALKEY     = ' '
        dynpprog    = sy-repid
        dynpnr      = '1000'
        dynprofield = 'so_cntrl'
*       STEPL       = 0
*       WINDOW_TITLE           =
*       VALUE       = ' '
        value_org   = 'S'
*       MULTIPLE_CHOICE        = ' '
*       DISPLAY     = ' '
*       CALLBACK_PROGRAM       = ' '
*       CALLBACK_FORM          = ' '
*       CALLBACK_METHOD        =
*       MARK_TAB    =
*     IMPORTING
*       USER_RESET  =
      TABLES
        value_tab   = lt_so_cntrl
*       FIELD_TAB   =
*       RETURN_TAB  = IT_RETURN.
*       DYNPFLD_MAPPING        =
*    EXCEPTIONS
*       PARAMETER_ERROR        = 1
*       NO_VALUES_FOUND        = 2
*       OTHERS      = 3.
      .
*    IF sy-subrc <> 0.
** Implement suitable error handling here
*    ENDIF.

  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form UPDATE_OVERVIEW
*&---------------------------------------------------------------------*
FORM update_overview  USING p_calmonth
                            ls_anag TYPE ztb_qry_anag
                            lv_timestamp
                            lv_id_run
                            lv_passo
                            lv_timestamp_run
                            lv_timestamp_run_fin
                            lv_zesecuzione.

  DATA ls_qry_overview TYPE ztb_qry_overview.

  CLEAR ls_qry_overview.

  ls_qry_overview-client = sy-mandt.
  ls_qry_overview-id_run = lv_id_run.
  ls_qry_overview-id_controllo = ls_anag-id_controllo.
  ls_qry_overview-entity = ls_anag-entity.
  ls_qry_overview-calmonth = p_calmonth.
  ls_qry_overview-query = ls_anag-query.
  ls_qry_overview-timestamp = lv_timestamp.
  ls_qry_overview-zinterfaccia = ls_anag-zinterfaccia.
  ls_qry_overview-zpasso = lv_passo.
  ls_qry_overview-timestamp_run = lv_timestamp_run.
  ls_qry_overview-timestamp_run_fin = lv_timestamp_run_fin.
  ls_qry_overview-zesecuzione = lv_zesecuzione.
  ls_qry_overview-nome_controllo = ls_anag-nome_controllo.
  ls_qry_overview-descrizione_controllo = ls_anag-descrizione_controllo.
  ls_qry_overview-esito = ''.
*  ls_qry_overview-zcount = 0.
*    ls_qry_overview-zesiti_ok = 0.
  ls_qry_overview-zesiti_ko = 0.
  ls_qry_overview-zesiti_warning = 0.

  ls_qry_overview-zstato = '@42@'.
  ls_qry_overview-z_cluster = ls_anag-z_cluster.

  MODIFY ztb_qry_overview FROM ls_qry_overview.
  IF sy-subrc EQ 0.
    COMMIT WORK.
  ENDIF.


ENDFORM.
*&---------------------------------------------------------------------*
*& Form START_JOB
*&---------------------------------------------------------------------*
FORM start_job USING p_sql_string
                     p_id_run
                     ls_anag TYPE ztb_qry_anag
                     p_timestamp
                     p_timestamp_run
                     p_timestamp_run_fin
                     p_esecuzione
                     p_calmonth
                     lv_passo.

  DATA: lv_jobname  TYPE btcjob, "tbtcjob-jobname,
        lv_jobcount TYPE btcjobcnt. "tbtcjob-jobcount,

  DATA lt_selection      TYPE TABLE OF rsparams.
  DATA ls_selection      TYPE rsparams.

  LOOP AT so_cntrl[] INTO so_cntrl.
    CLEAR: ls_selection.
    ls_selection-selname = 'SO_CNTRL'.
    ls_selection-kind = 'S'.
    ls_selection-sign = 'I'.
    ls_selection-option = so_cntrl-option.
    ls_selection-low = so_cntrl-low.
    ls_selection-high = so_cntrl-high.
    APPEND ls_selection TO lt_selection.
  ENDLOOP.

  LOOP AT so_inter[] INTO so_inter.
    CLEAR: ls_selection.
    ls_selection-selname = 'SO_INTER'.
    ls_selection-kind = 'S'.
    ls_selection-sign = 'I'.
    ls_selection-option = so_inter-option.
    ls_selection-low = so_inter-low.
    ls_selection-high = so_inter-high.
    APPEND ls_selection TO lt_selection.
  ENDLOOP.

  LOOP AT so_clust[] INTO so_clust.
    CLEAR: ls_selection.
    ls_selection-selname = 'SO_CLUST'.
    ls_selection-kind = 'S'.
    ls_selection-sign = 'I'.
    ls_selection-option = so_clust-option.
    ls_selection-low = so_clust-low.
    ls_selection-high = so_clust-high.
    APPEND ls_selection TO lt_selection.
  ENDLOOP.

  lv_jobname = 'ZREP_JOB_EXEC_QUERY_L3'.
*          Open Job
  CALL FUNCTION 'JOB_OPEN'
    EXPORTING
*     delanfrep        = space            " Do Not Use
*     jobgroup         = space            " Group to Which the Job is to be Assigned
      jobname          = lv_jobname       " Job Name
*     sdlstrtdt        = NO_DATE          " Do Not Use
*     sdlstrttm        = NO_TIME          " Do Not Use
*     jobclass         =                  " Job classification
*     check_jobclass   =                  " Reference type CHAR1 for background processing
    IMPORTING
      jobcount         = lv_jobcount      " ID Number of Background Job
*     info             =
*             changing
*     ret              =                  " Special Additional Error Code
    EXCEPTIONS
      cant_create_job  = 1                " Job cannot be created, see system log
      invalid_job_data = 2                " Job Contains Invalid Job Data, See SYSLOG
      jobname_missing  = 3                " Job Name Not Specified
      OTHERS           = 4.
  IF sy-subrc IS INITIAL.
*            Submit Program
    SUBMIT zrep_job_exec_query_l3
*              WITH p_sql EQ p_sql_string
     WITH p_id_run EQ p_id_run
     WITH p_entity EQ ls_anag-entity
*              WITH p_query EQ ls_anag-query
     WITH p_timest EQ p_timestamp
*              WITH p_idcntr EQ ls_anag-id_controllo
*              WITH p_interf EQ ls_anag-zinterfaccia
     WITH p_timrun EQ p_timestamp_run
     WITH p_timruf EQ p_timestamp_run_fin
     WITH p_esecuz EQ p_esecuzione
*              WITH p_nocntr EQ ls_anag-nome_controllo
*              WITH p_decntr EQ ls_anag-descrizione_controllo
     WITH p_calmon EQ p_calmonth
     WITH p_passo EQ lv_passo
     WITH SELECTION-TABLE lt_selection
      VIA JOB lv_jobname NUMBER lv_jobcount
      AND RETURN.

    IF sy-subrc IS INITIAL.
*              Job Close
      CALL FUNCTION 'JOB_CLOSE'
        EXPORTING
*         at_opmode            = space              " Job Start for Operation Mode: Operation Mode Name
*         at_opmode_periodic   = space              " Job Start is Periodic According to Operation Mode
*         calendar_id          = space              " Factory Calendar ID for Start Date Restriction
*         event_id             = space              " Job Start After Event: Event Name
*         event_param          = space              " Job Start After Event: Event Parameter
*         event_periodic       = space              " Job Start is Periodic According to Event
          jobcount             = lv_jobcount        " Job number
          jobname              = lv_jobname         " Job Name
*         laststrtdt           = NO_DATE            " No Start After: Date
*         laststrttm           = NO_TIME            " No Start After: Time
*         prddays              = 0                  " Day Portion of Job Repetition Period
*         prdhours             = 0                  " Minute Portion of Job Repetition Period
*         prdmins              = 0                  " Hour Portion of Job Repetition Period
*         prdmonths            = 0                  " Month Portion of Job Repetition Period
*         prdweeks             = 0                  " Week Portion of Job Repetition Period
*         predjob_checkstat    = space              " Start Job Only if Predecessor Runs Without Error
*         pred_jobcount        = space              " Job Start After Predecessor Job: Predecessor Job Count
*         pred_jobname         = space              " Job Start After Predecessor Job: Predecessor Job Name
*         sdlstrtdt            = NO_DATE            " Start Date of Background Job
*         sdlstrttm            = NO_TIME            " Time of Start Date of Background Job
*         startdate_restriction       = BTC_PROCESS_ALWAYS " Restrictions for Start Date
          strtimmed            = abap_true          " Immediate Execution of Background Job
*         targetsystem         = space              " Target System of Job
*         start_on_workday_not_before = SY-DATUM           " Earliest Start Date for Start 'On Workday'
*         start_on_workday_nr  = 0                  " Number of Workday on Which Job is to Start
*         workday_count_direction     = 0                  " Direction of Workday Count
*         recipient_obj        =                    " The Mail Recipient of the Spool Lists
*         targetserver         = space              " Target Application Server for Job
*         dont_release         = space              " Job Not Released in Spite of Start Condition
*         targetgroup          = space              " Target Application Server Group for Job
*         direct_start         =                    " "X" - Start Without Converting to Time-Based Job
*         inherit_recipient    =                    " Inherit Spool List Recipient of Parent Job
*         inherit_target       =                    " Accept Execution Target of Parent Job
*         register_child       = abap_false         " If batch job, register job as child job
*         time_zone            =                    " Time Zone
*         email_notification   =                    " E-Mail Notification
*                 importing
*         job_was_released     =                    " = 'X', if Job Was Released
*                 changing
*         ret                  =                    " Special Additional Error Code
        EXCEPTIONS
          cant_start_immediate = 1                  " Cannot Start Immediately
          invalid_startdate    = 2                  " Start Condition is Invalid
          jobname_missing      = 3                  " Job Name Missing (Wildcards Allowed)
          job_close_failed     = 4                  " Error During JOB_CLOSE, See SYSLOG
          job_nosteps          = 5                  " Job Specified Does Not Contain Any Steps
          job_notex            = 6                  " Specified Job Does Not Exist
          lock_failed          = 7                  " Lock Attempt Failed
          invalid_target       = 8                  " Target Server or Group is Invalid
          invalid_time_zone    = 9                  " Time Zone Invalid
          OTHERS               = 10.
      IF sy-subrc EQ 0.
        DATA: lv_message       TYPE string,
              lv_interface_msg TYPE string.


        lv_interface_msg = 'Job avviato con successo con la/e seguente/i interfaccia/e: '.

        LOOP AT interfaccietab INTO lv_message.
          lv_message = replace( val = lv_message
                                sub = 'IEQ'
                                with = '' ).
          lv_interface_msg = lv_interface_msg && lv_message && ','.
        ENDLOOP.

        IF interfaccietab IS NOT INITIAL.
          CONDENSE lv_interface_msg.
          MESSAGE lv_interface_msg TYPE 'S'.
        ELSE.
          MESSAGE  'Job avviato con successo' TYPE 'S'.
        ENDIF.
        ELSE.
          MESSAGE  'Errore nella chiusura del job' TYPE 'E'.
      ENDIF.
      ELSE.
        MESSAGE  'Errore nel SUBMIT del job' TYPE 'E'.
    ENDIF.
    ELSE.
      MESSAGE  'Errore nella apertura del job' TYPE 'E'.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form CHECK_CONTROLLI
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM check_controlli .

  IF p_calmon IS INITIAL.
    MESSAGE 'Alimentare tutti i campi obbligatori' TYPE 'I'.
    gv_check_controllo = 'X'.
    EXIT.
  ENDIF.

  IF p_passo IS INITIAL.
    MESSAGE 'Alimentare tutti i campi obbligatori' TYPE 'I'.
    gv_check_controllo = 'X'.
    EXIT.
  ENDIF.

  "se il periodo è in formato carattere, messaggio di errore ed esce dal programma
  IF p_calmon IS NOT INITIAL.
    IF p_calmon CA 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ'.
      MESSAGE 'Formato non corretto' TYPE 'I'.
      gv_check_controllo = 'X'.
      EXIT.
    ENDIF.
  ENDIF.

  IF so_inter-low IS NOT INITIAL AND so_inter-high IS NOT INITIAL OR so_inter-low IS NOT INITIAL AND so_inter-high IS INITIAL OR so_inter-low IS INITIAL AND so_inter-high IS NOT INITIAL.
    IF gt_interfaccia IS INITIAL.
      SELECT DISTINCT zinterfaccia
       FROM ztb_qry_anag
        INTO TABLE @gt_interfaccia
      WHERE entity EQ @p_entity.
    ENDIF.

    READ TABLE gt_interfaccia TRANSPORTING NO FIELDS WITH KEY zinterfaccia = so_inter-low.
    IF sy-subrc NE 0.
      MESSAGE 'Interfaccia non presente nel dominio' TYPE 'I'.
      gv_check_controllo = 'X'.
      EXIT.
    ELSEIF so_inter-high IS NOT INITIAL.
      READ TABLE gt_interfaccia TRANSPORTING NO FIELDS WITH KEY zinterfaccia = so_inter-high.
      IF sy-subrc NE 0.
        MESSAGE 'Interfaccia non presente nel dominio' TYPE 'I'.
        gv_check_controllo = 'X'.
        EXIT.
      ENDIF.
    ENDIF.
  ENDIF.


  IF gt_passo IS INITIAL.
    SELECT DISTINCT ddtext
     FROM dd07t
      INTO TABLE gt_passo
       WHERE domname EQ 'ZDOM_PASSO_CU'
    AND ddlanguage EQ 'I'.

    READ TABLE gt_passo TRANSPORTING NO FIELDS WITH KEY ddtext = p_passo.
    IF sy-subrc NE 0.
      MESSAGE 'Passo non presente nel dominio' TYPE 'I'.
      gv_check_controllo = 'X'.
      EXIT.
    ENDIF.
  ELSE.
    READ TABLE gt_passo TRANSPORTING NO FIELDS WITH KEY ddtext = p_passo.
    IF sy-subrc NE 0.
      MESSAGE 'Passo non presente nel dominio' TYPE 'I'.
      gv_check_controllo = 'X'.
      EXIT.
    ENDIF.
  ENDIF.

  IF so_clust-low IS NOT INITIAL AND so_clust-high IS NOT INITIAL OR so_clust-low IS NOT INITIAL AND so_clust-high IS INITIAL OR so_clust-low IS INITIAL AND so_clust-high IS NOT INITIAL.
    IF gt_cluster IS INITIAL.
      SELECT DISTINCT ddtext
    FROM dd07t
     INTO TABLE gt_cluster
      WHERE domname EQ 'ZDOM_CLUSTER'
    AND ddlanguage EQ 'I'.

      READ TABLE gt_cluster TRANSPORTING NO FIELDS WITH KEY  ddtext = so_clust-low.
      IF sy-subrc NE 0.
        MESSAGE 'Cluster non presente nel dominio' TYPE 'I'.
        gv_check_controllo = 'X'.
        EXIT.
      ELSEIF so_clust-high IS NOT INITIAL.
        READ TABLE gt_cluster TRANSPORTING NO FIELDS WITH KEY ddtext = so_clust-high.
        IF sy-subrc NE 0.
          MESSAGE 'Cluster non presente nel dominio' TYPE 'I'.
          gv_check_controllo = 'X'.
          EXIT.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.


  IF gt_compagnia IS INITIAL.
    SELECT DISTINCT domvalue_l
     FROM dd07t
      INTO TABLE gt_compagnia
       WHERE domname EQ 'ZDOM_LEGAL_ENTITY'
    AND ( domvalue_l NE 'ISL' AND domvalue_l NE 'CRG' AND domvalue_l NE 'COM' ).

    READ TABLE gt_compagnia TRANSPORTING NO FIELDS WITH KEY domvalue_l = p_entity.
    IF sy-subrc NE 0.
      MESSAGE 'Compagnia non presente nel dominio' TYPE 'I'.
      gv_check_controllo = 'X'.
      EXIT.
    ENDIF.
  ELSE.
    READ TABLE gt_compagnia TRANSPORTING NO FIELDS WITH KEY domvalue_l = p_entity.
    IF sy-subrc NE 0.

      MESSAGE 'Compagnia non presente nel dominio' TYPE 'I'.
      gv_check_controllo = 'X'.
      EXIT.
    ENDIF.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form ON_VALUE_REQUEST_SO_CLUST
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM on_value_request_so_clust .

  SELECT DISTINCT ddtext
    FROM dd07t
     INTO TABLE gt_cluster
      WHERE domname EQ 'ZDOM_CLUSTER'
    AND ddlanguage EQ 'I'.

  IF sy-subrc EQ 0.
    DATA lt_return TYPE TABLE OF ddshretval.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
*       DDIC_STRUCTURE  = ' '
*       retfield        = 'domvalue_l'
        retfield        = 'ddtext'
*       PVALKEY         = ' '
        dynpprog        = sy-repid
        dynpnr          = '1000'
        dynprofield     = 'so_clust'
*       STEPL           = 0
*       WINDOW_TITLE    =
*       VALUE           = ' '
        value_org       = 'S'
*       MULTIPLE_CHOICE = ' '
*       DISPLAY         = ' '
*       CALLBACK_PROGRAM       = ' '
*       CALLBACK_FORM   = ' '
*       CALLBACK_METHOD =
*       MARK_TAB        =
*       IMPORTING
*       USER_RESET      =
      TABLES
        value_tab       = gt_cluster
*       FIELD_TAB       =
        return_tab      = lt_return
*       DYNPFLD_MAPPING =
      EXCEPTIONS
        parameter_error = 1
        no_values_found = 2
        OTHERS          = 3.
    .
*      IF sy-subrc <> 0.
**   Implement suitable error handling here
*      ENDIF.

    IF lt_return IS INITIAL.
      EXIT.
    ENDIF.
  ENDIF.

ENDFORM.