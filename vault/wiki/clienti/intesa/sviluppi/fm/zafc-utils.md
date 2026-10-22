---
tags: [fm, intesa, orchestratore, rfc]
data_creazione: 2026-08-17
---

# ZAFC_UTILS

Function group con FM di utilità e FM remoti per verifica stato esecuzioni.

## FM principali

| Function Module | Scopo | Chiamata |
|----------------|-------|----------|
| Z_AFC_SUBMIT_JOB | Sottomissione job remoto | RFC |
| Z_AFC_CHECK_JOB_STAT | Verifica stato job | RFC |
| Z_AFC_CHECK_CHAIN_STAT | Verifica stato chain BW | RFC |
| Z_AFC_CHECK_PAPM_RUN_STAT | Verifica stato PAPM | RFC |
| Z_AFC_CHECK_JOB_LOG | Verifica log job | RFC |

## Usato da

- [[zcl-afc-step-executor]] — submit e check
- [[zcl-afc-task-checker]] — polling stato
