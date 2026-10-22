---
tags: [classe, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZCL_AFC_STEP

Gestisce il ciclo di vita di un singolo step.

## Ciclo di vita

1. `validate_prerequisites` — check parallelismo, mese, predecessori
2. `pre_activities` — FM di pre-check da customizing
3. `submit` — avvio tramite [[zcl-afc-step-executor]]
4. `check_job_log` — verifica log job
5. `post_activities` — FM di post-check da customizing
6. `retry_on_failure` — riciclo con gestione timeout

## Dipendenze

- [[zcl-afc-step-executor]] — submit effettivo
- [[zcl-afc-db]] — persistenza stato
