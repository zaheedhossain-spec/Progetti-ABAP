---
tags: [documento, tecnico, intesa, architettura, diagramma]
data_creazione: 2026-08-17
---

# Architettura Orchestratore

Diagrammi architetturali del sistema orchestratore AFC.

## File sorgente

- `Intesa/Intesa_orchestratore/architettura_orchestratore.svg` (v1)
- `Intesa/Intesa_orchestratore/architettura_orchestratore_v2.svg` (v2)
- `Intesa/Intesa_orchestratore/architettura_orchestratore_v2.png`

## Sistemi coinvolti

- **Data Hub** (SAP BW/4HANA) — dove risiede l'orchestratore
- **FPSL** — Financial Products Subledger
- **S/4HANA** — sistema contabile

## Flusso alto livello

```
SAP AFC (trigger)
    ↓ evento
ZCL_AFC_TASK (Daemon, su Data Hub)
    ↓ crea task
ZCL_AFC_TASK_RUNNER (job batch)
    ↓ per ogni step
ZCL_AFC_STEP_EXECUTOR
    ↓ RFC
Sistema target (DH / FPSL / S4)
```

## Versioni

- **v1**: architettura iniziale
- **v2**: revisione con separazione Daemon/Runner/Checker
