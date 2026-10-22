---
tags: [documento, tecnico, intesa, orchestratore]
data_creazione: 2026-08-17
---

# Orchestratore SAP - Documento Tecnico

Specifica tecnica dell'orchestratore AFC.

## File sorgente

`Intesa/Intesa_orchestratore/Orchestratore_SAP.docx`

## Contenuto

- Architettura moduli (Daemon, Task Runner, Task Checker, Step Executor, Dashboard)
- Modello dati (tabelle ZAFC_*)
- Macchina a stati (stato tecnico + stato logico)
- Tipologie step (PRG, CHAIN, FM, PAPM)
- Ciclo di vita step
- FM remoti RFC
- Convenzioni di naming

## Classi documentate

- [[zcl-afc-task]] — Daemon
- [[zcl-afc-task-runner]] — Task Runner
- [[zcl-afc-task-checker]] — Task Checker
- [[zcl-afc-step-executor]] — Step Executor
- [[zcl-afc-step]] — Step lifecycle
- [[zcl-afc-db]] — DB Layer
- [[zcl-afc-notification]] — Notifiche

## Report documentati

- [[zafc-task-runner]] — entry point esecuzione
- [[zafc-task-checker]] — entry point monitoraggio
- [[zafc-dashboard]] — ALV operativo
