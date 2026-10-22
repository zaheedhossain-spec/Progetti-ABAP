# Tabelle per ZCL_AFC_QUERY

## ZAFC_QUERY_DEF — Definizione query

| Campo | Tipo | Key | Descrizione |
|-------|------|-----|-------------|
| MANDT | MANDT | X | Mandante |
| ZQUERY_ID | CHAR30 | X | Nome query (es. Z_QRY_CHECK_FILE_VSP_PRE) |
| ZSQL_SCRIPT | STRING | | SQL con %%PLACEHOLDER%% |

---

## ZAFC_QUERY_MAP — Mapping placeholder

| Campo | Tipo | Key | Descrizione |
|-------|------|-----|-------------|
| MANDT | MANDT | X | Mandante |
| ZQUERY_ID | CHAR30 | X | FK query (o '*' = globale) |
| ZPARAM_NAME | CHAR30 | X | Nome placeholder (es. CALMONTH) |
| ZPARAM_VALUE | CHAR255 | | Valore default |

---

## ZAFC_QUERY_RESULT — Esiti esecuzioni

| Campo | Tipo | Key | Descrizione |
|-------|------|-----|-------------|
| MANDT | MANDT | X | Mandante |
| ZID_RUN | RAW16 | X | UUID esecuzione |
| ZQUERY_ID | CHAR30 | | Query eseguita |
| ZID_STEP | ZAFC_DE_STEPID | | Step orchestratore (opzionale) |
| ZTIMESTAMP | CHAR14 | | Timestamp (YYYYMMDDHHMMSS) |
| ZESITO | CHAR10 | | OK / KO / ERROR / RUNNING |
| ZMESSAGE | STRING | | Messaggio errore |

---

## ZAFC_QUERY_ESITI — Dettaglio righe KO

| Campo | Tipo | Key | Descrizione |
|-------|------|-----|-------------|
| MANDT | MANDT | X | Mandante |
| ZID_RUN | RAW16 | X | FK → ZAFC_QUERY_RESULT |
| ZID_RECORD | NUMC5 | X | Numero riga progressivo |
| CAMPO01 | CHAR255 | | Valore colonna 1 |
| CAMPO02 | CHAR255 | | Valore colonna 2 |
| CAMPO03 | CHAR255 | | Valore colonna 3 |
| CAMPO04 | CHAR255 | | Valore colonna 4 |
| CAMPO05 | CHAR255 | | Valore colonna 5 |
| CAMPO06 | CHAR255 | | Valore colonna 6 |
| CAMPO07 | CHAR255 | | Valore colonna 7 |
| CAMPO08 | CHAR255 | | Valore colonna 8 |
| CAMPO09 | CHAR255 | | Valore colonna 9 |
| CAMPO10 | CHAR255 | | Valore colonna 10 |

---

## Modifica a ZAFC_STEP_CUST — Nuovo campo

| Campo | Tipo | Descrizione |
|-------|------|-------------|
| Z_STEP_STATUS_MODE | CHAR4 | FM = Function Module / QRY = Query sincrona / QRYA = Query asincrona |

---

## Relazioni

```
ZAFC_QUERY_DEF (1) ←──── ZAFC_QUERY_MAP (N)
     ↓
ZAFC_QUERY_RESULT (1) ←──── ZAFC_QUERY_ESITI (N righe KO)
     ↓
ZAFC_STEP_CUST.Z_STEP_POST_CHECK = ZAFC_QUERY_DEF.ZQUERY_ID
```
