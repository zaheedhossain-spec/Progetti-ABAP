---
tags: [report, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZAFC_TASK_CHECKER

Report entry point per il monitoraggio degli step in esecuzione. Schedulato come job batch.

## Scopo

Verifica lo stato dei job/chain/PAPM sottomessi e aggiorna gli step. Richiama [[zcl-afc-task-checker]].

## Schedulazione

Gira in loop ogni N minuti per controllare lo stato delle esecuzioni avviate dal [[zafc-task-runner]].
