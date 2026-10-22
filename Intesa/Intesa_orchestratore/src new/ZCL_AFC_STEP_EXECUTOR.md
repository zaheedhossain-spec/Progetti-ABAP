# ZCL_AFC_STEP_EXECUTOR — Avvio job/chain/DTP

## Scopo
Esegue materialmente lo step: avvia job batch, process chain, DTP, FM locale/remota, o programma ABAP. Restituisce un oggetto risultato con ID log per il check successivo.

---

## Tipi step supportati (`EXECUTE_LOCAL`)

| Z_STEP_TYPE | Metodo chiamato | Descrizione |
|---|---|---|
| `'JOB'` | `EXECUTE_JOB` | Job batch locale via JOB_OPEN/CLOSE |
| `'FM'` | `EXECUTE_FM` | Function module locale (CALL FUNCTION dinamico) |
| `'CHAIN'` | `EXECUTE_CHAIN` | BW Process Chain via RSPC_API_CHAIN_START |
| `'DTP'` | `EXECUTE_DTP` | DTP BW via Z_AFC_START_DTP |
| `'PAPM'` | `EXECUTE_PRG` | Report ABAP (SUBMIT VIA JOB) — **nuovo** |
| `'RFC'` | → `CAN_START_BATCH_REMOTE` poi remote RFC | Esecuzione remota |

---

## Metodi modificati/nuovi

### EXECUTE_PRG (modificato)
- Aggiunta verifica esistenza variante tramite `RS_VARIANT_EXISTS` prima del SUBMIT
- Se variante non esiste → TEC_KO
- Su successo valorizza `AS_RESULT-DATA` e `AS_RESULT-ORA`

### EXECUTE_DTP (nuovo)
```
IMPORTING: IV_DTP_ID, IV_RFCDEST (opzionale)
EXPORTING: EV_RESULT
```
- Chiama `Z_AFC_START_DTP` (locale o via RFC se IV_RFCDEST valorizzato)
- Salva il request number BW in `AS_RESULT-CHAIN_LOGID`
- Il check successivo usa `Z_AFC_CHECK_DTP_STAT` con quel LOGID

### CAN_START_BATCH_REMOTE (nuovo)
```
IMPORTING: IV_RFCDEST
RETURNING: RV_CAN_START  TYPE ABAP_BOOL
```
- Chiama `Z_AFC_CAN_START_BATCH` sul sistema remoto via RFC
- Usato come guard prima del submit remoto (verifica slot batch disponibili)
- Se KO → lo step rimane in attesa (non passa a ONHOLD)

### EXECUTE_CHAIN (modificato)
- Ora valorizza `AS_RESULT-DATA` e `AS_RESULT-ORA` (prima non li impostava)

---

## Struttura risultato AS_RESULT

| Campo | Uso |
|---|---|
| `JOBNAME` | Nome job avviato |
| `JOBCOUNT` | Numero job SAP |
| `CHAIN_LOGID` | Log ID process chain o DTP request number |
| `DATA` | Data avvio esecuzione |
| `ORA` | Ora avvio esecuzione |

Questi campi vengono scritti in `ZAFC_STEP` dopo il submit per permettere il check successivo.

---

## Flusso DTP completo

```
EXECUTE_DTP
  └─ Z_AFC_START_DTP (FM in ZAFC_UTILS)
       └─ CL_RSBK_DTP=>FACTORY( iv_dtpnm )
            └─ CREATE_REQUEST( )
                 └─ DOIT( )  ← esecuzione sincrona
  → ritorna EV_LOGID (reqnr)

[polling nel checker]
  └─ Z_AFC_CHECK_DTP_STAT( iv_logid )
       └─ CL_RSBK_REQUEST=>CREATE_FROM_DB( )
            └─ GET_USTATE( )
  → 2 = TEC_OK, 3/4 = TEC_KO
```
