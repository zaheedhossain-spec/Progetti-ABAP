---
tags: [documento, funzionale, intesa, orchestratore]
data_creazione: 2026-08-17
---

# AFU Orchestratore

Analisi Funzionale Utente dell'orchestratore AFC per Intesa San Paolo.

## File sorgente

- `Intesa/Intesa_orchestratore/ZDH_ORCHESTRATORE_20260807_162342/AFU_Intesa_Orchestratore.docx`
- `Intesa/Intesa_orchestratore/ZDH_ORCHESTRATORE_20260807_162342/afu_v1_copy.docx`

## Scopo del sistema

Automazione delle chiusure contabili su filiera SAP (Data Hub BW/4HANA, FPSL, S/4HANA), integrato con SAP AFC (Advanced Financial Closing).

## Processi coperti

- Chiusure contabili mensili/trimestrali/annuali
- Orchestrazione step tecnici cross-sistema
- Monitoraggio e alerting per team AMS
- Retry automatico su fallimenti transitori

## Requisiti principali

- Integrazione bidirezionale con SAP AFC
- Gestione dipendenze tra step (predecessori)
- Parallelismo configurabile
- Dashboard operativa per intervento manuale
- Logging completo per audit trail
