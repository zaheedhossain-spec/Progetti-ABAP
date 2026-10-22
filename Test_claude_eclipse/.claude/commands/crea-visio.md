# Review e Quality Check (ATC + Unit Test)

Esegui un ciclo completo di quality check su oggetti ABAP: ATC, fix automatici, unit test.

## Workflow

1. Chiedi all'utente:
   - Quali oggetti controllare (nome + tipo: CLAS, PROG, DDLS, INTF, FUGR)
   - Oppure: "controlla tutto il transport UIAK900XXX"

2. **Se oggetti specifici:**
   - `abap_atc_run` con objects=[{name:"ZOGGETTO", type:"TIPO"}]
   - Attendi worklistId

3. **Se transport:**
   - `abap_transport-unifiedDifference` → mostra diff per code review
   - Identifica gli oggetti nel transport
   - `abap_atc_run` sugli oggetti trovati

4. `abap_atc_get_result` — poll fino a completamento
   - Mostra risultati: numero finding per priorità (1=errore, 2=warning, 3=info)

5. **Se finding trovati:**
   - Chiedi: "Vuoi applicare i fix automatici (deterministici) o i fix AI (Joule)?"
   - **Fix deterministici** (veloci, sicuri):
     - `abap_atc_execute_deterministic_quickfixes` (worklistId, destination, transportId)
   - **Fix AI** (più intelligenti, asincroni):
     - `abap_atc_apply_ai_fix` (worklistId, destination, transportId)
     - Poll con `abap_atc_get_ai_fix_result` fino a completamento

6. Dopo i fix:
   - `abap_activate_objects` → riattiva oggetti modificati
   - `abap_atc_run` → ri-esegui ATC per confermare
   - Se ancora finding → loop (max 3 iterazioni)

7. **Unit tests:**
   - `abap_run_unit_tests` sugli oggetti
   - Mostra risultati (pass/fail/skip)
   - Se fallimenti: analizza e suggerisci correzioni

8. **Report finale:**
   - Riepilogo: oggetti controllati, finding iniziali, fix applicati, finding residui, test results
   - Se tutto pulito: "Quality gate superato — pronto per rilascio"

## Opzioni ATC
- `checkVariant`: variante ATC da usare (default del sistema se non specificata)
- `activateAfterFix: true` per attivare automaticamente dopo i fix
- `useComments: false` di default (no commenti nel sorgente)
- `useAuthor: false` di default

## Regole
- Mostrare SEMPRE i risultati ATC prima di applicare fix
- Chiedere conferma prima di applicare fix AI
- I quickfix deterministici sono sicuri — si possono applicare senza review dettagliato
- I fix AI vanno rivisti — mostrare cosa è cambiato
- Mai rilasciare un transport senza ATC pulito + unit test verdi
- Transport necessario per i fix se oggetti non in $TMP
