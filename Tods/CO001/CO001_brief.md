# CO-001 — Derivazione Area Funzionale da WBS Statistica
**Tod's S/4HANA | Versione AF: 1.0 | Autore: Pietro Gargano | Data: 12/10/2026**

---

## Obiettivo

Sostituire l'Area Funzionale derivata standard dal Centro di Costo con quella presente sulla WBS Marketing locale durante la contabilizzazione. Si applica solo alle WBS di tipo Marketing (PRPS-PRART = '07').

---

## Soluzione

**Tipo:** Financial Substitution (GGB1) — nessun BAdI, nessuna classe ABAP complessa.

| Parametro | Valore |
|---|---|
| Transazione | GGB1 |
| Area applicativa | FI — Contabilità |
| Callup Point | Posizione documento (Evento 2 = Line Item) |
| Sostituzione | ZCO001 — "CO-001 Wbs" |
| Step | 001 — "CO-001 FA from Marketing WBS" |
| Campo sostituito | BSEG-FKBER (Area Funzionale) |
| Metodo | Exit U237 |
| Form pool | Z_4SRGBS |

---

## Requisito (prerequisito GGB1)

La sostituzione si attiva solo se:

```
BSEG-KOSTL <> ' '    " Centro di Costo presente
AND BSEG-PROJK <> ' ' " WBS presente
```

Se il prerequisito non passa, l'exit non viene chiamata.

---

## Codice ABAP — FORM u237 in Z_4SRGBS

```abap
FORM u237 .
* CO-001: Substitute FA with Marketing WBS Functional Area
  SELECT SINGLE prart, func_area
    FROM prps
    INTO @DATA(ls_prps)
    WHERE pspnr = @bseg-projk.

  CHECK sy-subrc = 0.          " WBS found in PRPS
  CHECK ls_prps-prart = '07'.  " Marketing WBS only

  IF ls_prps-func_area IS INITIAL.
    MESSAGE 'Contabilizzazione non possibile - Functional Area nella WBE Mkt Locale non presente'
      TYPE 'E'.
  ENDIF.

  bseg-fkber = ls_prps-func_area.
ENDFORM.
```

---

## Logica

| Scenario | Comportamento |
|---|---|
| WBS non trovata in PRPS | Skip — nessuna sostituzione |
| PRPS-PRART ≠ '07' | Skip — non è WBS Marketing |
| PRART = '07' ma FUNC_AREA vuota | **Errore bloccante** — contabilizzazione bloccata |
| PRART = '07' e FUNC_AREA valorizzata | BSEG-FKBER = PRPS-FUNC_AREA |

---

## Tabelle coinvolte

| Tabella | Campo | Uso |
|---|---|---|
| BSEG | KOSTL | Centro di Costo (prerequisito) |
| BSEG | PROJK | WBS element interno (chiave per PRPS) |
| BSEG | FKBER | Area Funzionale — campo sostituito |
| PRPS | PRART | Tipo WBS — '07' = Marketing locale |
| PRPS | FUNC_AREA | Area Funzionale della WBS (valore sorgente) |
| CSKS | FUNC_AREA | Area Funzionale del CdC (viene sovrascritta) |

---

## TR

`ZH_PwC_Tods_CO001_GGB1_WBS_FA_20261026`

---

## Attivazione

Dopo aver salvato la sostituzione in GGB1 → attivare tramite **OBBH** (o menu GGB1 → Sostituzione → Trasporto).

---

## Test case

| Scenario | Atteso |
|---|---|
| CdC + WBS Marketing (PRART=07) + FUNC_AREA valorizzata | BSEG-FKBER = PRPS-FUNC_AREA |
| CdC + WBS non Marketing (PRART≠07) | Nessuna sostituzione |
| CdC + WBS Marketing + FUNC_AREA vuota | Errore bloccante |
| Solo CdC, nessuna WBS | Nessuna sostituzione |
| WBS presente, CdC assente | Nessuna sostituzione (prerequisito fallisce) |
