# ZCL_AFC_STEP — Ciclo di vita dello step

## Scopo
Gestisce il ciclo di vita di un singolo step: validazione, pre-attività, submit, check in progress, post-attività. Ogni istanza rappresenta uno step specifico (caricato da `ZAFC_STEP` + `ZAFC_STEP_CUST`).

---

## Attributi pubblici

| Attributo | Tipo | Descrizione |
|---|---|---|
| `AS_AFC_STEP` | `ZAFC_STEP` | Dati step correnti (stato, dati esecuzione) |
| `AS_AFC_STEP_CUST` | `ZAFC_STEP_CUST` | Customizing step |
| `AV_MESSAGE` | `STRING` | Messaggio diagnostico (nuovo) |

---

## Metodi principali

### PRE_ACTIVITIES
- Esegue il pre-check FM configurato in `AS_AFC_STEP_CUST-Z_STEP_PRE_CHECK`
- **Novità**: aggiunge verifica destinazione RFC prima della chiamata
  - Se la destinazione non risponde → setta TEC_KO + LOG_ONHOLD e ritorna false
- EV_STATUS (ABAP_BOOL) → false = blocca l'esecuzione dello step

### POST_ACTIVITIES
- **Novità**: CASE su `Z_STEP_STATUS_MODE`:
  - `'FM'` — chiama FM configurata in `Z_STEP_POST_CHECK` (comportamento precedente)
  - `'QRY'` — chiama `ZCL_AFC_QUERY=>EXECUTE(iv_query_id, iv_id_transazione, iv_id_step)`
    - Esito `'OK'` → COMPLETED
    - Esito `'KO'` → COMP_ERR
    - Esito `'ERROR'` → ONHOLD

### VALIDATE_EXECUTION_MONTH
- **Riscritta**:
  - Se `Z_STEP_1_M = abap_true` → lo step è sempre valido (ogni mese)
  - Altrimenti CASE su mese del periodo del task
- Scopo: limitare esecuzione step a determinati mesi dell'anno

### VALIDATE_PARALLELISM
- **Semplificata**: se c'è almeno un altro step IN PROGRESS nello stesso task → ritorna false immediatamente
- Non più iterazione complessa: basta `LINE_EXISTS`

### CHECK_TIME_OUT
- Ora usa `UPDATE_STATO_STEP` al posto dei singoli metodi di stato
- Su riciclo (timeout rilevato) scrive messaggio `e026(ZAFC_MSG)`

### SPECIAL_FUNCTION (nuovo)
- Legge `Z_ADDITIONAL_PARAM` dello step
- Codici funzione supportati:
  - `'01:LENTITY-TASKID'` — verifica step gemelli (confronta task della stessa LENTITY con stesso ID_TASK)
  - Dipende da `CHECK_TWINS` (attualmente stub)

### CHECK_TWINS (nuovo — stub)
- Logica commentata, non ancora implementata
- Scopo futuro: blocco se c'è già un task gemello attivo per la stessa LENTITY

### UPDATE_EXEC_ENDTIME (nuovo)
```
IMPORTING: IV_ID_TRANSAZIONE, IV_ZID_STEP
```
- Scrive data/ora fine esecuzione in `ZAFC_STEP-ZDATA_F` e `ZAFC_STEP-ZORA_F`

### RESET_STEP (nuovo)
- Resetta step a stato iniziale tramite `ZCL_AFC_DB=>RESET_STEP`

---

## Z_STEP_STATUS_MODE — campo customizing chiave

| Valore | Comportamento POST_ACTIVITIES |
|---|---|
| `'FM'` | Chiama FM classica (es. Z_FM_CHECK_QRY_L3) |
| `'QRY'` | Usa ZCL_AFC_QUERY (query ADBC con placeholder) |
| (vuoto) | Nessun post-check, step completato subito |

---

## Interazione con altri oggetti

```
ZCL_AFC_TASK_RUNNER
    └─ ZCL_AFC_STEP (istanza per ogni step da avviare)
           ├─ PRE_ACTIVITIES  → chiama FM pre-check (es. Z_FM_CHECK_TIME)
           ├─ ZCL_AFC_STEP_EXECUTOR (submit locale o remoto)
           └─ POST_ACTIVITIES → chiama FM / ZCL_AFC_QUERY

ZCL_AFC_TASK_CHECKER
    └─ ZCL_AFC_STEP (istanza per ogni step in IP)
           └─ CHECK (polling stato job/chain/DTP)
```

---

## Flusso completo step

```
[NEW]
  ↓ VALIDATE_EXECUTION_MONTH  → KO → SKIP
  ↓ VALIDATE_PARALLELISM      → KO → attendi
  ↓ SPECIAL_FUNCTION          → KO → ONHOLD
  ↓ PRE_ACTIVITIES            → KO → ONHOLD
  ↓ SUBMIT (ZCL_AFC_STEP_EXECUTOR)
[IN_PROGRESS]
  ↓ CHECK (loop in ZCL_AFC_TASK_CHECKER)
  ↓ TEC_OK → POST_ACTIVITIES
[COMPLETED / COMP_ERR / COMP_WRG / ONHOLD]
```
