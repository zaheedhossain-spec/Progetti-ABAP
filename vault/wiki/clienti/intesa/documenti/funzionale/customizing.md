---
tags: [documento, funzionale, intesa, configurazione]
data_creazione: 2026-08-17
---

# Customizing Orchestratore

Configurazione degli step e delle regole dell'orchestratore.

## File sorgente

`Intesa/Intesa_orchestratore/ZDH_ORCHESTRATORE_20260807_162342/customizing.xlsx`

## Tabelle di customizing

| Tabella | Manutenzione | Scopo |
|---------|-------------|-------|
| ZAFC_STEP_CUST | SM30 via [[zafc-step-cust]] | Definizione step (tipo, programma, variante, timeout) |
| ZAFC_PREDECESSOR | SM30 via [[zafc-predecessor]] | Dipendenze tra step |
| ZAFC_CONN | SM30 via [[zafc-conn]] | Mapping sistema → RFC destination |

## Parametri configurabili per step

- Tipo: PRG / CHAIN / FM / PAPM
- Nome programma/chain/FM
- Variante
- FM di pre-check
- FM di post-check
- Timeout (minuti)
- Parallelismo (max step contemporanei)
