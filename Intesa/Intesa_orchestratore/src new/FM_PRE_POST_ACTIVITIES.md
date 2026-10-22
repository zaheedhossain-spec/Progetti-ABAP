# Function Module — Pre/Post Activities

## Pattern interfaccia

### Pre-check FM
```
IMPORTING: IS_STEP TYPE ZAFC_STEP
           IS_CUST TYPE ZAFC_STEP_CUST
EXPORTING: EV_STATUS  TYPE ABAP_BOOL       " abap_true = OK, abap_false = KO
           EV_MESSAGE TYPE ZAFC_DE_MESSAGE
```

### Post-check FM
```
IMPORTING: IS_STEP TYPE ZAFC_STEP
           IS_CUST TYPE ZAFC_STEP_CUST
EXPORTING: EV_STATUS  TYPE ZAFC_DE_STATO_LOG  " stato logico diretto
           EV_MESSAGE TYPE ZAFC_DE_MESSAGE
```
> Nota: post-check FM restituisce `ZAFC_DE_STATO_LOG` non `ABAP_BOOL`.

---

## PRE-CHECK FM

### Z_FM_CHECK_TIME
**Scopo**: Verifica e aggiorna le variabili di periodo (TVARVC, ZTB_TIME_CFG, ZTB_FILTER_EXPRT, ecc.) per il periodo del task corrente.

**Logica**:
1. Legge task e legal entity
2. Per ogni tabella configurata nel customizing (flag `Z_F_UPDATE_*`):
   - `R` = verifica che il periodo sia già corretto
   - `U` = aggiorna il periodo alla nuova competenza
3. Tabelle gestite: `ZTB_TIME_CFG`, `ZTB_FILTER_EXPRT`, `ZTB_APPL_IF17_00`, `ZTB_APPL_PAPM_01`, `TVARVC`, `ZTB_FILTER_DATA`
4. Per TVARVC gestisce variabili: `ZPERIOD`, `ZPERIOD_MONTH`, `ZPERIOD_YEAR`, `ZPERIOD_FROM`, `ZPERIOD_TO`, `ZPERIOD_RANGE`

**Campi customizing usati** (da `ZAFC_STEP_CUST`):
- `Z_F_UPDATE_TIME_CFG` — R/U per ZTB_TIME_CFG
- `Z_F_UPDATE_IF17_00` — R/U per ZTB_APPL_IF17_00
- `Z_F_UPDATE_PAPM_01` — R/U per ZTB_APPL_PAPM_01
- `Z_F_UPDATE_TVARC` — R/U per TVARVC
- `Z_F_UPDATE_FILTER_EXPR` — R/U per ZTB_FILTER_EXPRT
- `Z_F_UPDATE_FILTER_DATA` — R/U per ZTB_FILTER_DATA

### Z_FM_UPDATE_ZTB_FILE_ELAB
**Scopo**: Pre-check che prima chiama `Z_FM_CHECK_TIME`, poi aggiorna `ZTB_FILE_ELAB`.

**Logica dopo CHECK_TIME OK**:
- Legge `ZFLOW_ID` da TVARVC (variabile `ZFLOW_ID`, tipo S)
- `UPDATE ZTB_FILE_ELAB SET ZFLAG_ELAB = false, ZFLAG_ELAB_ISA = true WHERE ZELAB_PERIOD = periodo AND ZFLOW_ID IN range`

### Z_FM_CHECK_FPSL_PERIOD
(già presente nella versione precedente) — verifica periodo FPSL

### Z_FM_FI_CHECK_PERIOD
(già presente nella versione precedente) — verifica periodo FI

### Z_FM_CHECK_TIME_RFC
Variante RFC di `Z_FM_CHECK_TIME` per chiamata da sistema remoto.

---

## POST-CHECK FM

### Z_FM_CHECK_QRY_L3
**Scopo**: Verifica esiti di una query L3 precedentemente lanciata come job batch.

**Logica**:
1. Legge job log tramite `BP_JOBLOG_READ`
2. Cerca riga con `ID_RUN:` nel log → estrae UUID
3. Legge `ZTB_QRY_OVERVIEW` per quell'ID_RUN
4. Priorità esiti:
   - Nessun record → ONHOLD
   - Esito = 'ERRORE' → ONHOLD
   - Esito = 'KO' → COMP_ERR
   - Esito = '' (spazio) → WIP (ancora in esecuzione)
   - Icona warning → COMP_WRG
   - Altrimenti → COMPLETED

> Tabella usata: `ZTB_QRY_OVERVIEW` (vecchio sistema query L3)

### Z_FM_CHECK_FILE_COTEC
**Scopo**: Verifica che tutti i file VSP/COTEC presenti nell'ADSO siano anche su AL11.

**Logica**:
1. Legge variante del programma (`RS_VARIANT_CONTENTS`) → estrae P_FLOW, S_LENT, P_SYS
2. Legge `ZTB_FLOW_DEF` → ottiene ZTT_NAME (tabella ADSO) e ZVT_NAME (pattern file)
3. Legge periodo dal task (`ZAFC_TASK.ZPERIODO`)
4. Legge lista file ADSO: `SELECT DISTINCT scenario, calmonth, idflusso, nomefile FROM {ZTT_NAME}`
5. Legge lista file AL11 da `/usr/sap/trans/SAPH0/SDI_File/ISA/SIGMA/DH` con `EPS2_GET_DIRECTORY_LISTING`
6. Confronta count: `lines(ADSO) = count(AL11 pattern)` → OK, altrimenti COMP_ERR

---

## DTP FM (in ZAFC_UTILS)

### Z_AFC_START_DTP
**Scopo**: Avvia un DTP via `CL_RSBK_DTP`.

**Logica**: factory → create_request → set_ctype(sync) → doit( ) → ritorna reqnr come EV_LOGID (salvato in campo `ZCHAIN_LOGID` dello step)

### Z_AFC_CHECK_DTP_STAT
**Scopo**: Verifica stato DTP tramite `CL_RSBK_REQUEST=>CREATE_FROM_DB`.

**Mapping stati**:
| USTATE BW | Stato tecnico |
|---|---|
| 0 (Nuova) | — (nessun aggiornamento) |
| 1 (Attiva) | — (nessun aggiornamento) |
| 2 (Successo) | 3 (TEC_OK) |
| 3 (Errori) | 4 (TEC_KO) |
| 4 (Abortita) | 4 (TEC_KO) |
