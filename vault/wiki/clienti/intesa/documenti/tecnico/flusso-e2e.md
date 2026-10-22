---
tags: [documento, tecnico, intesa, flusso]
data_creazione: 2026-08-17
---

# Flusso End-to-End

Diagramma del flusso completo dall'evento AFC al completamento task.

## File sorgente

- `Intesa/Intesa_orchestratore/diagramma_flusso_e2e.svg`
- `Intesa/Intesa_orchestratore/diagramma_flusso_e2e.png`

## Flusso

1. **AFC** lancia evento chiusura contabile
2. **Daemon** ([[zcl-afc-task]]) riceve evento, crea task + step in DB
3. **Task Runner** ([[zafc-task-runner]]) prende task Ready
4. Per ogni step:
   - Check predecessori (tutti completati?)
   - Pre-activities (es. [[zafc-preactivities]])
   - Submit job/chain/FM via [[zcl-afc-step-executor]]
5. **Task Checker** ([[zafc-task-checker]]) monitora in loop
   - Job finito OK → stato Technical OK
   - Job finito KO → stato Technical KO → retry o alert
6. Post-activities (es. [[zafc-postactivities]])
7. Tutti step OK → task Completed
8. [[zcl-afc-notification]] invia email riepilogativa
