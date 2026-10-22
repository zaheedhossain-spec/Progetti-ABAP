---
tags: [classe, intesa, orchestratore]
data_creazione: 2026-08-17
---

# ZCL_AFC_STEP_EXECUTOR

Avvia job/chain/FM locale o remoto via RFC.

## Tipologie supportate

| Tipo | Descrizione |
|------|-------------|
| PRG | Programma ABAP (job batch) |
| CHAIN | Process chain SAP BW |
| FM | Function module |
| PAPM | Job PAPM |

## FM remoti chiamati (RFC)

- `Z_AFC_SUBMIT_JOB` — sottomissione job remoto
- `Z_AFC_CHECK_JOB_STAT` — verifica stato job
- `Z_AFC_CHECK_CHAIN_STAT` — verifica stato chain
- `Z_AFC_CHECK_PAPM_RUN_STAT` — verifica stato PAPM
- `Z_AFC_CHECK_JOB_LOG` — verifica log job

## Dipendenze

- [[zcl-afc-db]] — lettura ZAFC_CONN per destinazione RFC
