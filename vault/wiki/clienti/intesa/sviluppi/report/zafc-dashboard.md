---
tags: [report, intesa, orchestratore, alv]
data_creazione: 2026-08-17
---

# ZAFC_DASHBOARD

ALV di monitoraggio e intervento AMS per l'orchestratore.

## Scopo

Visualizzazione e gestione manuale dei task/step. Permette intervento operativo.

## Funzionalità

- Vista task attivi/completati/in errore
- Filtri per periodo, stato, tipo, sistema
- Drill-down su singolo step
- Azioni manuali: restart, hold, skip
- Paging server-side

## Include

- `zafc_dashboard_top` — dichiarazioni
- `zafc_dashboard_sel` — schermata selezione
- `zafc_dashboard_class` — classe locale ALV
- `zafc_dashboard_form` — subroutine (legacy)

## Dipendenze

- [[zcl-afc-db]] — lettura dati
- [[zcl-afc-query]] — filtri dinamici
