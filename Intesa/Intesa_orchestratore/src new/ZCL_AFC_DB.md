# ZCL_AFC_DB — DB Layer

## Scopo
Classe statica che centralizza tutte le operazioni di lettura/scrittura su database per task, step, log e query. Nessuna istanza: tutti metodi CLASS-METHODS.

---

## Metodi chiave (modificati rispetto alla versione precedente)

### CREATE_TASK
```
IMPORTING: IV_LENTITY, IV_PERIODO, IV_ID_TASK,
           IV_REFERENCEID (opzionale), IV_USER (opzionale), IV_JOBNAME (opzionale)
EXPORTING: EV_ID_TRANSAZIONE
```
- **Novità**: genera `ZID_TRANSAZIONE` tramite `NUMBER_GET_NEXT` (nr_range_nr='01', object='ZID_TRANS') — non è più passato dall'esterno
- Valorizza anche: `REFERENCEID`, `ERDAT`, `ERZET`, `ZUSER`, `JOBNAME`, `MESSAGE`
- Non richiede più IV_ID_TRANSAZIONE come importazione

### GET_TASK
```
IMPORTING: IV_ID_TRANSAZIONE, IV_ID_TASK (opzionale)
EXPORTING: ES_TASK
```
- `IV_ID_TASK` è ora opzionale (prima era obbligatorio)

### GET_TASK_LIST
```
IMPORTING: IR_ID_TRANSAZIONE (opzionale), IR_LENTITY (opzionale),
           IR_PERIODO (opzionale), IR_ID_TASK (opzionale)
RETURNING: RT_TASK_LIST
```
- Aggiunto filtro su tutti i nuovi range: ID_TRANSAZIONE, LENTITY, PERIODO, ID_TASK

### GET_RUNNING_PARALLEL_STEP
```
IMPORTING: IV_LENTITY (nuovo), IV_ID_TRANSAZIONE, IV_ZID_STEP
RETURNING: RT_STEPS
```
- Aggiunto filtro `IV_LENTITY` nella query su `ZAFC_STEP`

### GET_STEP_PRED_STATUS
- Aggiunta condizione `AND zlentity = @iv_lentity` in entrambe le query (ZAFC_STEP + ZAFC_PREDECESSOR)

### UPDATE_STATO_TASK
- Semplificato: ora aggiorna solo `ZSTATO_LOGICO` e `MESSAGE` (niente DATA_F, ORA_F qui)

### UPDATE_STATO_TASK_FROM_STEP
- Riscritta con `LINE_EXISTS` per leggibilità; stessa logica ma senza nested TRY/CATCH

### RESET_STEP (nuovo)
```
IMPORTING: IV_ID_TRANSAZIONE, IV_ZID_STEP
```
- Resetta step a stato iniziale (TEC=0, LOG=0, azzera data/ora inizio/fine, catena log)

### RESET_TASK (nuovo)
```
IMPORTING: IV_ID_TRANSAZIONE
```
- Resetta task a stato NEW (STATO_LOGICO=0, MESSAGE='')

### GET_RFC_DESTINATION
```
IMPORTING: IV_ID_TRANSAZIONE, IV_ZID_STEP
RETURNING: RV_RFCDEST
```
- **Novità**: dopo `RFC_VERIFY_DESTINATION` esegue anche `RFCPING` per confermare la connettività reale

---

## Costanti di stato

| Costante | Valore | Significato |
|---|---|---|
| `CV_TEC_NEW` | '0' | Tecnico: nuovo |
| `CV_TEC_IP` | '1' | Tecnico: in progress |
| `CV_TEC_WAIT` | '2' | Tecnico: attesa |
| `CV_TEC_OK` | '3' | Tecnico: OK |
| `CV_TEC_KO` | '4' | Tecnico: KO |
| `CV_TEC_SKIP` | '5' | Tecnico: saltato |
| `CV_LOG_NEW` | '0' | Logico: nuovo |
| `CV_LOG_WIP` | '1' | Logico: in progress |
| `CV_LOG_COMPLETED` | '2' | Logico: completato |
| `CV_LOG_COMP_WRG` | '3' | Logico: completato con warning |
| `CV_LOG_COMP_ERR` | '4' | Logico: completato con errori |
| `CV_LOG_ONHOLD` | '5' | Logico: on hold / failed |

---

## Tabelle principali gestite

| Tabella | Uso |
|---|---|
| `ZAFC_TASK` | Task: stato logico, periodo, lentity, user, jobname, message |
| `ZAFC_STEP` | Step: stato tecnico/logico, dati esecuzione, chain_logid |
| `ZAFC_STEP_CUST` | Customizing step (tipo, FM, post/pre check, flags) |
| `ZAFC_PREDECESSOR` | Dipendenze tra step (chi attende chi) |
| `ZAFC_LENTITY` | Mapping CompanyCode → ZLENTITY |
| `ZAFC_QUERY_DEF` | Definizione SQL query |
| `ZAFC_QUERYRESULT` | Esiti esecuzione query |
