# Setup - SAP ADT MCP Server per Claude Code
 
## Prerequisiti
 
- Python 3.10+
- Accesso al sistema SAP con ADT abilitato (stesso che usi da Eclipse)
- Le credenziali SAP (host, client, user, password)
 
## Installazione
 
### 1. Installa le dipendenze
 
```bash
pip install requests mcp[cli]
```
 
### 2. Configura le credenziali
 
Copia `.env.example` in `.env` e inserisci i tuoi dati
 
```bash
cp .env.example .env
# Modifica .env con i tuoi dati SAP
```
 
### 3. Registra il MCP server in Claude Code
 
Esegui questo comando nel terminale
 
```bash
claude mcp add sap-adt -- python CUsersddebattist001Desktoptext claudeAmdp sapsap_adt_mcp.py
```
 
Oppure aggiungi manualmente in `.claudesettings.json`
 
```json
{
  mcpServers {
    sap-adt {
      command python,
      args [CUsersddebattist001Desktoptext claudeAmdp sapsap_adt_mcp.py],
      env {
        SAP_HOST httpsyour-sap-hostport,
        SAP_CLIENT 100,
        SAP_USER your_user,
        SAP_PASSWORD your_password
      }
    }
  }
}
```
 
### 4. Verifica la connessione
 
Nella chat con Claude, chiedi
 Testa la connessione SAP
 
## Funzionalità disponibili
 
 Tool  Descrizione 
-------------------
 `test_connection`  Verifica la connessione al sistema 
 `create_class`  Crea una nuova classe ABAP (anche AMDP) 
 `read_class_source`  Legge il sorgente di una classe 
 `write_class_source`  Scriveaggiorna il sorgente di una classe 
 `activate_object`  Attiva un oggetto ABAP 
 `check_syntax`  Controllo sintattico 
 `read_program_source`  Legge un programma ABAP 
 `write_program_source`  Scrive un programma ABAP 
 `search_objects`  Cerca oggetti nel repository 
 `execute_sql`  Esegue query SQL SELECT su HANA 
 `get_transport_requests`  Lista le richieste di trasporto aperte 
 
## Esempio di workflow
 
1. Crea una classe AMDP ZCL_SALES_AMDP che legge i dati da VBAK
2. Claude creerà la classe, scriverà il codice AMDP, farà il syntax check e la attiverà
3. Potrai vederla subito in Eclipse
 
## Dove trovare l'host SAP
 
In Eclipse Window  Preferences  ABAP Development  SAP Systems
Oppure guarda le proprietà del tuo progetto ABAP.
 