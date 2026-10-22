# Claude Code: Eclipse ADT vs VS Code — Confronto

## Architettura

| | Eclipse ADT + MCP Server | VS Code + MCP Python (stdio) |
|---|---|---|
| **Connessione SAP** | Riusa sessione Eclipse (già autenticata) | Diretta via REST ADT (credenziali in `.env`) |
| **Protocollo MCP** | HTTP Streamable (`localhost:2234/mcp`) | Stdio (subprocess Python) |
| **Dipendenze** | Solo Eclipse con plugin MCP | Python + librerie (`fastmcp`, `requests`) |
| **Eclipse richiesto** | Si, deve restare aperto | No, completamente indipendente |
| **Token** | Cambia ad ogni riavvio server | Non necessario |
| **Tool disponibili** | 20 (set completo ADT nativo) | Dipende dall'implementazione custom |

---

## Creazione oggetti

| Operazione | Eclipse ADT | VS Code |
|---|---|---|
| Creare una classe | Tool `create_class` — package, superclass, interfacce | Tool `create_class` (se implementato) |
| Creare un report | Tool `create_program` — tipo executable/include/modulePool | Tool `write_program_source` (se implementato) |
| Creare un FM | Tool `create_function_module` — dentro un FG esistente | Tipicamente non supportato |
| Creare CDS View | Potenzialmente supportato via ADT | Non implementato nel server Python |
| Transport Request | Tool `create_transport_request` + assegnazione automatica | Tool `get_transport_requests` (solo lettura) |

**Vantaggio Eclipse**: set completo di creazione oggetti, come faresti dall'IDE.
**Vantaggio VS Code**: nessuno per la creazione — dipende da cosa hai implementato nel server Python.

---

## Modifica codice

| Operazione | Eclipse ADT | VS Code |
|---|---|---|
| Leggere sorgente | `read_class_source`, `read_program_source`, `read_cds_view` | `read_class_source`, `read_program_source` |
| Scrivere sorgente | `write_class_source` con lock automatico | `lock` → `write` → `unlock` (manuale) |
| Lock/Unlock | Gestito automaticamente dal tool write | Tre chiamate separate necessarie |
| Activate | Tool `activate_object` | Tool `activate_object` |
| Include classi | `read_class_includes` (locals, testclasses, macros) | `read_class_includes` |

**Vantaggio Eclipse**: lock automatico integrato nel write — meno passaggi, meno rischio di lock orfani.
**Vantaggio VS Code**: controllo granulare del lock (utile per debug di conflitti).

---

## Debug e Quality

| Operazione | Eclipse ADT | VS Code |
|---|---|---|
| Syntax check | Tool `check_syntax` | Tool `check_syntax` |
| ATC (ABAP Test Cockpit) | Tool `run_atc_checks` — run completo con variante | Non implementato |
| ABAP Unit test | Tool `run_unit_tests` | Non implementato |
| Where-Used | Tool `where_used` | Non implementato |
| SQL Console | Tool `execute_sql` (max 1000 righe) | Tool `execute_sql` |
| Debug interattivo | **NO** — il debug resta in Eclipse GUI | **NO** — nessun supporto debug |

**Vantaggio Eclipse**: ATC, Unit tests e Where-Used disponibili direttamente da Claude.
**Vantaggio VS Code**: nessuno per quality/debug.

> **Nota**: il debug interattivo ABAP (breakpoint, step-into, inspect variabili) non è supportato da nessuno dei due — devi usare Eclipse ADT direttamente per quello.

---

## Report ABAP (ALV, liste)

| Fase | Eclipse ADT | VS Code |
|---|---|---|
| Creare report | `create_program` + `write_program_source` | Solo `write_program_source` (se esiste già) |
| Modificare report | `read_program_source` → modifica → `write_program_source` | Idem |
| Eseguire report | **NO** — nessun tool per SE38/esecuzione | **NO** |
| Vedere output ALV | **NO** — l'output è in SAP GUI | **NO** |
| Syntax check | Si | Si |
| Attivare | Si | Si |
| Testare con ATC | Si | No |

**Per i report**: entrambi permettono di scrivere e attivare. Nessuno dei due può eseguire il report o mostrare l'output — per quello serve SAP GUI o Eclipse Run As.

---

## Workflow tipico a confronto

### Eclipse ADT + Claude Code (terminale)

```
1. Apri Eclipse → connettiti a SAP → abilita MCP Server
2. Apri terminale → cd progetto → claude
3. "Crea una classe ZCL_MY_HANDLER con metodo EXECUTE"
4. Claude: create_class → write_class_source → check_syntax → activate_object
5. "Esegui i test unitari"
6. Claude: run_unit_tests → mostra risultati
7. "Controlla ATC"
8. Claude: run_atc_checks → suggerisce fix
```

### VS Code + Claude Code (integrato)

```
1. Apri VS Code nella cartella progetto (server Python parte in automatico)
2. "Leggi la classe ZCL_MY_HANDLER e aggiungi gestione errori"
3. Claude: read_class_source → lock → write_class_source → unlock → activate
4. "Controlla la sintassi"
5. Claude: check_syntax
6. Per ATC/Unit test → devi andare in Eclipse o SE80
```

---

## Pro e Contro — Riepilogo

### Eclipse ADT

| Pro | Contro |
|---|---|
| 20 tool completi (ATC, Unit test, Where-Used, CDS) | Eclipse deve restare aperto |
| Lock automatico nelle write | Token cambia ad ogni riavvio |
| Stessa sessione di sviluppo | Più pesante (Eclipse + terminale) |
| Supporto creazione oggetti completo | Non funziona in remoto senza tunnel |
| Mantenuto da SAP (aggiornamenti automatici) | Dipende dal plugin Eclipse (versione ADT 2024+) |

### VS Code (server Python custom)

| Pro | Contro |
|---|---|
| Indipendente da Eclipse | Set tool limitato (solo quelli implementati) |
| Funziona standalone (anche senza IDE aperto) | Credenziali in chiaro nel `.env` |
| Controllo totale sull'implementazione | Manutenzione manuale del server |
| Leggero (solo Python + Claude Code) | No ATC, no Unit test, no Where-Used |
| Parte automaticamente con VS Code | Lock manuale a 3 step |

---

## Quando usare cosa

| Scenario | Scelta consigliata |
|---|---|
| Sviluppo completo (crea + scrivi + testa + rilascia) | **Eclipse** |
| Quick fix / lettura codice da remoto | **VS Code** (non serve Eclipse) |
| Code review con ATC | **Eclipse** |
| Prototipazione rapida in $TMP | Entrambi vanno bene |
| Lavoro offline / fuori rete SAP | Nessuno (serve connessione SAP) |
| Debug ABAP | **Eclipse diretto** (nessun MCP supporta debug) |
| Ambiente leggero / basse risorse | **VS Code** |
| CI/CD / automazione | **VS Code** (non richiede GUI) |

---

## Conclusione

**Eclipse ADT** è la scelta migliore per sviluppo ABAP completo con Claude Code — hai tutti i tool, il lock automatico, e puoi fare il ciclo completo (crea → scrivi → testa → attiva → rilascia) senza uscire dal flusso AI.

**VS Code** è ideale quando non hai Eclipse disponibile, lavori da remoto, o ti serve solo leggere/modificare codice esistente senza il ciclo completo di quality check.

La configurazione ideale: **entrambi configurati**, usi Eclipse per il lavoro strutturato e VS Code per interventi rapidi.
