# Genera RAP Stack Completo

Genera un intero stack RAP (Restful ABAP Programming) a partire da una tabella esistente, usando il generatore Eclipse ADT MCP.

## Cosa genera

Il generatore `x-ui-service` crea in automatico fino a 9 oggetti:
1. **CDS Interface View** (ZI_) — vista base con tutti i campi
2. **CDS Projection View** (ZC_) — vista consumption per UI
3. **Metadata Extension** — annotations UI (lineItem, identification, facet)
4. **Behavior Definition** (managed/unmanaged) — operazioni CRUD + draft
5. **Behavior Implementation** — classe con logica custom
6. **Draft Table** — tabella per gestione bozze
7. **Service Definition** (ZSD_) — espone la CDS
8. **Service Binding** (ZSB_) — endpoint OData V2/V4

## Workflow

1. Chiedi all'utente (se non specificato):
   - Nome tabella sorgente (es. ZTRAVELAG, ZORDER_HEADER)
   - Package
   - Prefisso oggetti (es. Z_TRAVEL, ZMM_ORDER)
   - Tipo: `x-ui-service` (Fiori UI completa) o `webapi-service` (solo API)
   - Comportamento: managed (standard) o unmanaged (custom logic)
   - Draft: si/no

2. Usa `abap_generators-list_generators` per confermare generatori disponibili

3. Usa `abap_generators-get_schema` con:
   - generatorId (es. "x-ui-service")
   - packageName
   - referencedObjectType: "TABL"
   - referencedObjectName: nome tabella

4. Mostra lo schema all'utente e proponi i valori per ogni campo

5. Se package != $TMP:
   - `abap_transport-get` con objectName=packageName, objectType='DEVC/K'
   - Chiedi TR all'utente

6. **CHIEDI CONFERMA** — mostra riepilogo di tutti gli oggetti che verranno creati

7. `abap_generators-generate_objects` con il JSON content compilato

8. `abap_activate_objects` per attivare tutto

9. `abap_business_services-fetch_services` per verificare il service binding

10. Se OData V4: controlla `isPublished`
    - Se false → AVVISA: "Il service binding va pubblicato manualmente in Eclipse (tasto destro → Publish)"
    - Se true → `fetch_service_information` per mostrare URL e entity set

## Prerequisiti
- La tabella di riferimento DEVE esistere e essere attivata
- Package deve esistere
- TR necessaria per package != $TMP

## Post-generazione
- Suggerisci di aggiungere validazioni nel behavior (VALIDATION)
- Suggerisci azioni custom (ACTION)
- Suggerisci determinations per campi calcolati
- Proponi `atc_run` per quality check sugli oggetti generati
- Proponi `run_unit_tests` se ci sono test class

## Regole
- referencedObjectType DEVE essere "TABL"
- Mai generare senza conferma esplicita
- Mostrare SEMPRE riepilogo oggetti prima della generazione
- Dopo generazione verificare SEMPRE il service binding
- Se errore: mostrare il messaggio e suggerire correzione
