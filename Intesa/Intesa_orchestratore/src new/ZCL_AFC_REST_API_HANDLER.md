# ZCL_AFC_REST_API_HANDLER — Handler REST per integrazione AFC

## Scopo
Implementa il protocollo REST richiesto da SAP Advanced Financial Closing per il Daemon dell'orchestratore. AFC chiama queste API per creare task, leggere stati e ottenere le definizioni dei job.

## Interfaccia IF_HTTP_EXTENSION
Classe ICF. Entry point: `IF_HTTP_EXTENSION~HANDLE_REQUEST` → `ROUTE_REQUEST`.

## Endpoint esposti

| Metodo | Path | Handler | Descrizione |
|---|---|---|---|
| GET | `/capabilities` | `HANDLE_GET_CAPABILITIES` | Restituisce capabilities (supportsNotification, applicationUrl) |
| GET | `/JobDefinition` | `HANDLE_GET_JOBDEFINITIONS` | Lista job definitions da `ZAFC_SRV_JOBDEF` |
| GET | `/JobDefinition/{name}` | `HANDLE_GET_JOBDEFINITION` | Singola job definition |
| GET | `/JobDefinition/{name}/parameters` | `HANDLE_GET_JOB_PARAMETERS` | Parametri job da `ZAFC_SRV_PARAM` |
| GET | `/Job/{id}` | `HANDLE_GET_JOB` | Stato task per ID transazione |
| POST | `/Job` | `HANDLE_POST_JOB` | Crea nuovo task → chiama `ZCL_AFC_DB=>CREATE_TASK` |

## POST /Job — parametri attesi (JSON body)

```json
{
  "name": "TASK_ID",
  "referenceID": "...",
  "parameters": [
    { "name": "CompanyCode",      "value": "1000" },
    { "name": "FiscalYearPeriod", "value": "202601" },
    { "name": "CustomField3",     "value": "TASK_ID" },
    { "name": "UserResponsible",  "value": "user@pwc.com" }
  ]
}
```

- `CompanyCode` → cerca in `ZAFC_LENTITY` per ricavare `ZLENTITY`
- `FiscalYearPeriod` → `ZPERIODO`
- `CustomField3` → `ZID_TASK`
- `UserResponsible` → `ZUSER`

## Mapping stato logico → stato AFC

| Stato logico | Stringa AFC |
|---|---|
| 0 (New) | `requested` |
| 1 (WIP) | `running` |
| 2 (Completed) | `completed` |
| 3 (Comp. Warnings) | `completedWithWarning` |
| 4 (Comp. Error) | `completedWithError` |
| 5 (On Hold) | `failed` |

## Tabelle coinvolte

| Tabella | Uso |
|---|---|
| `ZAFC_SRV_JOBDEF` | Job definitions (name, description, version, vendorname, ecc.) |
| `ZAFC_SRV_PARAM` | Parametri per jobdefinition (name, jobname, type, datatype, required) |
| `ZAFC_LENTITY` | Mapping CompanyCode → ZLENTITY |
| `ZAFC_TASK` | Lettura stato task dopo creazione |
