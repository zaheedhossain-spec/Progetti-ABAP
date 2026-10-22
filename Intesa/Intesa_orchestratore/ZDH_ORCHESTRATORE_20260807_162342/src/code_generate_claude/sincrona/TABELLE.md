# Tabelle — Versione Sincrona

## ZAFC_QUERY_DEF — Definizione query

| Campo | Tipo | Key | Descrizione |
|-------|------|-----|-------------|
| MANDT | MANDT | X | Mandante |
| ZQUERY_ID | CHAR30 | X | Nome query |
| ZSQL_SCRIPT | STRING | | SQL con %%PLACEHOLDER%% (se provider = TABLE) |
| ZPROVIDER | CHAR4 | | TABLE / SO10 |

---

## ZAFC_QUERY_MAP — Mapping placeholder

| Campo | Tipo | Key | Descrizione |
|-------|------|-----|-------------|
| MANDT | MANDT | X | Mandante |
| ZQUERY_ID | CHAR30 | X | FK query (o '*' = globale) |
| ZPARAM_NAME | CHAR30 | X | Nome placeholder (es. CALMONTH) |
| ZPARAM_VALUE | CHAR255 | | Valore: TASK-campo / STEP-campo / CUST-campo / statico |

### Valori ZPARAM_VALUE

| Formato | Significato | Esempio |
|---------|-------------|---------|
| TASK-campo | Legge dal record ZAFC_TASK | TASK-ZPERIODO → '202601' |
| STEP-campo | Legge dal record ZAFC_STEP | STEP-ZLENTITY → 'ISPA' |
| CUST-campo | Legge dal record ZAFC_STEP_CUST | CUST-Z_STEP_NAME → 'ZREP_PROCESS_FILE' |
| valore | Valore statico | 1000 |

### Esempio configurazione

| ZQUERY_ID | ZPARAM_NAME | ZPARAM_VALUE |
|-----------|-------------|--------------|
| * | CALMONTH | TASK-ZPERIODO |
| * | LEGAL_ENTITY | STEP-ZLENTITY |
| * | STEP | STEP-ZID_STEP |
| * | INTERFACE | CUST-Z_STEP_NAME |
| Z_QRY_CHECK_RA | BUKRS | 1000 |

---

## ZAFC_QUERY_RESULT — Esiti esecuzioni

| Campo | Tipo | Key | Descrizione |
|-------|------|-----|-------------|
| MANDT | MANDT | X | Mandante |
| ZID_RUN | RAW16 | X | UUID esecuzione |
| ZQUERY_ID | CHAR30 | | Query eseguita |
| ZID_STEP | ZAFC_DE_STEPID | | Step orchestratore |
| ZTIMESTAMP | CHAR14 | | Timestamp (YYYYMMDDHHMMSS) |
| ZESITO | CHAR10 | | OK / KO / ERROR |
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

## Modifica a ZAFC_STEP_CUST

| Campo nuovo | Tipo | Descrizione |
|-------------|------|-------------|
| Z_STEP_STATUS_MODE | CHAR4 | FM = Function Module / QRY = Query sincrona |
