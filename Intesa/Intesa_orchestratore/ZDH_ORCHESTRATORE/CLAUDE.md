# Orchestratore SAP AFC - Intesa Sanpaolo

## Progetto
Orchestratore custom ABAP per la gestione automatizzata delle chiusure contabili, integrato con SAP AFC (Advanced Financial Closing). Risiede nel Data Hub SAP BW/4HANA e coordina l'esecuzione di procedure sulla filiera SAP (DH, FPSL, S/4HANA).

## Architettura - Moduli principali

| Modulo | Oggetto tecnico | Ruolo |
|--------|----------------|-------|
| Daemon | ZCL_AFC_TASK (CREATE_TASK) | Riceve eventi da AFC, crea task nel DB |
| Task Runner | ZAFC_TASK_RUNNER / ZCL_AFC_TASK_RUNNER | Esegue gli step tecnici con pre/post activities |
| Task Checker | ZAFC_TASK_CHECKER / ZCL_AFC_TASK_CHECKER | Monitora lo stato tecnico degli step in esecuzione |
| Step Executor | ZCL_AFC_STEP_EXECUTOR | Avvia job/chain/FM locale o remoto via RFC |
| Step | ZCL_AFC_STEP | Gestisce ciclo di vita singolo step |
| Log Manager | ZCL_AFC_DB (metodo LOG) | Persiste i log in ZAFC_LOG |
| DB Layer | ZCL_AFC_DB | Accesso centralizzato a tutte le tabelle |
| Dashboard | ZAFC_DASHBOARD | ALV per monitoraggio e intervento AMS |
| Notifiche | ZCL_AFC_NOTIFICATION | Invio email di notifica |

## Tabelle principali

- **ZAFC_TASK** - Testata task (transazionale)
- **ZAFC_STEP** - Dettaglio step per task (transazionale)
- **ZAFC_LOG** - Storico cambi stato
- **ZAFC_STEP_CUST** - Customizing step (tipo, nome, variante, pre/post check, timeout, parallelismo)
- **ZAFC_PREDECESSOR** - Gruppi di step predecessori
- **ZAFC_CONN** - Mapping sistema -> destinazione RFC

## Stati

### Stato Tecnico (ZAFC_DE_STATO_TEC)
- 0 = New
- 1 = Ready
- 2 = In Progress
- 3 = Technical OK
- 4 = Technical KO
- 5 = On Hold

### Stato Logico (ZAFC_DE_STATO_LOG)
- 0 = New
- 1 = WIP
- 2 = Completed
- 3 = Completed with Warnings
- 4 = Completed with Error
- 5 = On Hold

## Tipologie di step
- **PRG** - Programma ABAP (job batch)
- **CHAIN** - Process chain SAP BW
- **FM** - Function module
- **PAPM** - Job PAPM

## Ciclo di vita step (in ZCL_AFC_STEP)
1. validate_prerequisites (parallelismo, mese, predecessori)
2. pre_activities (FM di pre-check da customizing)
3. submit (avvio tramite ZCL_AFC_STEP_EXECUTOR)
4. check_job_log (verifica log job)
5. post_activities (FM di post-check da customizing)
6. retry_on_failure (riciclo con gestione timeout)

## FM remote (RFC)
- Z_AFC_SUBMIT_JOB - Sottomissione job remoto
- Z_AFC_CHECK_JOB_STAT - Verifica stato job
- Z_AFC_CHECK_CHAIN_STAT - Verifica stato chain
- Z_AFC_CHECK_PAPM_RUN_STAT - Verifica stato PAPM
- Z_AFC_CHECK_JOB_LOG - Verifica log job

## Convenzioni
- Linguaggio: ABAP OO (classi statiche)
- I report (ZAFC_TASK_RUNNER, ZAFC_TASK_CHECKER) sono entry point schedulati come job batch
- Pattern naming job: ZAFC_{entity}_{task}_{step}
- Commenti in italiano
- Documentazione tecnica generata in Word via Python (python-docx)
