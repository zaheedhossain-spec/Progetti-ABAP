*&---------------------------------------------------------------------*
*& Report  ZICR_DATA_BALANCE
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*

REPORT  zicr_data_balance.

TYPE-POOLS slis .
TYPE-POOLS: icon.

TABLES: fbicrc001a,
fbicrc002t,
fbicrc003t,
bkpf,
zicrset.

CONSTANTS    rectype_unassigned      TYPE fb_icrc_rtype VALUE '1'.
CONSTANTS    rectype_assigned        TYPE fb_icrc_rtype VALUE '2'.

CONSTANTS lc_company_sel
  TYPE string
  VALUE 'rcomp IN s_rcomp AND rassc IN s_rassc'.
CONSTANTS lc_partner_sel
  TYPE string
  VALUE 'OR  rcomp IN s_rassc AND rassc IN s_rcomp'.

*                                                  "begin of n1606925
TYPES BEGIN OF ts_display.
        INCLUDE STRUCTURE zicr_s_data_balance_display_01.
TYPES:  partners       TYPE string,
      END OF ts_display.

TYPES tt_display       TYPE STANDARD TABLE OF ts_display.
*
DATA gt_display       TYPE tt_display.
DATA gs_display       TYPE ts_display.

DATA lt_ra_rtype      TYPE RANGE OF fb_icrc_rtype.
DATA ls_ra_rtype      LIKE LINE OF lt_ra_rtype.

DATA ld_where         TYPE string VALUE lc_company_sel.

DATA lt_dtab          TYPE TABLE OF zicr_s_data_balance.

DATA ls_dtab          TYPE zicr_s_data_balance.

DATA lt_dtab_coll     TYPE TABLE OF zicr_s_data_balance_display.

DATA ls_dtab_coll     TYPE zicr_s_data_balance_display.

DATA: l_rcomp TYPE bukrs.

DATA: lt_zfgl_valid_soc TYPE TABLE OF zfgl_valid_soc,
      ls_zfgl_valid_soc TYPE zfgl_valid_soc.

DATA: lv_system TYPE rfcdest.

DATA ls_layout        TYPE slis_layout_alv.
DATA ls_variant       TYPE disvariant.


DATA lt_fieldcat      TYPE slis_t_fieldcat_alv.
DATA ls_fieldcat      TYPE slis_fieldcat_alv.

FIELD-SYMBOLS <ls_dtab_fs> TYPE zicr_s_data_balance.

SELECTION-SCREEN: BEGIN OF BLOCK blk1 WITH FRAME TITLE text-001.
SELECT-OPTIONS:
      s_ryear FOR fbicrc001a-ryear NO-EXTENSION NO INTERVALS
                                   OBLIGATORY
                                   DEFAULT sy-datum,
      s_monat   FOR bkpf-monat  NO-EXTENSION NO INTERVALS
                                   OBLIGATORY
                                   DEFAULT  '1',
      s_monat2  FOR bkpf-monat  DEFAULT '1' NO-DISPLAY,
      s_rcomp FOR fbicrc001a-rcomp,
      s_racct FOR fbicrc001a-racct NO-DISPLAY,
      s_rassc FOR fbicrc001a-rassc.
SELECTION-SCREEN: END OF BLOCK blk1.

SELECTION-SCREEN: BEGIN OF BLOCK blk2 WITH FRAME TITLE text-002.
*PARAMETERS: pr_var LIKE disvariant-variant.
PARAMETERS: pr_r0 RADIOBUTTON GROUP rad1 DEFAULT 'X',
            pr_r1 RADIOBUTTON GROUP rad1,
            pr_r2 RADIOBUTTON GROUP rad1,
            pr_r3 RADIOBUTTON GROUP rad1.
SELECTION-SCREEN: END OF BLOCK blk2.




START-OF-SELECTION.

  REFRESH lt_zfgl_valid_soc.

  CLEAR lv_system.

  CASE sy-sysid.
    WHEN 'AFD'.
      lv_system = 'FSDCLNT100'.
    WHEN 'FIQ'.
      lv_system = 'FSQCLNT100'.
    WHEN 'FIP'.
      lv_system = 'FSPCLNT100'.
    WHEN OTHERS.
      lv_system = 'FSDCLNT100'.
  ENDCASE.

*  SELECT * INTO TABLE lt_zfgl_valid_soc
*    FROM zfgl_valid_soc WHERE sysid EQ 'FMS'.

  PERFORM rfc_load_zfgl_valid_soc TABLES lt_zfgl_valid_soc
                                  USING lv_system.


  IF lt_zfgl_valid_soc[] IS INITIAL.
    MESSAGE text-003 TYPE 'E'.
  ENDIF.


  ls_ra_rtype-sign   = 'I'. "fbicc_range-sign_incl'.
  ls_ra_rtype-option = 'EQ'. "fbicc_range-option_eq.


  ls_ra_rtype-low = rectype_unassigned.
  APPEND ls_ra_rtype TO lt_ra_rtype.
  ls_ra_rtype-low = rectype_assigned.
  APPEND ls_ra_rtype TO lt_ra_rtype.


  CONCATENATE ld_where lc_partner_sel
    INTO ld_where
    SEPARATED BY space.


* stato patrimoniale

  SELECT * FROM fbicrc001a
    INTO  CORRESPONDING FIELDS OF TABLE lt_dtab
    WHERE (ld_where)
    AND   racct IN s_racct
    AND   rldnr =  'I1' "gs_rproc_prop-rldnr
    AND   ryear IN  s_ryear
    AND   poper IN  s_monat
    AND   rvers =  '001 '"pa_rvers
    AND   rtype IN lt_ra_rtype.

* recupero conto da cliente o fornitore
  IF NOT lt_dtab[] IS INITIAL.

    LOOP AT lt_dtab ASSIGNING <ls_dtab_fs>.

      CLEAR l_rcomp.

      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_OUTPUT'
        EXPORTING
          input  = <ls_dtab_fs>-rcomp
        IMPORTING
          output = l_rcomp.

      IF NOT <ls_dtab_fs>-kunnr IS INITIAL AND
         <ls_dtab_fs>-kunnr EQ <ls_dtab_fs>-racct.
* check rbuks AFS / FMS
        READ TABLE lt_zfgl_valid_soc INTO ls_zfgl_valid_soc
        WITH KEY bukrs = l_rcomp.

        IF sy-subrc <> 0.

          SELECT SINGLE akont FROM knb1
            INTO <ls_dtab_fs>-racct
            WHERE kunnr = <ls_dtab_fs>-kunnr AND
                  bukrs = l_rcomp."<ls_dtab_fs>-rcomp.

        ELSE.
* select FMS
          PERFORM rfc_read_table USING lv_system 'AKONT' 'KNB1'
                                       'KUNNR' <ls_dtab_fs>-kunnr l_rcomp
                                 CHANGING <ls_dtab_fs>-racct.

        ENDIF.

      ENDIF.

      IF NOT <ls_dtab_fs>-lifnr IS INITIAL AND
        <ls_dtab_fs>-lifnr EQ <ls_dtab_fs>-racct.
* check rbuks AFS / FMS
        READ TABLE lt_zfgl_valid_soc INTO ls_zfgl_valid_soc
        WITH KEY bukrs = l_rcomp.

        IF sy-subrc <> 0.
          SELECT SINGLE akont FROM lfb1
             INTO <ls_dtab_fs>-racct
            WHERE lifnr = <ls_dtab_fs>-lifnr AND
                  bukrs = l_rcomp. "<ls_dtab_fs>-rcomp.
        ELSE.
* select FMS
          PERFORM rfc_read_table USING lv_system 'AKONT' 'LFB1'
                                       'LIFNR' <ls_dtab_fs>-lifnr l_rcomp
                                 CHANGING <ls_dtab_fs>-racct.

        ENDIF.

      ENDIF.

    ENDLOOP.

  ENDIF.


* conto economico
  MOVE s_monat[] TO s_monat2[].

  READ TABLE s_monat2 INDEX 1.

  IF s_monat2-low <> 01.

    s_monat2-option = 'BT'.
    s_monat2-high = s_monat2-low.
    s_monat2-low = 01.
    MODIFY s_monat2 INDEX 1.

  ENDIF.

  SELECT * FROM fbicrc002a
    APPENDING CORRESPONDING FIELDS OF TABLE lt_dtab
    WHERE (ld_where)
    AND   racct IN s_racct
    AND   rldnr =  'I2' "gs_rproc_prop-rldnr
    AND   ryear IN  s_ryear
    AND   poper IN  s_monat2
*    AND   budat IN so_pdate
    AND   rtype IN lt_ra_rtype.



*  CLEAR ls_dtab.
*  LOOP AT lt_dtab INTO ls_dtab.
*
** recupero conto cliente o fornitore (lfb1, knb1)
*
** yfglt012 + COLLECT
*
** fagl_011zc
** ZFEC_RIC_CE + yfglt005  = conto ereport
** tf100
** tf101
*
*  ENDLOOP.

* yfglt012: unificazione conti.
  DATA:  ls_yfglt012 TYPE yfglt012.
  DATA:  offset TYPE int4.
  DATA:  l_racct TYPE racct.

  CLEAR ls_dtab.
  LOOP AT lt_dtab INTO ls_dtab.

    CLEAR ls_yfglt012.
    CLEAR offset.
    CLEAR l_racct.


    SELECT SINGLE * FROM yfglt012
      INTO CORRESPONDING FIELDS OF ls_yfglt012
    WHERE "versn = 'IAS2' AND
          zkont_da LE ls_dtab-racct AND
          zkont_a GE ls_dtab-racct .

    IF sy-subrc EQ 0.

      MOVE ls_dtab-racct TO l_racct.

*      offset = ls_yfglt012-zchtoe - 1.
      offset = ls_yfglt012-zchtoe.

*      it_zfec_dati-rzzacct+offset(1) = ls_yfglt012-zchpre.

      CONCATENATE ls_yfglt012-zchpre
                  l_racct+offset
                  ls_yfglt012-zchsuf
      INTO
                  l_racct.

      MOVE l_racct TO ls_dtab-rzzacct.

*      COLLECT ls_dtab INTO lt_dtab_coll.


    ENDIF.

    CLEAR ls_dtab_coll.
    MOVE-CORRESPONDING ls_dtab TO ls_dtab_coll.

* rproc patrimoniale/economico
    IF ls_dtab-rldnr = 'I1'.
      ls_dtab_coll-rproc = '001'.
    ELSE.
      ls_dtab_coll-rproc = '002'.
    ENDIF.

* descrizione conto uni.
    SELECT SINGLE txt20 FROM skat INTO ls_dtab_coll-txt20
     WHERE ( spras = sy-langu OR spras = 'I' ) AND
             ktopl = 'BEGR'  AND
             saknr =  ls_dtab_coll-racct.
    ls_dtab_coll-poper = s_monat-low.
    COLLECT ls_dtab_coll INTO lt_dtab_coll.

  ENDLOOP.


  DATA: l_setid TYPE fb_rc_setid.
  DATA: index LIKE sy-tabix.

  CLEAR ls_dtab_coll.
  LOOP AT lt_dtab_coll INTO ls_dtab_coll.

    index = sy-tabix.

    SELECT SINGLE setid INTO l_setid
      FROM fbrc0095
      WHERE low = ls_dtab_coll-racct AND
      ( setid <> '5000' OR setid <> '12000').

    IF sy-subrc EQ 0.

      SELECT SINGLE setid txt_l
        INTO (ls_dtab_coll-setid , ls_dtab_coll-txt_l)
        FROM fbrc0090t
        WHERE setid EQ l_setid AND
        ( langu EQ sy-langu OR langu EQ 'I' ).

      MODIFY lt_dtab_coll FROM ls_dtab_coll INDEX index.

    ENDIF.

  ENDLOOP.



  DATA: ls_fagl_011zc TYPE fagl_011zc.
  DATA: l_where TYPE string.
  DATA: l_index LIKE sy-tabix.

  CLEAR ls_dtab_coll.
  LOOP AT lt_dtab_coll INTO ls_dtab_coll.

    l_index = sy-tabix.

* contro dare/avere
    IF ls_dtab_coll-tsl > 0.
      CONCATENATE 'XSOLL' '= ''X''' INTO l_where SEPARATED BY space.
*      XSOLL = 'X'.
    ELSE.
*      XVERD = 'X'.
      CONCATENATE 'XHABN' '= ''X''' INTO l_where SEPARATED BY space.
    ENDIF.

    SELECT SINGLE * FROM fagl_011zc INTO ls_fagl_011zc WHERE
    versn = 'BPC1' AND
    vonkt = ls_dtab_coll-racct AND
    (l_where).

    IF sy-subrc = 0.

      ls_dtab_coll-item = ls_fagl_011zc-ergsl.
      MODIFY lt_dtab_coll FROM ls_dtab_coll INDEX l_index.

    ENDIF.

  ENDLOOP.


********************
* riclassifica
  DATA: it_zfec_ric_ce TYPE TABLE OF zfec_ric_ce,
        ht_zfec_ric_ce TYPE HASHED TABLE OF zfec_ric_ce
        WITH UNIQUE KEY zrzzacct zsetcu zkostl zsetcdc,
        et_zfec_ric_ce TYPE TABLE OF zfec_ric_ce.


**&---------------------------------------------------------------------
*
**&      Form  CHECK_ZFEC_RIC_CE
**&---------------------------------------------------------------------
*
*
*FORM check_zfec_ric_ce .
*
*  REFRESH: it_zfec_ric_ce, et_zfec_ric_ce.
*
  IF it_zfec_ric_ce[] IS  INITIAL.

    CALL FUNCTION 'ZFEC_SET_LIST'
      TABLES
*   I_TZFEC_RIC_CE       =
        o_tzfec_ric_ce       = it_zfec_ric_ce
        e_tzfec_ric_ce       = et_zfec_ric_ce
              .

    IF NOT et_zfec_ric_ce[] IS INITIAL.

*      MESSAGE i000(zutil) WITH
*      'Errore duplicazione in tabella riclassifica ce/cdv.'.

*    MESSAGE 'Duplicazione in tabella riclassifica ce/cdv.' TYPE 'I'.

      MESSAGE i007(zfec).
      STOP.

    ELSE.
      MOVE it_zfec_ric_ce[] TO ht_zfec_ric_ce[].
    ENDIF.

  ENDIF.
*ENDFORM.                    " CHECK_ZFEC_RIC_CE


  DATA: is_zfec_ric_ce TYPE zfec_ric_ce.


  DATA: l_item_r_input TYPE fc_item.
  DATA: l_item_r_output TYPE fc_item.

  CLEAR ls_dtab_coll.
  LOOP AT lt_dtab_coll INTO ls_dtab_coll.

    CLEAR is_zfec_ric_ce.

    l_index = sy-tabix.

    READ TABLE ht_zfec_ric_ce INTO is_zfec_ric_ce WITH KEY
               zrzzacct = ls_dtab_coll-rzzacct
               zsetcu = ''
               zkostl = ls_dtab_coll-kostl
               zsetcdc = ''
               .
    IF sy-subrc = 0.

      MOVE is_zfec_ric_ce-zitem TO ls_dtab_coll-item.

      REPLACE '000000' IN ls_dtab_coll-item WITH ''.

      MODIFY lt_dtab_coll INDEX l_index FROM ls_dtab_coll
        TRANSPORTING item.
    ENDIF.

    IF NOT ls_dtab_coll-rassc IS INITIAL.

      CLEAR: l_item_r_input, l_item_r_output.

      CALL FUNCTION 'CONVERSION_EXIT_BFIMC_INPUT'
        EXPORTING
          input  = ls_dtab_coll-item
        IMPORTING
          output = l_item_r_input.

      SELECT SINGLE conto_ricla FROM yfglt005
        INTO l_item_r_output
        WHERE conto_origi = l_item_r_input.

      IF sy-subrc = 0.

        MOVE l_item_r_output TO ls_dtab_coll-item.
        REPLACE '000000' IN ls_dtab_coll-item WITH ''.

        MODIFY lt_dtab_coll INDEX l_index FROM ls_dtab_coll
          TRANSPORTING item.

      ENDIF.


    ENDIF.


  ENDLOOP.




*FORM tf100_ituse .

  DATA: l_item_r TYPE fc_item.
  DATA: l_it_use TYPE fc_ituse.
  DATA: l_sign TYPE fc_sign.



  CLEAR ls_dtab_coll.
  LOOP AT lt_dtab_coll INTO ls_dtab_coll.

    CLEAR l_item_r.

    l_index = sy-tabix.

    CALL FUNCTION 'CONVERSION_EXIT_BFIMC_INPUT'
      EXPORTING
        input  = ls_dtab_coll-item
      IMPORTING
        output = l_item_r.

    IF NOT ls_dtab_coll-item IS INITIAL.

      CLEAR: l_it_use, l_sign.

      SELECT SINGLE ituse sign FROM tf100
        INTO (ls_dtab_coll-ituse , ls_dtab_coll-sign)
        WHERE itclg = 'Z1' AND item = l_item_r.

      IF sy-subrc = 0.


        MODIFY lt_dtab_coll INDEX l_index FROM ls_dtab_coll
          TRANSPORTING ituse sign.


      ENDIF.

*      SELECT SINGLE txtmi FROM tf101
*        INTO ls_dtab_coll-sgtxt
*        WHERE ( langu = sy-langu OR langu = 'I') AND
*                itclg = 'Z1' AND
*                item = l_item_r.
* u7u6 16.09.2014 progetto bap

* 22.01.2015 IC 314401
      IF ls_dtab_coll-item(4) <> '3333'.
        SELECT SINGLE txt45 FROM fagl_011qt
                INTO ls_dtab_coll-sgtxt
                WHERE versn = 'BPC1' AND
                      ( spras = sy-langu OR spras = 'I') AND
                      ergsl = ls_dtab_coll-item AND
                      txtyp  = 'K' AND
                      zeile = '1'.
        IF sy-subrc = 0.
          MODIFY lt_dtab_coll INDEX l_index FROM ls_dtab_coll
            TRANSPORTING sgtxt.
        ENDIF.
      ENDIF.

    ENDIF.

  ENDLOOP.

*ENDFORM.                    " TF100_ITUSE


* stato di elaborazione
  TYPES BEGIN OF ts_status_work.
  TYPES   rproc          TYPE fb_rc_rproc.
  TYPES   fname          TYPE fieldname.
  TYPES   status         TYPE fb_rc_status.
  TYPES   text           TYPE icrcstatus_icon.
  TYPES END OF ts_status_work.
  TYPES tth_status_work  TYPE HASHED TABLE OF ts_status_work
                         WITH UNIQUE KEY rproc fname status.

  DATA lth_status       TYPE HASHED TABLE OF fbrc0070c
                        WITH UNIQUE KEY rproc fname status.
  DATA ls_status        TYPE fbrc0070c.
  DATA lth_status_text  TYPE HASHED TABLE OF fbrc0070t
                        WITH UNIQUE KEY rproc fname status.
  DATA ls_status_text   TYPE fbrc0070t.
  DATA lth_status_work  TYPE tth_status_work.
  DATA ls_status_work   TYPE ts_status_work.

* Get defined status values and texts
  SELECT  *
    FROM  fbrc0070c
    INTO  TABLE lth_status
    WHERE ( rproc = '001' OR rproc = '002')
    AND   fname = 'PSTAT' .

  SELECT  *
    FROM  fbrc0070t
    INTO  TABLE lth_status_text
    WHERE ( rproc = '001' OR rproc = '002')
     AND   fname = 'PSTAT'
    AND   langu = sy-langu.

* Combine status values, icons, and texts
  LOOP AT lth_status INTO  ls_status.
    READ TABLE lth_status_text
      INTO ls_status_text
      WITH TABLE KEY
        rproc  = ls_status-rproc
        fname  = ls_status-fname
        status = ls_status-status.
    IF sy-subrc <> 0.
      ls_status_text-txt_l = 'No text available'(001).
    ENDIF.
    ls_status_work-rproc  = ls_status-rproc.
    ls_status_work-fname  = ls_status-fname.
    ls_status_work-status = ls_status-status.
    CALL FUNCTION 'ICON_CREATE'
      EXPORTING
        name       = ls_status-icon
        text       = ls_status_text-txt_l
        add_stdinf = space
      IMPORTING
        RESULT     = ls_status_work-text
      EXCEPTIONS
        OTHERS     = 1.
    IF sy-subrc <> 0.
      ls_status_work-text = ls_status_text-txt_l.
    ENDIF.
    INSERT ls_status_work
      INTO TABLE lth_status_work.
  ENDLOOP.

  CLEAR ls_dtab_coll.
  LOOP AT lt_dtab_coll INTO ls_dtab_coll.

    l_index = sy-tabix.

    IF ls_dtab_coll-pstat <> 0.

      CLEAR ls_status_work.
      READ TABLE  lth_status_work
        INTO ls_status_work
        WITH TABLE KEY
          rproc  = ls_dtab_coll-rproc
          fname  = 'PSTAT'
          status = ls_dtab_coll-pstat.
      IF sy-subrc <> 0.
        ls_status_work-fname  = 'PSTAT'.
        ls_status_work-status = ls_dtab_coll-pstat.
        CALL FUNCTION 'ICON_CREATE'
          EXPORTING
            name       = icon_dummy
            text       = 'No icon or text maintained'(002)
            add_stdinf = space
          IMPORTING
            RESULT     = ls_status_work-text
          EXCEPTIONS
            OTHERS     = 1.
        IF sy-subrc <> 0.
          ls_status_work-text = 'Nessuna icona o nessun testo aggiornati'.
        ENDIF.
        INSERT ls_status_work
          INTO TABLE  lth_status_work.
      ENDIF.
      ls_dtab_coll-icon_pstat = ls_status_work-text.

      MODIFY lt_dtab_coll INDEX l_index FROM ls_dtab_coll
        TRANSPORTING icon_pstat.


    ENDIF.

  ENDLOOP.
* stato di elaborazione



  CLEAR ls_dtab_coll.
  LOOP AT lt_dtab_coll INTO ls_dtab_coll.

    CLEAR gs_display.

    MOVE-CORRESPONDING ls_dtab_coll TO gs_display.

    IF ls_dtab_coll-rcomp < ls_dtab_coll-rassc.
      CONCATENATE
        ls_dtab_coll-rcomp '/'
        ls_dtab_coll-rassc
        INTO gs_display-partners.
    ELSE.
      CONCATENATE
        ls_dtab_coll-rassc '/'
        ls_dtab_coll-rcomp
        INTO gs_display-partners.
    ENDIF.


*    APPEND gs_display TO gt_display.
    IF pr_r0 IS INITIAL.
      CLEAR : gs_display-pstat , gs_display-icon_pstat.
      IF pr_r1 IS INITIAL.
        CLEAR: gs_display-racct , gs_display-txt20 .
        IF pr_r2 IS INITIAL.
          CLEAR: gs_display-item , gs_display-sgtxt .
        ENDIF.
      ENDIF.
    ENDIF.

    CLEAR gs_display-rtype.


    IF ls_dtab_coll-ituse EQ 'A' OR
      ls_dtab_coll-ituse EQ 'B'.
      gs_display-zituse = 'BS'.
    ELSEIF ls_dtab_coll-ituse EQ 'C'.
      gs_display-zituse = 'PL'.
    ENDIF.

    COLLECT gs_display INTO gt_display.


  ENDLOOP.
*Inizio modifiche Gabriele Giovannangeli 03/09/2026
  FIELD-SYMBOLS <fs_display> LIKE LINE OF gt_display.

  LOOP AT gt_display ASSIGNING <fs_display>.
    IF <fs_display>-dmbe2 IS INITIAL
       AND <fs_display>-hwaer = 'EUR'.

      <fs_display>-dmbe2 = <fs_display>-dmbtr.

    ENDIF.
  ENDLOOP.
*Fine modifiche Gabriele Giovannangeli 03/09/2026

  ls_layout-colwidth_optimize = 'X'.
  ls_variant-report           = sy-repid.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name = 'ZICR_S_DATA_BALANCE_DISPLAY_01'
    CHANGING
      ct_fieldcat      = lt_fieldcat."fbicc_tabname-rproc_001_sitem_disp


  DATA: ld_tabix TYPE i.
  DATA: ls_fieldcat_orig TYPE slis_fieldcat_alv.

  CLEAR ls_fieldcat_orig.
  READ TABLE lt_fieldcat
    INTO ls_fieldcat_orig
    WITH KEY
      fieldname = 'PSTAT'.
  IF sy-subrc = 0.
    READ TABLE lt_fieldcat
      INTO ls_fieldcat
      WITH KEY
        fieldname = 'ICON_PSTAT'.
    IF sy-subrc = 0.
      ld_tabix = sy-tabix.
      ls_fieldcat-seltext_l    = ls_fieldcat_orig-seltext_l.
      ls_fieldcat-seltext_m    = ls_fieldcat_orig-seltext_m.
      ls_fieldcat-seltext_s    = ls_fieldcat_orig-seltext_s.
      ls_fieldcat-reptext_ddic = ls_fieldcat_orig-reptext_ddic.
      MODIFY lt_fieldcat
        FROM ls_fieldcat
        INDEX ld_tabix.
    ENDIF.
  ENDIF.

  DELETE lt_fieldcat WHERE fieldname = 'RTYPE' OR
                           fieldname = 'PSTAT'.

  IF pr_r0 IS INITIAL.
    DELETE lt_fieldcat WHERE fieldname = 'PSTAT' OR
                             fieldname = 'ICON_PSTAT'.
    IF pr_r1 IS INITIAL.
      DELETE lt_fieldcat WHERE fieldname = 'RACCT' OR
                               fieldname = 'TXT20'.
      IF pr_r2 IS INITIAL.
        DELETE lt_fieldcat WHERE fieldname = 'ITEM' OR
                                 fieldname = 'SGTXT'.
      ENDIF.
    ENDIF.
  ENDIF.


  CLEAR ls_fieldcat.
  LOOP AT lt_fieldcat INTO ls_fieldcat.

    CASE ls_fieldcat-fieldname.

      WHEN 'RYEAR'.
        ls_fieldcat-col_pos = 6."3.
        ls_fieldcat-no_out = 'X'.
      WHEN 'RTCUR'.
        ls_fieldcat-col_pos = 15."12.
      WHEN 'POPER'.
        ls_fieldcat-col_pos = 7."4.
        ls_fieldcat-no_out = 'X'.
      WHEN 'RCOMP'.
        ls_fieldcat-col_pos = 8."5.
      WHEN 'RACCT'.
        ls_fieldcat-col_pos = 12.                           "10."7.
      WHEN 'RASSC'.
        ls_fieldcat-col_pos = 9."6.
      WHEN 'TXT20'.
        ls_fieldcat-col_pos = 13.                           "11."8.
      WHEN 'RTYPE'.
        CLEAR ls_fieldcat-ref_tabname.
        ls_fieldcat-no_out = 'X'.
      WHEN 'PSTAT'.
        CLEAR ls_fieldcat-ref_tabname.
        ls_fieldcat-no_out = 'X'.
      WHEN 'ICON_PSTAT'.
        ls_fieldcat-col_pos = 20.
      WHEN 'TSL'.
        ls_fieldcat-col_pos = 14."11.
      WHEN 'SGTXT'.
        ls_fieldcat-col_pos = 11.                           "13."10.
      WHEN 'DMBE2'.
        ls_fieldcat-col_pos = 18."15.
      WHEN 'DMBTR'.
        ls_fieldcat-col_pos = 16."13.
      WHEN 'HWAE2'.
        ls_fieldcat-col_pos = 19."16.
      WHEN 'HWAER'.
        ls_fieldcat-col_pos = 17."14.
      WHEN 'ITEM'.
        ls_fieldcat-col_pos = 10.                           "12."9.
        CLEAR ls_fieldcat-ref_tabname.
        ls_fieldcat-lzero = 'X'.
      WHEN 'SIGN'.
        ls_fieldcat-col_pos = 3."17.
      WHEN 'ZITUSE'.
        ls_fieldcat-col_pos = 2.
      WHEN 'SETID'.
        ls_fieldcat-col_pos = 4."18.
      WHEN 'TXT_L'.
        ls_fieldcat-col_pos = 5."19.

      WHEN OTHERS.



    ENDCASE.

    MODIFY lt_fieldcat FROM ls_fieldcat.

  ENDLOOP.


  CLEAR ls_fieldcat.
  ls_fieldcat-col_pos = 1.
  ls_fieldcat-fieldname = 'PARTNERS'.
  ls_fieldcat-seltext_s      = ls_fieldcat-seltext_m
  = ls_fieldcat-reptext_ddic = ls_fieldcat-seltext_l
  = 'Business Relationship'(003).
  APPEND ls_fieldcat TO lt_fieldcat.


  SORT gt_display ASCENDING BY partners zituse rcomp.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
EXPORTING
*      i_structure_name = fbicc_tabname-rproc_001_sitem_disp
  is_layout        = ls_layout
  i_save           = 'A'
  is_variant       = ls_variant
  it_fieldcat      = lt_fieldcat
TABLES
*     t_outtab         = lt_dtab.                           "n1606925
  t_outtab         = gt_display.
*&---------------------------------------------------------------------*
*&      Form  RFC_READ_TABLE
*&---------------------------------------------------------------------*

FORM rfc_read_table  USING    p_system
                              p_field_sel
                              p_table
                              p_field_key
                              p_value_key
                              p_rcomp
                     CHANGING p_racct.

  DATA: lt_options TYPE TABLE OF rfc_db_opt,
        lt_fields TYPE TABLE OF rfc_db_fld,
        lt_data2 TYPE TABLE OF tab512.

  DATA: ls_options TYPE rfc_db_opt,
        ls_fields TYPE rfc_db_fld,
        ls_data2 TYPE tab512.

  REFRESH: lt_options, lt_fields, lt_data2.
  CLEAR:   ls_options, ls_fields, ls_data2.

  CLEAR p_racct.

  ls_fields-fieldname = p_field_sel. "'AKONT'.
  APPEND ls_fields TO lt_fields.

  CONCATENATE p_field_key ' = ' '''' p_value_key '''' INTO ls_options.
  APPEND ls_options TO lt_options.
  CONCATENATE ' AND BUKRS = ' '''' p_rcomp '''' INTO ls_options.
  APPEND ls_options TO lt_options.


  CALL FUNCTION 'RFC_READ_TABLE' DESTINATION p_system
    EXPORTING
      query_table                = p_table
*     DELIMITER                  = ' '
*     NO_DATA                    = ' '
*     ROWSKIPS                   = 0
*     ROWCOUNT                   = 0
    TABLES
      OPTIONS                    = lt_options
      fields                     = lt_fields
      data                       = lt_data2
   EXCEPTIONS
     table_not_available        = 1
     table_without_data         = 2
     option_not_valid           = 3
     field_not_valid            = 4
     not_authorized             = 5
     data_buffer_exceeded       = 6
     OTHERS                     = 7
            .
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ELSE.
    LOOP AT lt_data2 INTO ls_data2.
      CLEAR p_racct.
      MOVE ls_data2-wa(10) TO p_racct.
    ENDLOOP.
  ENDIF.


ENDFORM.                    " RFC_READ_TABLE
*&---------------------------------------------------------------------*
*&      Form  RFC_LOAD_ZFGL_VALID_SOC
*&---------------------------------------------------------------------*

FORM rfc_load_zfgl_valid_soc  TABLES   pt_zfgl_valid_soc STRUCTURE zfgl_valid_soc
                              USING    p_system.

  DATA: lt_options TYPE TABLE OF rfc_db_opt,
        lt_fields TYPE TABLE OF rfc_db_fld,
        lt_data TYPE TABLE OF tab512.

  DATA: ls_options TYPE rfc_db_opt,
        ls_fields TYPE rfc_db_fld,
        ls_data TYPE tab512.

  DATA: ps_zfgl_valid_soc TYPE zfgl_valid_soc.
  DATA: l_system TYPE sysysid VALUE 'FMS'.

  REFRESH: lt_options, lt_fields, lt_data.
  CLEAR:   ls_options, ls_fields, ls_data.

  REFRESH pt_zfgl_valid_soc.

  ls_fields-fieldname = 'BUKRS'.
  APPEND ls_fields TO lt_fields.

  CONCATENATE  ' DATEFROM <= ' '''' sy-datum
               '''' ' AND DATETO >= ' '''' sy-datum '''' INTO ls_options.
  APPEND ls_options TO lt_options.
  CONCATENATE ' AND SYSID = ' '''' l_system  '''' INTO ls_options.
  APPEND ls_options TO lt_options.

  CALL FUNCTION 'RFC_READ_TABLE' DESTINATION p_system
    EXPORTING
      query_table                = 'ZFGL_VALID_SOC'
*     DELIMITER                  = ' '
*     NO_DATA                    = ' '
*     ROWSKIPS                   = 0
*     ROWCOUNT                   = 0
    TABLES
      OPTIONS                    = lt_options
      fields                     = lt_fields
      data                       = lt_data
   EXCEPTIONS
     table_not_available        = 1
     table_without_data         = 2
     option_not_valid           = 3
     field_not_valid            = 4
     not_authorized             = 5
     data_buffer_exceeded       = 6
     OTHERS                     = 7
            .
  IF sy-subrc <> 0.
*    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
*            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    LOOP AT lt_data INTO ls_data.
      MOVE ls_data-wa(4) TO ps_zfgl_valid_soc-bukrs.
      APPEND ps_zfgl_valid_soc TO pt_zfgl_valid_soc.
    ENDLOOP.
  ENDIF.


ENDFORM.                    " RFC_LOAD_ZFGL_VALID_SOC