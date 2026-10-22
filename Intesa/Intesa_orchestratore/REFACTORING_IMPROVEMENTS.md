# Documento Migliorie — ZDH_ORCHESTRATORE

**Sistema**: S4D (10.93.17.43:44300, client 100)  
**Transport**: CR S4DK902082 / Task S4DK902083  
**Data analisi**: 2026-10-08  

---

## Indice

| ID | Oggetto | Tipo | Priorità | Stato |
|----|---------|------|----------|-------|
| [Q1](#q1) | `ZCL_AFC_DB=>LOG` | Bug | Alta | Da decidere |
| [Q2](#q2) | `Z_AFC_CREATE_TASK` | Bug critico | Alta | Pronto |
| [Q3](#q3) | `ZCL_AFC_STEP=>UPDATE_STATO_STEP` | Bug | Alta | Pronto |
| [Q4](#q4) | `ZCL_AFC_STEP=>FACTORY` | Sintassi legacy | Media | Pronto |
| [Q5](#q5) | `ZCL_AFC_STEP_EXECUTOR=>SEND_MAIL` | Hardcoding | Alta | Da decidere |
| [Q6](#q6) | Dest. RFC triplicata | Duplicazione | Bassa | Pronto |
| [Q7](#q7) | Include `ZAFC_TASK_RUNNER_GET_OPEN_TF01` | Bug + legacy | Alta | Da verificare |
| [Q8](#q8) | `ZCL_AFC_STEP_EXECUTOR=>CAN_START_BATCH` | Bug | Alta | Pronto |
| [Q9](#q9) | `SELECT SINGLE *` multipli | Efficienza | Media | Pronto |
| [M1](#m1) | `ZCL_AFC_DB=>UPDATE_STATO_STEP` | Consolidamento | Media | Pronto |
| [M2](#m2) | `ZCL_AFC_STEP=>CHECK_JOB_LOG` | Duplicazione | Media | Pronto |
| [M3](#m3) | `ZCL_AFC_TASK_CHECKER=>CHECK_*_STATUS` | Duplicazione | Media | Pronto |
| [M4](#m4) | `ZCL_AFC_QUERY=>EXEC_SQL` | Bug potenziale | Media | Pronto |
| [M5](#m5) | `ZCL_AFC_NOTIFICATION` | Classe vuota | Media | Da decidere |
| [M6](#m6) | `ZCL_AFC_DB=>UPDATE_STATO_TASK_FROM_STEP` | Efficienza | Bassa | Pronto |
| [R1](#r1) | Eccezioni generiche | Architettura | Media | Da valutare |
| [R2](#r2) | Codice BW su S/4HANA | Compatibilità | Alta | Da valutare |
| [R3](#r3) | `REUSE_ALV_*` in ZAFC_DASHBOARD | Deprecato | Media | Pronto |

---

## Q1 — Race condition nel LOG {#q1}

**Oggetto**: `ZCL_AFC_DB=>LOG`  
**File**: `zcl_afc_db.clas.abap` riga 511  
**Priorità**: Alta  
**Decisione richiesta**: scegliere tra number range o GUID

### Problema

```abap
" CODICE ATTUALE — race condition
SELECT MAX( zid_log )
  FROM zafc_log
    INTO @DATA(lv_id_log).

ls_log = VALUE #( BASE ls_log zid_log = lv_id_log + 1 ... ).
INSERT zafc_log FROM ls_log.
```

Se due processi paralleli eseguono contemporaneamente il SELECT MAX, leggono lo stesso valore e generano ID duplicati → errore su INSERT (chiave duplicata) oppure perdita di un log.

### Opzione A — Number range (raccomandato)

Creare number range `ZID_LOG` (analogamente a `ZID_TRANS` già esistente).

```abap
" CODICE PROPOSTO — option A
DATA lv_id_log TYPE zafc_log-zid_log.

CALL FUNCTION 'NUMBER_GET_NEXT'
  EXPORTING
    nr_range_nr = '01'
    object      = 'ZID_LOG'
    quantity    = '1'
  IMPORTING
    number      = lv_id_log.

ls_log = VALUE #( BASE ls_log zid_log = lv_id_log ... ).
INSERT zafc_log FROM ls_log.
```

**Pro**: consistente con `CREATE_TASK`, nessuna modifica al tipo campo (se `zid_log` è già NUMC).  
**Contro**: richiede creazione oggetto `ZID_LOG` in SNRO.

### Opzione B — GUID

Cambiare `zid_log` da NUMC a RAW16 (o CHAR32 con UUID).

```abap
" CODICE PROPOSTO — option B
DATA lv_id_log TYPE sysuuid_x16.
TRY.
    lv_id_log = cl_system_uuid=>create_uuid_x16_static( ).
  CATCH cx_uuid_error.
ENDTRY.
ls_log = VALUE #( BASE ls_log zid_log = lv_id_log ... ).
INSERT zafc_log FROM ls_log.
```

**Pro**: nessun oggetto SAP aggiuntivo, zero collisioni.  
**Contro**: richiede modifica tipo campo `ZAFC_LOG-ZID_LOG` → impatta tutti i riferimenti.

**→ Decisione necessaria prima di procedere.**

---

## Q2 — Doppia chiamata `create_task` in `Z_AFC_CREATE_TASK` {#q2}

**Oggetto**: `Z_AFC_CREATE_TASK` (function group ZAFC_UTILS)  
**File**: `zafc_utils.fugr.z_afc_create_task.abap`  
**Priorità**: **CRITICA — BUG ATTIVO**  
**Stato**: Pronto per scrittura su SAP

### Problema

```abap
" CODICE ATTUALE — BUG: create_task chiamato DUE VOLTE
zcl_afc_db=>create_task(           " << prima chiamata senza IMPORTING
  EXPORTING
    iv_id_task        =  iv_id_task
    iv_lentity        =  iv_lentity
    iv_periodo        =  iv_periodo
  EXCEPTIONS
    ex_inert_task     = 1
    ex_insert_step    = 2
    OTHERS            = 3
).
zcl_afc_db=>create_task(           " << seconda chiamata (identica)
  EXPORTING
    iv_id_task        =  iv_id_task
    iv_lentity        =  iv_lentity
    iv_periodo        =  iv_periodo
  EXCEPTIONS
    ex_inert_task     = 1
    ex_insert_step    = 2
    OTHERS            = 3
).
IF sy-subrc <> 0.
  ...
ENDIF.
```

Risultato: ogni chiamata a `Z_AFC_CREATE_TASK` inserisce **due task** in ZAFC_TASK con due number range diversi. Il secondo `sy-subrc` valutato è quello della seconda chiamata, che maschera eventuali errori della prima.

### Fix proposto

```abap
" CODICE CORRETTO
FUNCTION z_afc_create_task.
  CLEAR: es_return.

  zcl_afc_db=>create_task(
    EXPORTING
      iv_id_task        = iv_id_task
      iv_lentity        = iv_lentity
      iv_periodo        = iv_periodo
    IMPORTING
      ev_id_transazione = ev_id_transazione
    EXCEPTIONS
      ex_inert_task     = 1
      ex_insert_step    = 2
      OTHERS            = 3
  ).

  IF sy-subrc <> 0.
    es_return-type       = sy-msgty.
    es_return-id         = sy-msgid.
    es_return-number     = sy-msgno.
    es_return-message_v1 = sy-msgv1.
    es_return-message_v2 = sy-msgv2.
    es_return-message_v3 = sy-msgv3.
    es_return-message_v4 = sy-msgv4.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4
      INTO es_return-message.
  ENDIF.

ENDFUNCTION.
```

**Nota**: l'interfaccia del FM deve essere aggiornata aggiungendo `EXPORTING EV_ID_TRANSAZIONE TYPE ZAFC_DE_ID_TRANSAZIONE`.

---

## Q3 — Dead code in `UPDATE_STATO_STEP` {#q3}

**Oggetto**: `ZCL_AFC_STEP=>UPDATE_STATO_STEP` (metodo privato)  
**File**: `zcl_afc_step.clas.abap` riga 844  
**Priorità**: Alta  
**Stato**: Pronto per scrittura su SAP

### Problema

```abap
" CODICE ATTUALE — condizione sempre vera, CHECK non filtra mai
method UPDATE_STATO_STEP.
  CHECK iv_stato_logico IS NOT INITIAL OR iv_stato_logico IS INITIAL.  " SEMPRE TRUE!
  ...
endmethod.
```

La condizione `X IS NOT INITIAL OR X IS INITIAL` è una tautologia logica: è vera per qualsiasi valore di `iv_stato_logico`. Il `CHECK` non ha mai effetto. Se l'intenzione era bloccare l'esecuzione quando entrambi i parametri sono INITIAL, la logica è sbagliata.

### Fix proposto

Rimuovere il CHECK inutile. Se si vuole proteggere il metodo da chiamate senza parametri:

```abap
" CODICE CORRETTO — opzione A: rimuovere semplicemente
method UPDATE_STATO_STEP.
  IF iv_stato_logico IS NOT INITIAL.
    as_afc_step-zstato_logico = iv_stato_logico.
  ENDIF.

  IF iv_stato_tecnico IS NOT INITIAL.
    as_afc_step-zstato_tecnico = iv_stato_tecnico.
  ENDIF.

  sync_afc_step( iv_message = iv_message ).
  av_message = iv_message.
endmethod.

" CODICE CORRETTO — opzione B: proteggere da chiamata senza parametri
method UPDATE_STATO_STEP.
  CHECK iv_stato_logico IS NOT INITIAL OR iv_stato_tecnico IS NOT INITIAL.
  IF iv_stato_logico IS NOT INITIAL.
    as_afc_step-zstato_logico = iv_stato_logico.
  ENDIF.
  IF iv_stato_tecnico IS NOT INITIAL.
    as_afc_step-zstato_tecnico = iv_stato_tecnico.
  ENDIF.
  sync_afc_step( iv_message = iv_message ).
  av_message = iv_message.
endmethod.
```

**Raccomandazione**: Opzione B (aggiunge un check sensato in sostituzione di quello assurdo).

---

## Q4 — Sintassi legacy `CREATE OBJECT` in `FACTORY` {#q4}

**Oggetto**: `ZCL_AFC_STEP=>FACTORY`  
**File**: `zcl_afc_step.clas.abap` riga 323  
**Priorità**: Media  
**Stato**: Pronto per scrittura su SAP

### Problema

```abap
" CODICE ATTUALE — sintassi obsoleta pre-ABAP 7.40
METHOD factory.
  CREATE OBJECT eo_instance
    EXPORTING
      is_afc_step = is_afc_step.
ENDMETHOD.
```

### Fix proposto

```abap
" CODICE CORRETTO — sintassi moderna
METHOD factory.
  eo_instance = NEW #( is_afc_step ).
ENDMETHOD.
```

---

## Q5 — Email hardcoded in `SEND_MAIL` {#q5}

**Oggetto**: `ZCL_AFC_STEP_EXECUTOR=>SEND_MAIL`  
**File**: `zcl_afc_step_executor.clas.abap` righe 577-580  
**Priorità**: Alta  
**Decisione richiesta**: dove configurare i destinatari

### Problema

```abap
" CODICE ATTUALE — indirizzi PwC hardcoded nel codice
APPEND VALUE #( email_addr = 'zaheed.hossain@pwc.com' )          TO lt_recipient.
APPEND VALUE #( email_addr = 'mirco.zilio@pwc.com' )             TO lt_recipient.
APPEND VALUE #( email_addr = 'stefano.moretton@pwc.com' )        TO lt_recipient.
APPEND VALUE #( email_addr = 'mpikas.flavien.oparah@pwc.com' )   TO lt_recipient.
```

Qualsiasi cambio di destinatari richiede modifica del sorgente e trasporto. Inaccettabile in produzione.

### Opzioni

**Opzione A — Nuova tabella `ZAFC_NOTIF_RCPT`** (raccomandato):

```
ZAFC_NOTIF_RCPT:
  MANDT       MANDT
  ZNOTIF_TYPE CHAR10    (es. 'TASK_ERROR', 'TASK_WARN')
  ZEMAIL      AD_SMTPADR
```

```abap
" CODICE PROPOSTO
SELECT zemail FROM zafc_notif_rcpt
  INTO TABLE @DATA(lt_rcpt)
  WHERE znotif_type = 'TASK_ERROR'.

LOOP AT lt_rcpt INTO DATA(ls_rcpt).
  APPEND VALUE #( email_addr = ls_rcpt-zemail ) TO lt_recipient.
ENDLOOP.
```

**Opzione B — Parametro applicativo (tabella ZAFC_PARAM esistente)**:  
Aggiungere una chiave `EMAIL_RECIPIENTS` con valore CSV degli indirizzi.

**→ Decisione necessaria prima di procedere.**

---

## Q6 — Recupero destinazione RFC triplicato {#q6}

**Oggetti**: `ZCL_AFC_DB`, `ZCL_AFC_STEP_EXECUTOR`, `ZCL_AFC_TASK_CHECKER`  
**Priorità**: Bassa  
**Stato**: Bassa priorità, non urgente

### Problema

Tre implementazioni diverse per la stessa logica:
- `ZCL_AFC_DB=>GET_RFC_DESTINATION` — verifica anche con `RFCPING`
- `ZCL_AFC_STEP_EXECUTOR=>GET_RFC_DESTINATION` — solo SELECT
- `ZCL_AFC_TASK_CHECKER=>GET_DESTINATION` — `SELECT SINGLE *` su tutta la riga

### Fix proposto

Rimuovere `GET_DESTINATION` da `ZCL_AFC_TASK_CHECKER` (già non usata da `CHECK_STATUS` che chiama direttamente `ZCL_AFC_DB=>GET_RFC_DESTINATION`) e deprecare `ZCL_AFC_STEP_EXECUTOR=>GET_RFC_DESTINATION` a favore di `ZCL_AFC_DB`.

---

## Q7 — Include legacy con classe inesistente {#q7}

**Oggetto**: Include `ZAFC_TASK_RUNNER_GET_OPEN_TF01`  
**Priorità**: Alta  
**Stato**: Verificare se l'include è ancora usato

### Problema

L'include usa FORM/PERFORM (pattern legacy) e referenzia `zcl_afc_task` che non esiste — la classe corretta è `zcl_afc_db`.

```abap
" CODICE CON BUG (da include)
PERFORM get_open_tasks CHANGING lt_task.
...
FORM get_open_tasks CHANGING ct_task TYPE ...
  zcl_afc_task=>get_task_list( ... ).  " ERRORE: classe inesistente
ENDFORM.
```

### Azione richiesta

1. Verificare se l'include è referenziato da qualche programma attivo.
2. Se sì: correggere `zcl_afc_task` → `zcl_afc_db` e convertire FORM→metodo.
3. Se no: eliminare l'include.

---

## Q8 — Bug variabile locale sovrascrive parametro in `CAN_START_BATCH` {#q8}

**Oggetto**: `ZCL_AFC_STEP_EXECUTOR=>CAN_START_BATCH`  
**File**: `zcl_afc_step_executor.clas.abap` riga 174  
**Priorità**: Alta — **BUG ATTIVO**  
**Stato**: Pronto per scrittura su SAP

### Problema

```abap
" CODICE ATTUALE — parametro iv_percentage ignorato
METHOD can_start_batch.
  DATA: ...
        lv_percentage   TYPE p LENGTH 3 DECIMALS 2 VALUE '0.80'.  " <<< SEMPRE 0.80

  ...
  lv_max_usable = trunc( lv_total_btc_wp * lv_percentage ).  " usa sempre 0.80
ENDMETHOD.
```

Il parametro `IV_PERCENTAGE` passato dal chiamante non viene mai usato. La variabile locale `lv_percentage` ha un `VALUE '0.80'` fisso che sovrascrive qualsiasi valore passato dall'esterno. Il default del parametro è già `'0.80'`, quindi la variabile locale è puramente ridondante e nasconde il parametro.

### Fix proposto

```abap
" CODICE CORRETTO — usa il parametro
METHOD can_start_batch.
  DATA: lt_wplist       TYPE TABLE OF wpinfo,
        lv_total_btc_wp TYPE i,
        lv_running_jobs TYPE i,
        lv_max_usable   TYPE i.

  CLEAR: ev_can_start.

  CALL FUNCTION 'TH_WPINFO'
    TABLES
      wplist = lt_wplist
    EXCEPTIONS
      OTHERS = 1.

  IF sy-subrc <> 0.
    ev_can_start = abap_false.
    RETURN.
  ENDIF.

  LOOP AT lt_wplist INTO DATA(ls_wplist) WHERE wp_typ = 'BTC'.
    lv_total_btc_wp = lv_total_btc_wp + 1.
  ENDLOOP.

  IF lv_total_btc_wp = 0.
    ev_can_start = abap_false.
    RETURN.
  ENDIF.

  SELECT COUNT(*)
    FROM tbtco
    WHERE status = 'R'
    INTO @lv_running_jobs.

  lv_max_usable = trunc( lv_total_btc_wp * iv_percentage ).  " <<< usa parametro

  ev_can_start = COND #( WHEN lv_running_jobs < lv_max_usable THEN abap_true ELSE abap_false ).

ENDMETHOD.
```

---

## Q9 — `SELECT SINGLE *` dove servono campi specifici {#q9}

**Oggetti**: `ZCL_AFC_DB=>GET_CUSTOMIZING_STEP`, `ZCL_AFC_DB=>GET_STEP`, `ZCL_AFC_DB=>GET_TASK`, `ZCL_AFC_TASK_CHECKER=>GET_DESTINATION`  
**Priorità**: Media  
**Stato**: Pronto per scrittura su SAP (impatto basso, sicuro)

### Problema

```abap
" GET_CUSTOMIZING_STEP — legge tutta la riga
SELECT SINGLE *
   FROM zafc_step_cust
    INTO rs_step_cust
      WHERE zlentity = iv_lentity
        AND zid_step = iv_id_step.

" GET_DESTINATION (ZCL_AFC_TASK_CHECKER) — legge tutta la riga, usa solo zdestination
SELECT SINGLE * INTO @DATA(ls_conn)
  FROM zafc_conn
 WHERE zid_system = @is_cust-zid_system.
IF sy-subrc EQ 0.
  ev_dest = ls_conn-zdestination.
ENDIF.
```

### Fix proposto

```abap
" GET_CUSTOMIZING_STEP — già torna l'intera struttura, qui il * è accettabile
" Lasciare invariato (ritorna TYPE ZAFC_STEP_CUST completo al chiamante).

" GET_DESTINATION (ZCL_AFC_TASK_CHECKER) — selezionare solo zdestination
SELECT SINGLE zdestination
  FROM zafc_conn
  INTO @ev_dest
  WHERE zid_system = @is_cust-zid_system.
```

**Nota**: `GET_TASK` e `GET_STEP` tornano l'intera struttura al chiamante — il `SELECT *` è appropriato lì. Il caso critico è `GET_DESTINATION` che legge tutto ma usa solo un campo.

---

## M1 — Consolidamento UPDATE in `UPDATE_STATO_STEP` {#m1}

**Oggetto**: `ZCL_AFC_DB=>UPDATE_STATO_STEP`  
**File**: `zcl_afc_db.clas.abap` righe 574–591  
**Priorità**: Media

### Problema

```abap
" CODICE ATTUALE — 3 UPDATE separati con logica condizionale
IF iv_stato_tec IS SUPPLIED AND iv_stato_log IS NOT SUPPLIED.
  UPDATE zafc_step SET zstato_tecnico = iv_stato_tec WHERE ...
ENDIF.

IF iv_stato_log IS SUPPLIED AND iv_stato_tec IS NOT SUPPLIED.
  UPDATE zafc_step SET zstato_logico = iv_stato_log WHERE ...
ENDIF.

IF iv_stato_log IS SUPPLIED AND iv_stato_tec IS SUPPLIED.
  UPDATE zafc_step SET zstato_logico = iv_stato_log zstato_tecnico = iv_stato_tec WHERE ...
ENDIF.
```

Tre statement UPDATE separati, tre round-trip DB potenziali.

### Fix proposto

```abap
" CODICE PROPOSTO — lettura + modifica campi + un solo UPDATE
METHOD update_stato_step.
  DATA(ls_step) = get_step( iv_id_transazione = iv_id_transazione iv_id_step = iv_id_step ).

  IF iv_stato_tec IS SUPPLIED.
    ls_step-zstato_tecnico = iv_stato_tec.
  ENDIF.
  IF iv_stato_log IS SUPPLIED.
    ls_step-zstato_logico = iv_stato_log.
  ENDIF.

  UPDATE zafc_step FROM ls_step.

  log( is_step    = ls_step
       iv_message = iv_log_message
       iv_ora     = sy-uzeit
       iv_data    = sy-datum ).
ENDMETHOD.
```

**Nota**: un SELECT aggiuntivo ma un solo UPDATE; più leggibile e manutenibile.

---

## M2 — Duplicazione locale/remoto in `CHECK_JOB_LOG` {#m2}

**Oggetto**: `ZCL_AFC_STEP=>CHECK_JOB_LOG`  
**File**: `zcl_afc_step.clas.abap` righe 152–172  
**Priorità**: Media

### Problema

```abap
" CODICE ATTUALE — stessa CALL FUNCTION duplicata
IF lv_dest IS NOT INITIAL.
  CALL FUNCTION 'Z_AFC_CHECK_JOB_LOG'
    DESTINATION lv_dest
    EXPORTING i_jobname = ... i_jobcount = ...
    IMPORTING e_status = ... e_message = ...
ELSE.
  CALL FUNCTION 'Z_AFC_CHECK_JOB_LOG'           " << identico senza DESTINATION
    EXPORTING i_jobname = ... i_jobcount = ...
    IMPORTING e_status = ... e_message = ...
ENDIF.
```

Pattern IF-DESTINATION ripetuto anche in `CHECK_JOB_STATUS`, `CHECK_CHAIN_STATUS` di `ZCL_AFC_TASK_CHECKER`.

### Fix proposto

```abap
" CODICE PROPOSTO — un solo CALL FUNCTION con DESTINATION condizionale
IF lv_dest IS NOT INITIAL.
  CALL FUNCTION 'Z_AFC_CHECK_JOB_LOG' DESTINATION lv_dest
    EXPORTING i_jobname  = as_afc_step-zjobname
              i_jobcount = as_afc_step-zjobcount
    IMPORTING e_status   = lv_status
              e_message  = lv_message.
ELSE.
  CALL FUNCTION 'Z_AFC_CHECK_JOB_LOG'
    EXPORTING i_jobname  = as_afc_step-zjobname
              i_jobcount = as_afc_step-zjobcount
    IMPORTING e_status   = lv_status
              e_message  = lv_message.
ENDIF.
```

**Nota**: purtroppo ABAP non supporta DESTINATION dinamico come variabile in `CALL FUNCTION` classico. Il pattern if/else è obbligatorio per RFC locale vs remoto. La miglioria qui è solo di leggibilità (indentazione uniforme, nomi parametri espliciti). Per eliminare davvero la duplicazione serve incapsulare in un metodo helper.

---

## M3 — Duplicazione `IF iv_dest IS NOT INITIAL` in ZCL_AFC_TASK_CHECKER {#m3}

**Oggetto**: `ZCL_AFC_TASK_CHECKER=>CHECK_JOB_STATUS`, `CHECK_CHAIN_STATUS`  
**File**: `zcl_afc_task_checker.clas.abap`  
**Priorità**: Media

### Problema

Identico pattern in tre metodi — `check_job_status` (righe 137–151), `check_chain_status` (righe 76–89):

```abap
IF iv_dest IS NOT INITIAL.
  CALL FUNCTION 'Z_AFC_CHECK_...' DESTINATION iv_dest
    EXPORTING ... IMPORTING e_status = lv_status.
ELSE.
  CALL FUNCTION 'Z_AFC_CHECK_...'
    EXPORTING ... IMPORTING e_status = lv_status.
ENDIF.
```

### Fix proposto

Aggiungere macro ABAP o metodo di dispatch (il pattern if/else con DESTINATION è obbligatorio in ABAP, ma si può ridurre la duplicazione con una struttura comune). Il refactoring principale è uniformare la gestione del risultato:

```abap
" CODICE PROPOSTO — check_job_status migliorato
IF lv_status IS NOT INITIAL.
  iv_step->update_stato_tecnico( iv_afc_stato_tech = lv_status ).
ENDIF.
```

Elimina anche il blocco `IF lv_status IS INITIAL. ELSE. ... ENDIF.` invertito (righe 154–158):

```abap
" CODICE ATTUALE — if vuoto anti-pattern
IF lv_status IS INITIAL.

ELSE.
  iv_step->update_stato_tecnico( iv_afc_stato_tech = lv_status ).
ENDIF.
```

---

## M4 — Dichiarazioni dentro LOOP in `EXEC_SQL` {#m4}

**Oggetto**: `ZCL_AFC_QUERY=>EXEC_SQL`  
**File**: `zcl_afc_query.clas.abap` righe 275–301  
**Priorità**: Media

### Problema

```abap
" CODICE ATTUALE — DATA dichiarate dentro LOOP (valore accumulato tra iterazioni)
LOOP AT <lt_data> ASSIGNING FIELD-SYMBOL(<ls_row>).
  ADD 1 TO lv_record.
  DATA ls_esito TYPE zafc_query_esiti.   " <<< dichiarazione dentro loop
  CLEAR ls_esito.                         " il CLEAR compensa il problema
  ls_esito-zid_run    = iv_run_id.
  ...
  DATA(lo_struct) = CAST cl_abap_structdescr( ... ).  " <<< inline DATA nel loop
  DATA lv_idx TYPE i.                    " <<< dichiarazione dentro loop
  CLEAR lv_idx.                           " il CLEAR compensa il problema
  LOOP AT lo_struct->components INTO DATA(ls_comp).
    ADD 1 TO lv_idx.
    ...
  ENDLOOP.
  INSERT zafc_query_esiti FROM ls_esito.
  CLEAR: lv_idx.  " doppio CLEAR su lv_idx (ridondante)
ENDLOOP.
```

In ABAP le dichiarazioni `DATA` dentro un LOOP non creano nuove variabili a ogni iterazione — la variabile è statica nello stack del metodo. I `CLEAR` espliciti compensano il problema ma rendono il codice fragile: se qualcuno rimuove un `CLEAR` il bug si manifesta silenziosamente.

### Fix proposto

```abap
" CODICE PROPOSTO — dichiarazioni fuori dal loop
DATA ls_esito TYPE zafc_query_esiti.
DATA lo_struct TYPE REF TO cl_abap_structdescr.
DATA lv_idx    TYPE i.

LOOP AT <lt_data> ASSIGNING FIELD-SYMBOL(<ls_row>).
  ADD 1 TO lv_record.
  CLEAR ls_esito.
  ls_esito-zid_run    = iv_run_id.
  ls_esito-zid_record = lv_record.

  lo_struct = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data( <ls_row> ) ).
  lv_idx = 0.

  LOOP AT lo_struct->components INTO DATA(ls_comp).
    ADD 1 TO lv_idx.
    IF lv_idx > 10.
      EXIT.
    ENDIF.
    ASSIGN COMPONENT ls_comp-name OF STRUCTURE <ls_row> TO FIELD-SYMBOL(<fv_col>).
    IF sy-subrc = 0.
      DATA(lv_campo) = |CAMPO{ lv_idx WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
      ASSIGN COMPONENT lv_campo OF STRUCTURE ls_esito TO FIELD-SYMBOL(<fc>).
      IF sy-subrc = 0.
        <fc> = CONV char255( <fv_col> ).
      ENDIF.
    ENDIF.
  ENDLOOP.

  INSERT zafc_query_esiti FROM ls_esito.
ENDLOOP.
COMMIT WORK.
```

---

## M5 — Classe `ZCL_AFC_NOTIFICATION` completamente vuota {#m5}

**Oggetto**: `ZCL_AFC_NOTIFICATION`  
**Priorità**: Media  
**Decisione richiesta**: implementare o eliminare

### Problema

La classe ha due metodi dichiarati (`ADD_EMAIL_BODY_LINE`, `SEND_MAIL`) entrambi senza implementazione. Nel frattempo `ZCL_AFC_STEP_EXECUTOR=>SEND_MAIL` duplica la stessa logica.

### Opzioni

**Opzione A**: Implementare `ZCL_AFC_NOTIFICATION` spostando la logica da `ZCL_AFC_STEP_EXECUTOR=>SEND_MAIL`. La classe è già progettata per questo.

**Opzione B**: Eliminare `ZCL_AFC_NOTIFICATION` (classe placeholder) e tenere il codice in `ZCL_AFC_STEP_EXECUTOR`.

**Raccomandazione**: Opzione A — spostare la logica email in `ZCL_AFC_NOTIFICATION` è la scelta architetturalmente corretta e consente di centrare lì anche il fix Q5 (rimozione hardcoding email).

---

## M6 — Copia ripetuta di `lt_step` in `UPDATE_STATO_TASK_FROM_STEP` {#m6}

**Oggetto**: `ZCL_AFC_DB=>UPDATE_STATO_TASK_FROM_STEP`  
**File**: `zcl_afc_db.clas.abap` righe 632–637  
**Priorità**: Bassa

### Problema

```abap
" CODICE ATTUALE — lt_step copiata 3 volte + DELETE WHERE
DATA(lt_step_new)    = lt_step.
DELETE lt_step_new    WHERE zstato_logico <> cv_log_new.
DATA(lt_step_comp)   = lt_step.
DELETE lt_step_comp   WHERE zstato_logico <> cv_log_completed.
DATA(lt_step_comp_w) = lt_step.
DELETE lt_step_comp_w WHERE zstato_logico <> cv_log_comp_wrg.
```

Tre copie complete della tabella step + tre scan per DELETE. Con tabelle grandi è inefficiente.

### Fix proposto

```abap
" CODICE PROPOSTO — conteggi inline con REDUCE
DATA(lv_cnt_new)    = REDUCE i( INIT n = 0 FOR ls IN lt_step
                                WHERE ( zstato_logico = cv_log_new ) NEXT n = n + 1 ).
DATA(lv_cnt_comp)   = REDUCE i( INIT n = 0 FOR ls IN lt_step
                                WHERE ( zstato_logico = cv_log_completed ) NEXT n = n + 1 ).
DATA(lv_cnt_comp_w) = REDUCE i( INIT n = 0 FOR ls IN lt_step
                                WHERE ( zstato_logico = cv_log_comp_wrg ) NEXT n = n + 1 ).
DATA(lv_total)      = lines( lt_step ).

" Sostituire poi le condizioni:
" lines( lt_step_new ) = lines( lt_step )  →  lv_cnt_new = lv_total
" lines( lt_step_comp_w ) + lines( lt_step_comp ) = lines( lt_step )  →  lv_cnt_comp_w + lv_cnt_comp = lv_total
" lt_step_comp_w IS NOT INITIAL  →  lv_cnt_comp_w > 0
```

---

## R1 — Eccezioni generiche `cx_root` ovunque {#r1}

**Oggetti**: tutte le classi  
**Priorità**: Media  
**Stato**: Da valutare — impatto architetturale

### Problema

```abap
" Pattern ricorrente
CATCH cx_root.
  RAISE ex_inert_task.
```

`cx_root` cattura qualsiasi eccezione, incluse quelle di sistema (`cx_sy_no_handler`, errori di memoria). Nasconde bug invece di gestirli.

### Fix proposto

Creare eccezione custom `ZCX_AFC_ERROR` con testi di messaggio e usarla sistematicamente:

```abap
" Eccezione specifica
CATCH cx_sy_sql_error cx_db_error INTO DATA(lx).
  RAISE EXCEPTION NEW zcx_afc_error( textid = zcx_afc_error=>insert_failed
                                      previous = lx ).
```

**Nota**: questa è una modifica architetturale che impatta tutte le classi. Valutare se il ritorno è proporzionato all'effort.

---

## R2 — Codice BW su sistema S/4HANA {#r2}

**Oggetti**: `ZCL_AFC_STEP_EXECUTOR`, FM in ZAFC_UTILS  
**Priorità**: Alta  
**Stato**: Da verificare con il cliente

### Componenti BW-specifici

| Componente | Dove usato | Rischio |
|-----------|-----------|---------|
| `RSPC_API_CHAIN_START` | `ZCL_AFC_STEP_EXECUTOR=>EXECUTE_CHAIN` | Non esiste su S/4 puro |
| `CL_RSBK_DTP` | `Z_AFC_START_DTP` | Non esiste su S/4 puro |
| `CL_RSBK_REQUEST` | `Z_AFC_CHECK_DTP_STAT` | Non esiste su S/4 puro |
| `ZAFC_PAPM_RUN` | Step type `PAPM` | Non standard |
| `Z_AFC_CHECK_CHAIN_STAT` | `ZCL_AFC_TASK_CHECKER` | Usa RSPC |
| `Z_AFC_CHECK_PAPM_RUN_STAT` | `ZCL_AFC_TASK_CHECKER` | Non standard |

### Azioni richieste

1. **Verificare**: S4D ha un layer BW embedded (BW4HANA integrato)?
2. **Se sì**: il codice può restare, ma verificare che le classi `CL_RSBK_*` siano presenti.
3. **Se no**: questi step type (`CHAIN`, `DTP`, `PAPM`) genereranno errore runtime. Valutare:
   - Disabilitare i type non supportati con check `z_step_type NOT IN ('CHAIN','DTP','PAPM')`
   - O rimuovere il codice morto.

---

## R3 — `REUSE_ALV_*` deprecato in ZAFC_DASHBOARD {#r3}

**Oggetto**: Include `ZAFC_DASHBOARD_CLASS`  
**File**: `zafc_dashboard_class.prog.abap` righe 206–254  
**Priorità**: Media  
**Stato**: Pronto per scrittura su SAP

### Problema

```abap
" CODICE ATTUALE — FM deprecati
CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
  EXPORTING i_structure_name = 'ZAFC_LOG'
  CHANGING  ct_fieldcat      = gt_fcat_log.

CALL FUNCTION 'REUSE_ALV_POPUP_TO_SELECT'
  EXPORTING i_title      = 'Messaggi di LOG'
            i_tabname    = 'LT_LOG'
            it_fieldcat  = gt_fcat_log
            ...
  TABLES    t_outtab     = lt_log.
```

`REUSE_ALV_*` è deprecato da ABAP 7.40. Il programma principale usa già `CL_GUI_ALV_GRID` per il display principale; il popup LOG è l'unico posto dove ancora si usano le REUSE.

### Fix proposto

```abap
" CODICE PROPOSTO — popup con CL_SALV_TABLE
DATA lo_salv TYPE REF TO cl_salv_table.

TRY.
    cl_salv_table=>factory(
      IMPORTING r_salv_table = lo_salv
      CHANGING  t_table      = lt_log ).
    lo_salv->get_display_settings( )->set_list_header( 'Messaggi di LOG' ).
    lo_salv->display( ).
  CATCH cx_salv_msg.
ENDTRY.
```

Benefici: nessun FM deprecato, fieldcat generato automaticamente da struttura ZAFC_LOG, finestra modale nativa CL_SALV_TABLE.

---

## Riepilogo — Sequenza di applicazione raccomandata

### Fase 1 — Bug critici (applicare subito)
1. **Q2** — Doppio `create_task` → doppio insert task
2. **Q8** — `CAN_START_BATCH` ignora parametro percentuale

### Fase 2 — Bug non critici e dead code
3. **Q3** — CHECK tautologico in `UPDATE_STATO_STEP`
4. **Q4** — `CREATE OBJECT` → `NEW #()`

### Fase 3 — Dopo decisione utente
5. **Q1** — Race condition LOG (decidere: number range o GUID)
6. **Q5** — Email hardcoded (decidere: nuova tabella o parametro)

### Fase 4 — Miglioramenti medi
7. **Q9** — `SELECT SINGLE *` → campi specifici
8. **M1** — UPDATE consolidato
9. **M3** — IF vuoto anti-pattern
10. **M4** — Dichiarazioni dentro LOOP
11. **R3** — REUSE_ALV → CL_SALV_TABLE

### Fase 5 — Valutare con cliente
12. **R2** — Codice BW su S/4HANA
13. **Q7** — Include legacy (verificare se usato)
14. **M5** — ZCL_AFC_NOTIFICATION (implementare o eliminare)
15. **R1** — Eccezioni custom ZCX_AFC_ERROR
16. **M2**, **M6** — Ottimizzazioni minori
