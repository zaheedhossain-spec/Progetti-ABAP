# CLAUDE.md — Progetto Eclipse ADT MCP

## Sistema

- **Destinazione**: S4D_100_z.hossain_it
- **Server MCP**: Eclipse ADT nativo (http, localhost:2234)
- **Tool disponibili**: 20 (creazione, generazione RAP, ATC, unit test, transport, attivazione)
- **Limitazione principale**: NO read/write sorgente diretto — solo creazione e quality

## Regole MCP Eclipse

### Flusso obbligatorio creazione oggetti
1. `get_all_creatable_objects` → identifica tipo
2. `get_object_type_details` → campi richiesti
3. `run_validation` → valida PRIMA di creare
4. `transport-get` → chiedi TR all'utente (skip solo per $TMP)
5. `create_object` → crea
6. `activate_objects` → attiva
7. `atc_run` → quality check

### Flusso RAP Generator
1. `list_generators` → scegli generatore
2. `get_schema` → schema con tutti i campi
3. `transport-get` → TR (obbligatoria per package != $TMP)
4. `generate_objects` → genera stack completo
5. `activate_objects` → attiva tutto
6. `fetch_services` → verifica service binding
7. Se V4 e `isPublished=false` → STOP, avvisa utente di pubblicare in Eclipse

### Flusso ATC + Fix
1. `atc_run` → lancia check (restituisce worklistId)
2. `atc_get_result` → attendi completamento, leggi finding per priorità
3. Per fix: `execute_deterministic_quickfixes` (sincroni) oppure `apply_ai_fix` (asincrono, Joule)
4. Se AI fix: poll con `get_ai_fix_result` fino a completamento
5. `activate_objects` → riattiva dopo fix
6. `atc_run` di nuovo → conferma 0 finding (loop se necessario)

### Transport
- `transport-get` SEMPRE prima di creare oggetti (valida package + lista TR esistenti)
- Mai auto-selezionare un TR — CHIEDERE all'utente
- `transport-create` solo se l'utente vuole una nuova TR
- `transport-unifiedDifference` per code review (paginato, usa next_cursor)

## Regole di sviluppo ABAP

### Naming convention
- Programmi: `Z` + modulo + `_` + nome (es. ZMM_STOCK_REPORT, ZFI_CLOSE_ITEMS)
- Classi: `ZCL_` + modulo + `_` + nome (es. ZCL_SD_ORDER_HANDLER)
- Interfacce: `ZIF_` + modulo + `_` + nome
- CDS View Entity: `ZI_` (interface) o `ZC_` (consumption) + nome (es. ZI_SALESORDER, ZC_SALESORDER)
- Metadata Extension: `ZC_` + nome + `_ME`
- Behavior: stesso nome della CDS root entity
- Service Definition: `ZSD_` + nome
- Service Binding: `ZSB_` + nome + `_O4` (V4) o `_O2` (V2)

### Stile codice (da rispettare in creazione)
- Inline declarations: `DATA(lv_var)`, `FIELD-SYMBOL(<fs>)`
- Host variables: `SELECT ... INTO TABLE @DATA(lt_result)`
- No SELECT * — sempre elencare campi
- LOOP AT ... ASSIGNING FIELD-SYMBOL(<fs>)
- String template: `|Testo { lv_var } altro|`
- NEW/VALUE/CORRESPONDING per costruttori
- CL_SALV_TABLE per ALV, no REUSE_ALV_*
- No PERFORM/FORM — solo metodi

### CDS View Entity — Pattern standard
```sql
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Descrizione'
@Metadata.allowExtensions: true
define view entity ZI_NOME
  as select from tabella1
  association [0..1] to tabella2 as _Assoc on _Assoc.campo = tabella1.campo
{
  key campo1,
      campo2,
      @Semantics.amount.currencyCode: 'valuta'
      importo,
      _Assoc
}
```

### Report — Pattern standard
```abap
REPORT z[modulo]_[nome].

" Selection screen
PARAMETERS: p_param TYPE tipo.
SELECT-OPTIONS: s_range FOR tabella-campo.

" Main logic in local class
CLASS lcl_main DEFINITION.
  PUBLIC SECTION.
    METHODS: execute.
  PRIVATE SECTION.
    DATA: mt_data TYPE STANDARD TABLE OF tipo.
    METHODS: select_data,
             process_data,
             display_alv.
ENDCLASS.

CLASS lcl_main IMPLEMENTATION.
  METHOD execute.
    select_data( ).
    process_data( ).
    display_alv( ).
  ENDMETHOD.
  " ...
ENDCLASS.

START-OF-SELECTION.
  NEW lcl_main( )->execute( ).
```

### Classe — Pattern standard
```abap
CLASS zcl_[modulo]_[nome] DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.  " se serve esecuzione console
    METHODS execute
      IMPORTING iv_param TYPE tipo
      RETURNING VALUE(rt_result) TYPE tipo_tabella
      RAISING   zcx_[modulo]_error.
  PRIVATE SECTION.
    METHODS select_data RETURNING VALUE(rt_data) TYPE tipo_tabella.
ENDCLASS.
```

## Debugging e Bug Fixing (senza read_source)

Dato che il plugin Eclipse NON ha tool di lettura sorgente:

### Per analizzare un bug
1. Chiedi all'utente di **incollare** il codice rilevante nella chat
2. Oppure chiedi di **copiare da Eclipse** il sorgente (Ctrl+A, Ctrl+C)
3. Analizza, proponi fix
4. Se l'oggetto è in una TR: usa `transport-unifiedDifference` per vedere il diff recente

### Per verificare qualità dopo fix manuale
1. L'utente applica il fix in Eclipse
2. `activate_objects` → attiva
3. `run_unit_tests` → verifica test
4. `atc_run` → quality gate

### Per creare test unitari
1. `get_object_type_details` per tipo CLAS/TCL (test class)
2. `create_object` → crea la test class
3. L'utente copia il sorgente dei test

## Cosa chiedere all'utente

- **Package**: sempre chiedere prima di creare ($TMP per test, Z* per rilascio)
- **Transport**: mai auto-selezionare, sempre proporre lista da `transport-get`
- **Conferma scrittura**: mai creare/attivare senza ok esplicito
- **Sorgente per debug**: chiedere di incollare il codice se serve analisi
