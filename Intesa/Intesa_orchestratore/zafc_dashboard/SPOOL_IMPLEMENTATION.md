# ZAFC_DASHBOARD — Implementazione colonna Spool

**Data**: 2026-10-13  
**Stato**: COMPLETATO — funzionante

---

## Obiettivo

Aggiungere colonna `SPOOL` nella dashboard con icona stampante quando è presente uno spool per il job dello step. Click sull'icona apre popup ALV con contenuto spool.

---

## Soluzione implementata — Popup ALV con contenuto spool

### `handle_hotspot_click` — `WHEN 'SPOOL'`

```abap
WHEN 'SPOOL'.
  IF ls_data-spool IS NOT INITIAL.

    SELECT SINGLE listident
      FROM tbtcp
      INTO @DATA(lv_spoolid)
      WHERE jobname  = @ls_data-zjobname
        AND jobcount = @ls_data-zjobcount
        AND listident <> @space.

    IF sy-subrc = 0.
      TYPES: BEGIN OF ty_spool_line,
               line TYPE char255,
             END OF ty_spool_line.

      DATA lt_raw    TYPE TABLE OF char255.
      DATA lt_buffer TYPE TABLE OF ty_spool_line.

      c_alv1->set_visible( abap_false ).

      CALL FUNCTION 'RSPO_RETURN_ABAP_SPOOLJOB'
        EXPORTING
          rqident = CONV tsp01-rqident( lv_spoolid )
        TABLES
          buffer  = lt_raw
        EXCEPTIONS
          OTHERS  = 8.

      LOOP AT lt_raw INTO DATA(lv_line).
        APPEND VALUE ty_spool_line( line = lv_line ) TO lt_buffer.
      ENDLOOP.

      gt_fcat_spool = VALUE slis_t_fieldcat_alv(
        ( fieldname = 'LINE' col_pos = 1 outputlen = 150 seltext_l = 'Spool Output' )
      ).

      lv_start_col = ( sy-scols - lv_width ) / 2.
      lv_start_row = ( sy-srows - lv_height ) / 2 - 5.
      lv_end_col   = lv_start_col + lv_width.
      lv_end_row   = lv_start_row + lv_height.

      CALL FUNCTION 'REUSE_ALV_POPUP_TO_SELECT'
        EXPORTING
          i_title               = 'Messaggi di spool'
          i_tabname             = 'LT_BUFFER'
          it_fieldcat           = gt_fcat_spool
          i_callback_program    = sy-repid
          i_zebra               = 'X'
          i_selection           = ' '
          i_screen_start_column = lv_start_col
          i_screen_start_line   = lv_start_row
          i_screen_end_column   = lv_end_col
          i_screen_end_line     = lv_end_row
        TABLES
          t_outtab              = lt_buffer.

      c_alv1->set_visible( abap_true ).
    ENDIF.
  ENDIF.
```

---

## Variabili globali necessarie (TOP)

```abap
DATA gt_fcat_spool TYPE slis_t_fieldcat_alv.
DATA gv_show_spoolid TYPE tsp01-rqident.   " usato se si sceglie approccio RSPO_DISPLAY
```

---

## Modifiche già presenti nei file locali

### `zafc_dashboard_top`
- `gt_fcat_spool TYPE slis_t_fieldcat_alv`
- `gv_show_spoolid TYPE tsp01-rqident`
- Struttura `ZAFC_DASHBOARD` (SE11) con campo `SPOOL TYPE ICON_D`

### `zafc_dashboard_form`
- `PERFORM determine_spool.` in `fetch_data`
- `WHEN 'SPOOL'` nel fieldcat (hotspot + icon)
- `FORM determine_spool` — popola icona stampante

### `zafc_dashboard_class`
- `WHEN 'SPOOL'` nel `handle_hotspot_click` — popup ALV

---

## Come si ricava il spool ID dal job

```abap
SELECT SINGLE listident
  FROM tbtcp
  INTO @DATA(lv_spoolid)
  WHERE jobname  = @lv_jobname
    AND jobcount = @lv_jobcount
    AND listident <> @space.
```

`TBTCP` = job steps table, campo `listident` = spool request ID.
**Non usare `TSP01`** — non ha `jobname`/`jobcount`.

---

## FM disponibili per lo spool

| FM | Cosa fa | Usato |
|---|---|---|
| `RSPO_RETURN_ABAP_SPOOLJOB` | Legge contenuto in `TABLE OF char255` (testo ASCII) | **SI** |
| `RSPO_DISPLAY_ABAP_SPOOLJOB` | Apre viewer spool standard SAP | No (alternativa) |

---

## Note tecniche — problemi risolti

- **`MOVE_CAST_ERROR`**: `REUSE_ALV_POPUP_TO_SELECT` non accetta `TABLE OF char255` flat — serve struttura con campo nominato (`ty_spool_line`)
- **`tsp01-rqident`** è `NUMC 10` — `ALPHA = IN` non funziona sui NUMC, usare `CONV tsp01-rqident( lv_spoolid )`
- **`CONV #( lv_spoolid )`** senza tipo esplicito dà errore: *No type can be derived from the context*
- **Popup "Posizionare il cursore"**: aggiungere `i_selection = ' '` per disabilitare la selezione riga
- **Buffer a due step**: leggere in `lt_raw` (char255), poi copiare in `lt_buffer` (ty_spool_line) per compatibilità ALV

---

## Approccio alternativo — Viewer SAP diretto

Se in futuro preferisci il viewer standard (senza popup ALV):

```abap
WHEN 'SPOOL'.
  IF ls_data-spool IS NOT INITIAL.
    SELECT SINGLE listident FROM tbtcp
      INTO @DATA(lv_spoolid)
      WHERE jobname = @ls_data-zjobname AND jobcount = @ls_data-zjobcount AND listident <> @space.
    IF sy-subrc = 0.
      c_alv1->set_visible( abap_false ).
      CALL FUNCTION 'RSPO_DISPLAY_ABAP_SPOOLJOB'
        EXPORTING rqident = CONV tsp01-rqident( lv_spoolid )
        EXCEPTIONS OTHERS = 8.
      c_alv1->set_visible( abap_true ).
    ENDIF.
  ENDIF.
```
