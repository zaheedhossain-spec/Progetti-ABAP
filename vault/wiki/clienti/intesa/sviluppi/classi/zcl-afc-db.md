---
tags: [classe, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZCL_AFC_DB

Layer database centralizzato. Accesso CRUD a tutte le tabelle dell'orchestratore.

## Responsabilità

- Lettura/scrittura su ZAFC_TASK, ZAFC_STEP, ZAFC_LOG, ZAFC_STEP_CUST, ZAFC_PREDECESSOR, ZAFC_CONN
- Metodo LOG per persistere i cambi stato
- Gestione lock su record task/step

## Tabelle gestite

| Tabella | Scopo |
|---------|-------|
| ZAFC_TASK | Testata task (transazionale) |
| ZAFC_STEP | Dettaglio step per task |
| ZAFC_LOG | Storico cambi stato |
| ZAFC_STEP_CUST | Customizing step (tipo, variante, timeout, parallelismo) |
| ZAFC_PREDECESSOR | Gruppi step predecessori |
| ZAFC_CONN | Mapping sistema → destinazione RFC |

## Usata da

- [[zcl-afc-task-runner]]
- [[zcl-afc-task-checker]]
- [[zcl-afc-step]]
- [[zafc-dashboard]]
