<!-- converted from Riepilogo_ZREP_CHECK_QUERY_L3.docx -->

Programma ZREP_CHECK_QUERY_L3
Report di esecuzione query di controllo L3 su Data Hub SAP BW/4HANA. Il report legge query SQL da file su AL11, sostituisce i placeholder dinamici e le esegue via ADBC, registrando gli esiti nelle tabelle di overview.
# Schema di Flusso
Il diagramma seguente illustra il flusso completo di esecuzione:

# Tabelle Coinvolte
# Struttura ZTB_QRY_ANAG
# Struttura ZTB_QRY_OVERVIEW
# Flusso di Esecuzione
- 1. Selezione — entity, controllo, interfaccia, cluster, calmonth, passo
- 2. Validazioni — check entity/passo/interfaccia/cluster esistono nei domini
- 3. Interdipendenze — se flag attivo, espande interfacce dipendenti (grafo ricorsivo)
- 4. Check stato — verifica che non ci sia gia esecuzione in corso (@42@)
- 5. Lettura anagrafica — SELECT da ZTB_QRY_ANAG con filtri
- 6. Lettura SQL da file — OPEN DATASET dal path AL11
- 7. Sostituzione placeholder — REPLACE ALL %%CAMPO%% con valori
- 8. Update overview (running) — scrive riga con ZSTATO = @42@
- 9. Lancio job batch — SUBMIT ZREP_JOB_EXEC_QUERY_L3 VIA JOB
- 10. Esecuzione SQL — ZCL_DB_MANAGER=>RUN_SQL (ADBC)
- 11. Valutazione esito — COUNT esiti: 0=OK, >0=KO, exception=ERROR
- 12. Update overview (finale) — aggiorna ESITO, ZSTATO, contatori
# Placeholder Supportati
# Gestione Errori
La logica di determinazione esito segue questo schema:
• Query SQL non torna record (COUNT = 0) → ESITO = OK, ZSTATO = @5B@ (semaforo verde)
• Query SQL torna record (COUNT > 0) → ESITO = KO, ZSTATO = @5C@ (semaforo rosso)
• Eccezione CX_SQL_EXCEPTION → ESITO = ERROR, messaggio scritto in output
• Eccezione CX_AMDP_ERROR → ESITO = ERROR, long text scritto in output
# Note per Nuova Classe ZCL_AFC_QUERY
• SQL da tabella DB (ZAFC_QUERY_DEF) invece che da file AL11
• Placeholder gestiti tramite tabella mapping (ZAFC_QUERY_MAP), non hardcoded
• Override parametri a runtime (merge default tabella + passati da chiamante)
• Esecuzione via ADBC (CL_SQL_CONNECTION)
• Logica esito mantenuta: record trovati = KO
• Classe general purpose, non legata a entity/interfaccia/passo specifici
| Tabella | Scopo |
| --- | --- |
| ZTB_QRY_ANAG | Anagrafica query — entity, id_controllo, query name, interfaccia, cluster, path file, CAMPO00-35 |
| ZTB_QRY_OVERVIEW | Risultati esecuzioni — esito, stato, timestamp, contatori KO/WARNING |
| ZTB_QRY_ESITI | Dettaglio esiti — record per riga risultato, CAMPO00-35 dinamici |
| ZTB_INTERDEP_L3 | Interdipendenze tra interfacce |
| ZTB_APPL_IF17_00 | Periodo contabile per entity |
| ZTB_APPL_IF17_14 | Passo per entity |
| Campo | Tipo/DE | Descrizione |
| --- | --- | --- |
| CLIENT | MANDT | Mandante |
| ID_CONTROLLO | ZDE_ID_CONTROLLO | Id controllo |
| ENTITY | ZDE_LEGAL_ENTITY | Legal Entity |
| QUERY | CHAR100 | Nome query |
| ZINTERFACCIA | ZDE_INTERFACCIA | Interfaccia |
| NOME_CONTROLLO | ZNOME_CONTROLLO | Nome controllo |
| NOME_FILE | ZDE_FNAME | Nome file SQL su AL11 |
| PATH | ZDE_FILEPATH | Path file su AL11 |
| ZFLAG_ENABLE | FLAG | Abilitazione query |
| DESCRIZIONE_CONTROLLO | ZDE_DESCRIZIONE | Descrizione |
| Z_CLUSTER | ZDE_CLUSTER | Cluster |
| CAMPO00-CAMPO35 | ZDE_CAMPO | Header colonne dinamiche risultato |
| Campo | Tipo/DE | Descrizione |
| --- | --- | --- |
| CLIENT | MANDT | Mandante |
| ID_RUN | CHAR32 | ID Run (UUID) |
| ID_CONTROLLO | ZDE_ID_CONTROLLO | Id controllo |
| ENTITY | ZDE_LEGAL_ENTITY | Legal Entity |
| CALMONTH | CHAR6 | Periodo (YYYYMM) |
| QUERY | CHAR100 | Nome query |
| ZINTERFACCIA | ZDE_INTERFACCIA | Interfaccia |
| ZPASSO | ZDE_PASSO_CU | Periodicita Chiusura |
| TIMESTAMP_RUN | CHAR14 | Timestamp avvio |
| ZESECUZIONE | INT2 | Numero Esecuzione |
| TIMESTAMP_RUN_FIN | CHAR14 | Timestamp fine |
| ESITO | CHAR10 | OK / KO / ERROR |
| ZSTATO | CHAR4 | Icona stato (@42@/@5B@/@5C@) |
| ZESITI_KO | INT4 | Conteggio esiti KO |
| ZESITI_WARNING | INT4 | Conteggio esiti WARNING |
| Z_CLUSTER | ZDE_CLUSTER | Cluster |
| Placeholder | Valore |
| --- | --- |
| %%CALMONTH%% | Periodo corrente (es. 202601) |
| %%CALMONTH01%% - %%CALMONTH12%% | Anno corrente + mese fisso |
| %%INTERFACE%% | Interfaccia dallo step |
| %%STEP%% | Passo |
| %%LEGAL_ENTITY%% | Entity |