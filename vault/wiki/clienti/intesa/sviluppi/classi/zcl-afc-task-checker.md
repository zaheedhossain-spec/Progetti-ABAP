---
tags: [classe, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZCL_AFC_TASK_CHECKER

Monitora lo stato tecnico degli step in esecuzione. Entry point: report [[zafc-task-checker]].

## Responsabilità

- Verifica stato dei job/chain/FM/PAPM sottomessi
- Aggiorna stato tecnico degli step (In Progress → Technical OK/KO)
- Gestisce timeout e retry

## Dipendenze

- [[zcl-afc-db]] — lettura/aggiornamento stato
- [[zcl-afc-notification]] — alert su KO
