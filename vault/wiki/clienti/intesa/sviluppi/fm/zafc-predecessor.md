---
tags: [fm, intesa, orchestratore, table-maintenance]
data_creazione: 2026-08-17
---

# ZAFC_PREDECESSOR

Function group per table maintenance della tabella ZAFC_PREDECESSOR (dipendenze tra step).

## Tabella

- **ZAFC_PREDECESSOR** — gruppi di step predecessori

## Scopo

Configurazione SM30 delle dipendenze: quale step deve completarsi prima che un altro possa partire.

## Usato da

- [[zcl-afc-step]] — fase `validate_prerequisites`
