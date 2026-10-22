# ZCL_AFC_QUERY — Classe esecuzione query di controllo

## Scopo
Esegue query SQL di post-check configurate in tabella. Sostituisce il vecchio report `ZREP_CHECK_QUERY_L3` con un approccio general purpose.

## Metodi pubblici

| Metodo | Firma | Descrizione |
|---|---|---|
| `EXECUTE` | `IV_QUERY_ID`, `IV_ID_TRANSAZIONE`, `IV_ID_STEP` → `RS_RESULT` | Flusso completo: leggi SQL → risolvi parametri → sostituisci → esegui → scrivi esito |

## Flusso interno (EXECUTE)

1. Legge `ZAFC_STEP`, `ZAFC_TASK`, `ZAFC_STEP_CUST` tramite `ZCL_AFC_DB`
2. Legge definizione SQL da `ZAFC_QUERY_DEF` (`READ_SQL`)
3. Se `ZPROVIDER = 'SO10'` → legge SQL da testo SO10 (`READ_SQL_FROM_SO10`)
4. Carica parametri chiamando FM dinamica configurata in `ZFUNC_MAP` (`LOAD_DEFAULTS`)
5. Sostituisce placeholder `%%NOME%%` nel SQL (`SUBSTITUTE_PARAMS`)
6. Verifica che non ci siano placeholder residui non sostituiti (REGEX `%%[^%]+%%`)
7. Esegue SQL via ADBC (`EXEC_SQL`)
8. Determina esito: 0 righe = OK, >0 righe = KO, eccezione = ERROR (`DETERMINE_ESITO`)
9. Scrive risultato in `ZAFC_QUERYRESULT` (`WRITE_RESULT`)
10. Supporto multi-query: loop su tabella SQL, esce al primo KO

## Metodi privati

| Metodo | Descrizione |
|---|---|
| `READ_SQL` | SELECT SINGLE da `ZAFC_QUERY_DEF` |
| `READ_SQL_FROM_SO10` | Legge testo SO10, rimuove marcatori SAP, split su `$ENDOFQUERY$` |
| `LOAD_DEFAULTS` | Chiama FM dinamica (ZFUNC_MAP) → ritorna tabella `TT_PARAMS` |
| `SUBSTITUTE_PARAMS` | REPLACE ALL per ogni coppia nome/valore |
| `EXEC_SQL` | Esegue query ADBC, salva righe KO in `ZAFC_QUERY_ESITI` (max 10 colonne) |
| `DETERMINE_ESITO` | Logica: `success=false` → ERROR, `rows=0` → OK, `rows>0` → KO |
| `WRITE_RESULT` | MODIFY in `ZAFC_QUERYRESULT` |

## Tabelle coinvolte

| Tabella | Uso |
|---|---|
| `ZAFC_QUERY_DEF` | Definizione query (ZQUERY_ID, ZSQL_SCRIPT, ZPROVIDER, ZFUNC_MAP) |
| `ZAFC_QUERYRESULT` | Esito esecuzione (ZID_RUN, ZQUERY_ID, ZID_STEP, ZESITO, ZMESSAGE) |
| `ZAFC_QUERY_ESITI` | Righe KO (ZID_RUN, ZID_RECORD, CAMPO01-CAMPO10) |

## FM mapper (pattern ZFUNC_MAP)

I FM mapper hanno questa interfaccia standard:
```
IMPORTING: IS_STEP TYPE ZAFC_STEP
           IS_TASK TYPE ZAFC_TASK
           IS_CUST TYPE ZAFC_STEP_CUST
EXPORTING: TT_PARAMS TYPE TT_PARAMS   " tabella nome/valore
```

FM disponibili:
- `Z_AFC_QRY_CALLMONTH` — restituisce `%%CALMONTH%%` = `ZAFC_TASK-ZPERIODO`
- `Z_AFC_QRY_VSP` — restituisce `%%CALMONTH%%`, `%%ZFLOW_ID%%`, `%%ADSO%%` leggendo variante del programma e `ZTB_FLOW_DEF`

## Integrazione con ZCL_AFC_STEP

Viene chiamata da `ZCL_AFC_STEP=>POST_ACTIVITIES` quando `Z_STEP_STATUS_MODE = 'QRY'`:
```abap
DATA(ls_qry_res) = zcl_afc_query=>execute(
  iv_query_id       = me->as_afc_step_cust-z_step_post_check
  iv_id_transazione = me->as_afc_step-zid_transazione
  iv_id_step        = me->as_afc_step-zid_step
).
```
Esito: OK → COMPLETED, KO → COMP_ERR, ERROR → ONHOLD
