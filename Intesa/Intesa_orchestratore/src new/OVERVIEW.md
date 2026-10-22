# Orchestratore SAP AFC — Panoramica src new

## Architettura aggiornata

| Classe / Oggetto | Ruolo |
|---|---|
| `ZCL_AFC_DB` | DB layer — lettura/scrittura task, step, log, query |
| `ZCL_AFC_STEP` | Ciclo di vita singolo step (validate → pre → submit → check → post) |
| `ZCL_AFC_STEP_EXECUTOR` | Avvio job/chain/FM/DTP locale o remoto via RFC |
| `ZCL_AFC_TASK_RUNNER` | Loop task in stato NEW/WIP → avvia step |
| `ZCL_AFC_TASK_CHECKER` | Loop task in stato WIP → verifica step in corso |
| `ZCL_AFC_QUERY` | Esecuzione query SQL di controllo post-step |
| `ZCL_AFC_REST_API_HANDLER` | Handler HTTP per integrazione AFC (JobDefinition/Job API) |
| `ZCL_AFC_NOTIFICATION` | Invio notifiche email |

## Nuovi oggetti rispetto alla versione precedente

### Classi nuove
- **`ZCL_AFC_REST_API_HANDLER`** — Handler REST per il protocollo AFC (SAP Advanced Financial Closing). Espone le API: `GET /JobDefinition`, `GET /JobDefinition/{name}`, `GET /JobDefinition/{name}/parameters`, `GET /capabilities`, `GET /Job/{id}`, `POST /Job`. Legge da `ZAFC_SRV_JOBDEF` e `ZAFC_SRV_PARAM`. Crea task tramite `ZCL_AFC_DB=>CREATE_TASK`.

### Tabelle di customizing nuove
- **`ZAFC_QUERY_DEF`** — Definizione query SQL (ZQUERY_ID, ZSQL_SCRIPT, ZPROVIDER=TABLE/SO10, ZFUNC_MAP)
- **`ZAFC_QUERY_MAP`** — Mapping placeholder per query (deprecato nella nuova versione: sostituito da `ZFUNC_MAP`)
- **`ZAFC_QUERYRESULT`** — Esiti esecuzioni query (ZID_RUN, ZQUERY_ID, ZID_STEP, ZESITO, ZMESSAGE)
- **`ZAFC_QUERY_ESITI`** — Dettaglio righe KO (ZID_RUN, ZID_RECORD, CAMPO01-CAMPO10)
- **`ZAFC_SRV_JOBDEF`** — Job definitions per API AFC (name, description, version, ecc.)
- **`ZAFC_SRV_PARAM`** — Parametri per job definitions (jobname, name, type, datatype, ecc.)

### Function Module nuovi
- **`Z_AFC_CREATE_TASK`** — Wrapper RFC per creare task (chiamato dall'esterno)
- **`Z_AFC_GET_TASK`** — Wrapper RFC per leggere stato task
- **`Z_AFC_START_DTP`** — Avvio DTP via `CL_RSBK_DTP`
- **`Z_AFC_CHECK_DTP_STAT`** — Verifica stato DTP tramite `CL_RSBK_REQUEST`
- **`Z_AFC_QRY_CALLMONTH`** — Mapper parametri query: solo %%CALMONTH%%
- **`Z_AFC_QRY_VSP`** — Mapper parametri query per verifica file VSP
- **`Z_FM_CHECK_QRY_L3`** — Post-check: legge ID_RUN dal job log, verifica esiti in `ZTB_QRY_OVERVIEW`
- **`Z_FM_CHECK_FILE_COTEC`** — Post-check: confronta file presenti in ADSO vs AL11
- **`Z_FM_CHECK_TIME`** — Pre-check: verifica e aggiorna variabili di periodo (TVARVC, ZTB_TIME_CFG, ZTB_FILTER_EXPRT, ecc.)
- **`Z_FM_UPDATE_ZTB_FILE_ELAB`** — Pre-check: chiama CHECK_TIME poi aggiorna `ZTB_FILE_ELAB`
- **`Z_FM_CHECK_TIME_RFC`** — Variante RFC di CHECK_TIME

### Programmi nuovi
- **`ZAFC_PAR`** — Entry point SIMGH per customizing orchestratore (albero ID fisso)

## Modifiche significative nelle classi esistenti

### ZCL_AFC_DB
- `CREATE_TASK` ora genera `ZID_TRANSAZIONE` tramite number range `ZID_TRANS` (non più passato dall'esterno)
- Nuovi campi in ZAFC_TASK: `REFERENCEID`, `ERDAT`, `ERZET`, `ZUSER`, `JOBNAME`, `MESSAGE`
- `GET_TASK` accetta `IV_ID_TASK` come opzionale
- `GET_TASK_LIST` ha filtri aggiuntivi: `IR_ID_TRANSAZIONE`, `IR_LENTITY`, `IR_PERIODO`, `IR_ID_TASK`
- `GET_RUNNING_PARALLEL_STEP` aggiunge filtro `IV_LENTITY`
- `GET_STEP_PRED_STATUS` aggiunge filtro `IV_LENTITY` nella query su `ZAFC_PREDECESSOR`
- `UPDATE_STATO_TASK` semplificato: aggiorna solo stato logico + messaggio
- `UPDATE_STATO_TASK_FROM_STEP` riscritta con logica più leggibile (LINE_EXISTS invece di nested TRY)
- Nuovi metodi: `RESET_STEP`, `RESET_TASK`

### ZCL_AFC_STEP
- `POST_ACTIVITIES` gestisce ora `Z_STEP_STATUS_MODE`: `FM` = chiamata FM classica, `QRY` = esecuzione via `ZCL_AFC_QUERY=>EXECUTE`
- `PRE_ACTIVITIES` aggiunge check destinazione RFC prima della chiamata FM
- `VALIDATE_EXECUTION_MONTH` riscritta con logica mese semplificata (flag `Z_STEP_1_M` ha priorità assoluta)
- `VALIDATE_PARALLELISM` semplificata: se ci sono step in IP nello stesso task, fermati subito
- `CHECK_TIME_OUT` usa `UPDATE_STATO_STEP` invece dei singoli metodi
- Nuovo metodo: `CHECK_TWINS` (stub — logica commentata)
- Nuovo metodo: `SPECIAL_FUNCTION` — gestisce codici funzione speciali da `Z_ADDITIONAL_PARAM` (es. `01:LENTITY-TASKID` per check task gemelli)
- Nuovo metodo: `UPDATE_EXEC_ENDTIME` — salva data/ora fine step in `ZDATA_F`/`ZORA_F`
- Nuovo attributo pubblico: `AV_MESSAGE`

### ZCL_AFC_STEP_EXECUTOR
- Aggiunto tipo step `PAPM` in `EXECUTE_LOCAL` (usa `EXECUTE_PRG`)
- Aggiunto metodo `EXECUTE_DTP` — avvia DTP via `Z_AFC_START_DTP`
- Aggiunto metodo `CAN_START_BATCH_REMOTE` — verifica disponibilità batch su sistema remoto
- `EXECUTE_PRG` aggiunge verifica esistenza variante con `RS_VARIANT_EXISTS`
- `EXECUTE_CHAIN` ora valorizza `AS_RESULT-DATA` e `AS_RESULT-ORA`

### ZCL_AFC_QUERY (completamente riscritta)
- Non più stub: implementazione completa
- Flusso: legge SQL da `ZAFC_QUERY_DEF` (o SO10) → risolve parametri via FM dinamica (`ZFUNC_MAP`) → sostituisce placeholder → esegue via ADBC → scrive in `ZAFC_QUERYRESULT` + `ZAFC_QUERY_ESITI`
- Il mapping dei parametri avviene tramite una FM configurata in `ZAFC_QUERY_DEF.ZFUNC_MAP` (es. `Z_AFC_QRY_CALLMONTH`, `Z_AFC_QRY_VSP`)
- Supporto multi-query (loop su più SQL separati da `$ENDOFQUERY$`)
- Esito: 0 righe = OK, >0 righe = KO, exception = ERROR
