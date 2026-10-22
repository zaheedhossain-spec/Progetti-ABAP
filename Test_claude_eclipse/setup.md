# ADT MCP Server — Guida Completa

## Cos'è

L'ADT MCP Server è un server **Model Context Protocol (MCP)** integrato in Eclipse ADT (ABAP Development Tools). Espone le funzionalità ADT del sistema SAP come tool standardizzati che qualsiasi AI coding assistant compatibile MCP (Claude Code, GitHub Copilot, Cursor, etc.) può invocare.

In pratica: Eclipse fa da **ponte** tra l'AI e il sistema SAP, riutilizzando la sessione ADT già autenticata.

## Architettura

```
┌─────────────┐     HTTP (Streamable)    ┌──────────────────┐       RFC/HTTPS       ┌────────────┐
│  Claude Code │  ────────────────────►  │  Eclipse ADT     │  ───────────────────►  │  SAP S/4   │
│  (MCP Client)│  localhost:2234/mcp     │  (MCP Server)    │   ADT REST APIs        │  HANA      │
└─────────────┘                          └──────────────────┘                        └────────────┘
```

- **Protocollo**: HTTP Streamable su `http://localhost:<porta>/mcp`
- **Tipo MCP**: `"type": "http"` (NON sse)
- **Autenticazione**: Bearer token generato automaticamente ad ogni avvio del server
- **Sessione SAP**: riutilizza la connessione Eclipse esistente (stessa utenza, stesso client)

## Configurazione

### Eclipse

1. **Window > Preferences > ABAP Development > Graphical Tools > MCP Server**
2. Spunta **"Enable ADT MCP Server"**
3. Configura la **porta** (es. 2234)
4. Prendi nota del **Token** generato automaticamente
5. Clicca **Apply** — il messaggio "ADT MCP Server started successfully" conferma l'avvio

### Claude Code (`.mcp.json` nella root del progetto)

```json
{
  "mcpServers": {
    "sap-adt-eclipse": {
      "type": "http",
      "url": "http://localhost:2234/mcp",
      "headers": {
        "Authorization": "Bearer <IL_TUO_TOKEN>"
      }
    }
  }
}
```

### Settings (`.claude/settings.local.json`)

```json
{
  "enableAllProjectMcpServers": true,
  "enabledMcpjsonServers": ["sap-adt-eclipse"]
}
```

Riavvia Claude Code per applicare.

---

## I 20 Tool Disponibili

### 1. Connessione e Destinazioni

| # | Tool | Cosa fa |
|---|---|---|
| 1 | `abap_list_destinations` | Lista le destinazioni ABAP disponibili (progetti Eclipse connessi) |

---

### 2. Creazione Oggetti ABAP

Workflow: **get_all_creatable_objects → get_object_type_details → run_validation → create_object**

| # | Tool | Cosa fa |
|---|---|---|
| 2 | `abap_creation-get_all_creatable_objects` | Lista tutti i tipi di oggetti ABAP creabili nel sistema (classi, interfacce, report, CDS, tabelle, etc.) |
| 3 | `abap_creation-get_object_type_details` | Dettagli e campi richiesti per creare un tipo specifico di oggetto |
| 4 | `abap_creation-run_validation` | Valida i dati prima della creazione (cattura errori senza scrivere) |
| 5 | `abap_creation-create_object` | Crea effettivamente l'oggetto nel sistema SAP |

**Esempio d'uso**: "Crea una classe ZCL_MY_HANDLER nel package $TMP"
→ Claude chiama in sequenza: get_all_creatable_objects → get_object_type_details (CLAS) → run_validation → create_object

---

### 3. Generatori RAP (Rapid Application Programming)

Workflow: **list_generators → get_schema → generate_objects**

| # | Tool | Cosa fa |
|---|---|---|
| 6 | `abap_generators-list_generators` | Lista i generatori disponibili (x-ui-service, webapi-service, etc.) |
| 7 | `abap_generators-get_schema` | Schema JSON del generatore (campi richiesti, opzioni) |
| 8 | `abap_generators-generate_objects` | Genera l'intero stack RAP (tabelle, CDS, behavior, service binding) in un colpo |

**Esempio d'uso**: "Genera un'app Fiori per gestire la tabella ZTRAVELAG"
→ Claude usa il generatore `x-ui-service` per creare: tabella DB → CDS View Entity → Behavior Definition → Service Definition → Service Binding

**Generatori tipici**:
- `x-ui-service` — Stack RAP completo per UI Fiori (il più usato)
- `webapi-service` — Solo API OData senza UI

---

### 4. Transport Management

| # | Tool | Cosa fa |
|---|---|---|
| 9 | `abap_transport-get` | Cerca transport request esistenti per un oggetto/package (validazioni incluse) |
| 10 | `abap_transport-create` | Crea una nuova transport request |
| 11 | `abap_transport-unifiedDifference` | Mostra il diff unificato di tutti gli oggetti in un transport (come `git diff`) |

**Esempio d'uso**: "Mostrami cosa c'è nel transport UIAK900123"
→ Claude chiama unifiedDifference e mostra tutte le modifiche

---

### 5. ATC (ABAP Test Cockpit) e AI Fix

| # | Tool | Cosa fa |
|---|---|---|
| 12 | `abap_atc_run` | Lancia un controllo ATC su oggetti specifici o un object set |
| 13 | `abap_atc_get_result` | Recupera i risultati di un run ATC (priorità, conteggio finding) |
| 14 | `abap_atc_execute_deterministic_quickfixes` | Applica fix automatici deterministici (quelli sicuri al 100%) |
| 15 | `abap_atc_apply_ai_fix` | Lancia Joule AI per proporre fix per ogni finding ATC |
| 16 | `abap_atc_get_ai_fix_result` | Controlla stato e risultato dei fix AI (job asincrono) |

**Esempio d'uso**: "Esegui ATC sulla classe ZCL_MY_CLASS e correggi i finding"
→ Claude: atc_run → get_result → se ci sono finding → apply_ai_fix o quickfixes

---

### 6. Unit Testing

| # | Tool | Cosa fa |
|---|---|---|
| 17 | `abap_run_unit_tests` | Esegue ABAP Unit tests su uno o più oggetti |

**Esempio d'uso**: "Lancia i test unitari della classe ZCL_MY_CLASS"

---

### 7. Attivazione

| # | Tool | Cosa fa |
|---|---|---|
| 18 | `abap_activate_objects` | Attiva uno o più oggetti ABAP (syntax check + generazione load) |

**Nota**: tutti i file devono essere salvati prima dell'attivazione.

---

### 8. Business Services (OData)

| # | Tool | Cosa fa |
|---|---|---|
| 19 | `abap_business_services-fetch_services` | Lista i servizi OData esposti da un service binding (versioni, metadata) |
| 20 | `abap_business_services-fetch_service_information` | Dettaglio di un servizio OData specifico (entity set, navigazioni, URL) |

**Esempio d'uso**: "Mostrami i servizi esposti dal service binding ZSB_TRAVEL"
→ Utile prima di generare un'app Fiori o per capire la struttura di un servizio esistente

---

## Workflow Completi

### Creare un report ABAP da zero

```
Tu: "Crea un report ZMM_STOCK_REPORT nel package $TMP che mostra le giacenze"
Claude:
  1. get_all_creatable_objects → identifica tipo PROG
  2. get_object_type_details → campi richiesti
  3. run_validation → verifica dati
  4. create_object → crea il report vuoto
  5. [scrive il codice ABAP completo]
  6. activate_objects → attiva
  7. atc_run → controlla qualità
```

### Generare un'app RAP completa

```
Tu: "Genera un'app Fiori per la tabella ZTRAVEL"
Claude:
  1. list_generators → sceglie x-ui-service
  2. get_schema → capisce i parametri
  3. transport-get → trova/crea TR
  4. generate_objects → genera tutto lo stack RAP
  5. activate_objects → attiva
  6. fetch_services → verifica il service binding
  7. fetch_service_information → URL e entity set
```

### Code review con ATC

```
Tu: "Controlla la qualità della classe ZCL_SALES_ORDER"
Claude:
  1. atc_run → lancia ATC
  2. atc_get_result → risultati
  3. Se ci sono finding:
     a. execute_deterministic_quickfixes → fix automatici sicuri
     b. apply_ai_fix → fix AI per quelli complessi
     c. get_ai_fix_result → verifica risultato
  4. activate_objects → riattiva
  5. run_unit_tests → verifica che i test passino
```

### Revisione transport prima del rilascio

```
Tu: "Cosa c'è nel transport UIAK900456? Fammi un review"
Claude:
  1. transport-unifiedDifference → mostra diff completo
  2. Analizza le modifiche
  3. atc_run → ATC sugli oggetti modificati
  4. run_unit_tests → test sugli oggetti
  5. Fornisce feedback
```

---

## Cosa NON puoi fare con questi tool

| Operazione | Perché manca | Alternativa |
|---|---|---|
| Leggere sorgente di un oggetto esistente | Non c'è un tool `read_*` dedicato | Usa Eclipse direttamente |
| Eseguire un report (SE38) | Nessun runtime execution | SAP GUI |
| Debug interattivo | Non supportabile via MCP | Eclipse debugger |
| Eseguire query SQL | Non c'è `execute_sql` | Eclipse SQL Console |
| Where-Used list | Non c'è `where_used` | Eclipse Ctrl+Shift+G |
| Scrivere/modificare sorgente | Non c'è `write_*` diretto | Usa Eclipse editor |
| Cercare oggetti nel repository | Non c'è `search_objects` | Eclipse Search (Ctrl+H) |

> **Importante**: questo set di 20 tool è focalizzato su **creazione, generazione, quality check e transport** — non sulla lettura/modifica diretta del sorgente. Per leggere e scrivere codice ABAP, usa Eclipse ADT direttamente o il server Python custom che ha `read_class_source` e `write_class_source`.

---

## Troubleshooting

| Problema | Soluzione |
|---|---|
| "No destinations available" | Il progetto ABAP in Eclipse non è connesso. Tasto destro → Log On |
| Token non accettato | Il token cambia ad ogni riavvio del server. Aggiorna `.mcp.json` |
| Connessione rifiutata | Eclipse chiuso o MCP Server non abilitato |
| Server appare ma "failed" | Usa `"type": "http"` (non "sse") nel `.mcp.json` |
| Server non appare in `/mcp` | Manca `"type": "http"` nella config |
| Lock conflict | Un altro utente/sessione ha l'oggetto in lock |
| Transport richiesto | Oggetti non-$TMP richiedono un transport — usa `transport-get` prima |

---

## Limitazioni

- **Eclipse deve essere aperto** per tutto il tempo di utilizzo
- Il **token cambia** ad ogni riavvio del server → aggiornamento manuale in `.mcp.json`
- Solo **localhost** — non utilizzabile in remoto senza tunnel
- **No read/write diretto** del sorgente — solo creazione, generazione, ATC e transport
- Le operazioni di scrittura richiedono un **transport request** per oggetti non-$TMP
- Il generatore RAP richiede una tabella di riferimento esistente

---

## Best Practices

1. **Non chiudere Eclipse** durante una sessione Claude Code
2. **Verifica il token** dopo ogni riavvio di Eclipse
3. **Usa $TMP** per prototipi rapidi, transport per codice da rilasciare
4. **Conferma sempre** prima di operazioni di creazione/attivazione
5. **ATC + Unit tests** dopo ogni creazione/generazione
6. **transport-unifiedDifference** per review prima di rilasciare
7. Per **leggere/modificare codice** usa Eclipse direttamente o il server Python custom
