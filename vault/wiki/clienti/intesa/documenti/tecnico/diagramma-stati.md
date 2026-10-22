---
tags: [documento, tecnico, intesa, stati]
data_creazione: 2026-08-17
---

# Diagramma Stati

Macchina a stati dei task/step dell'orchestratore.

## File sorgente

- `Intesa/Intesa_orchestratore/diagramma_stati.svg`
- `Intesa/Intesa_orchestratore/diagramma_stati.png`

## Stato Tecnico (ZAFC_DE_STATO_TEC)

| Valore | Stato | Descrizione |
|--------|-------|-------------|
| 0 | New | Appena creato |
| 1 | Ready | Pronto per esecuzione |
| 2 | In Progress | In esecuzione |
| 3 | Technical OK | Completato con successo |
| 4 | Technical KO | Errore tecnico |
| 5 | On Hold | Sospeso manualmente |

## Stato Logico (ZAFC_DE_STATO_LOG)

| Valore | Stato | Descrizione |
|--------|-------|-------------|
| 0 | New | Appena creato |
| 1 | WIP | Work in progress |
| 2 | Completed | Completato |
| 3 | Completed with Warnings | OK con avvisi |
| 4 | Completed with Error | KO logico |
| 5 | On Hold | Sospeso |

## Transizioni

- New → Ready (automatica, post-validazione)
- Ready → In Progress (submit)
- In Progress → Technical OK/KO (checker)
- Technical KO → Ready (retry)
- Any → On Hold (manuale da [[zafc-dashboard]])
