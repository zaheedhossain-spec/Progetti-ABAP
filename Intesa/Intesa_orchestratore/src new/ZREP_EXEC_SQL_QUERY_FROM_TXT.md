# Analisi — ZREP_EXEC_SQL_QUERY_FROM_TXT

**Data analisi**: 2026-10-12  
**Stato**: analisi completata, nessuna modifica applicata

---

## Cosa fa

Report di utilità per **eseguire SQL arbitrario** (via `ZCL_DB_MANAGER=>RUN_SQL`) leggendo lo script da tre sorgenti selezionabili:

| Radio button | Sorgente | Come funziona |
|---|---|---|
| `rb_file` | File su server | Legge da path filesystem (`/usr/sap/trans/SAPH0/SDI_File/`) via `OPEN DATASET` |
| `rb_tab` | Tabella `ZTB_SCRIPT_TB` | `SELECT SINGLE zscript_sql WHERE znome_file = p_file` |
| `rb_so10` | Testo SO10 | `READ_TEXT` con ID `ZQRY`, object `TEXT`, lingua `I` |

---

## Oggetti coinvolti

- **Report principale**: `ZREP_EXEC_SQL_QUERY_FROM_TXT`
- **Include TOP**: `ZREP_EXEC_QUERY_FROM_TXT_TOP` — variabili globali (`gv_exit`, `gv_sql_string`, costante `ca_pat`)
- **Classe esecutore**: `ZCL_DB_MANAGER=>RUN_SQL` — esegue il SQL ricevuto
- **Tabella script**: `ZTB_SCRIPT_TB` (campo chiave: `ZNOME_FILE`, campo SQL: `ZSCRIPT_SQL`)
- **Testi SO10**: object `TEXT`, ID `ZQRY`, lingua `I`

---

## Flusso di esecuzione

```
START-OF-SELECTION
  → MANDATORY_FIELD      — valida che p_file sia popolato se rb_file/rb_so10
  → read_text_file       — se rb_file: OPEN DATASET su p_path/p_file
    o read_script_from_table  — se rb_tab: SELECT da ZTB_SCRIPT_TB
    o read_script_from_so10   — se rb_so10: READ_TEXT con ID ZQRY
  → gv_sql_string popolato
  → EXECUTE_SQL_CODE     — chiama ZCL_DB_MANAGER=>RUN_SQL
  → output errori con WRITE_MESSAGE oppure "Query executed without errors"
```

---

## Osservazioni / problemi

### 1. Nessun controllo sul tipo di SQL
`RUN_SQL` esegue qualsiasi statement — `DELETE`, `UPDATE`, `DROP`, `INSERT`. Non c'è nessun filtro o whitelist. Chiunque abbia accesso al report può modificare dati su qualsiasi tabella.

### 2. `OPEN DATASET` legge dal server applicativo
Il path `/usr/sap/trans/SAPH0/SDI_File/` è hardcoded come default — funziona solo se il file è già sul server SAP. Non c'è upload dal PC locale.

### 3. SO10 usa lingua `'I'` hardcoded
```abap
LANGUAGE = 'I'  " solo italiano
```
Se il testo è salvato in un'altra lingua il `READ_TEXT` restituisce `not_found`.

### 4. FORM/PERFORM legacy
Tutto scritto con FORM/PERFORM — non coerente con le linee guida del progetto (usare metodi/classi).

### 5. `WRITE_MESSAGE` — gestione output rozza
Spezza il messaggio di errore a blocchi di 64 caratteri con offset manuale (`p_error_msg+lv_split(ca_len)`). Funziona ma è fragile se il messaggio è più corto del blocco.

### 6. Nessun log persistente
L'esito viene scritto solo a video con `WRITE`. Non c'è traccia in tabella di chi ha eseguito cosa e quando.

### 7. `cx_amdp_error` catturata ma non gestita correttamente
```abap
CATCH cx_amdp_error INTO DATA(amdp_error).
```
La catch è fuori dal blocco logico corretto — se `amdp_error` è BOUND viene stampato il testo lungo, ma gli errori SQL standard vanno in `et_error_msg`, non in questa eccezione.

---

## Prossimi passi (da decidere)

- [ ] Verificare cosa fa esattamente `ZCL_DB_MANAGER=>RUN_SQL`
- [ ] Valutare se aggiungere whitelist sui tipi SQL ammessi (solo SELECT?)
- [ ] Valutare log persistente delle esecuzioni
