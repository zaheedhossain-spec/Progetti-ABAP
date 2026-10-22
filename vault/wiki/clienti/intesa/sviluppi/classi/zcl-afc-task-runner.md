---
tags: [classe, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZCL_AFC_TASK_RUNNER

Esegue gli step tecnici con pre/post activities. Entry point schedulato come job batch tramite report [[zafc-task-runner]].

## Responsabilità

- Carica task aperti da [[zcl-afc-db]]
- Per ogni task: verifica predecessori → pre-activities → submit → post-activities
- Gestisce retry on failure con timeout
- Aggiorna stato tecnico e logico

## Flusso

1. Seleziona task con stato "Ready"
2. Per ogni step del task:
   - `validate_prerequisites` (parallelismo, mese, predecessori)
   - `pre_activities` (FM da customizing ZAFC_STEP_CUST)
   - `submit` via [[zcl-afc-step-executor]]
   - `post_activities` (FM da customizing)
3. Aggiorna stato task in [[zcl-afc-db]]
4. Notifica via [[zcl-afc-notification]]

## Dipendenze

- [[zcl-afc-db]] — persistenza
- [[zcl-afc-step]] — ciclo di vita step
- [[zcl-afc-step-executor]] — submit effettivo
- [[zcl-afc-notification]] — alert
