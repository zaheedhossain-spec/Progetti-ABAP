---
tags: [report, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZAFC_TASK_RUNNER

Report entry point per l'esecuzione dei task. Schedulato come job batch.

## Scopo

Avvia il ciclo di esecuzione task/step. Richiama [[zcl-afc-task-runner]].

## Parametri selezione

- Periodo (mese/anno)
- Tipo task
- Sistema target

## Include

- `zafc_task_runner_top` — dichiarazioni globali
- `zafc_task_runner_get_open_tf01` — logica selezione task aperti
