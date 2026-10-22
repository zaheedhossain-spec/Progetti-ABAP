---
tags: [classe, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZCL_AFC_TASK

Daemon che riceve eventi da SAP AFC (Advanced Financial Closing) e crea task nel DB.

## Responsabilità

- Metodo `CREATE_TASK`: riceve evento AFC, crea record in ZAFC_TASK
- Validazione parametri in ingresso
- Inizializzazione step associati al task da customizing

## Dipendenze

- [[zcl-afc-db]] — inserimento task/step
