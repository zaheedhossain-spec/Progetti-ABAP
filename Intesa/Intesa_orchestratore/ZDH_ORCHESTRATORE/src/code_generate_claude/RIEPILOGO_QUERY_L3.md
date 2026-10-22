# Riepilogo ZREP_CHECK_QUERY_L3

## Tabelle coinvolte

| Tabella | Scopo |
|---------|-------|
| ZTB_QRY_ANAG | Anagrafica query — entity, id_controllo, query name, interfaccia, cluster, path file SQL, nome_file, CAMPO00-CAMPO35 (header colonne esiti), flag_enable |
| ZTB_QRY_OVERVIEW | Risultati esecuzioni — entity, calmonth, query, id_controllo, timestamp, esito (OK/KO), zstato (icone @42@=running, @5B@=OK, @5C@=KO), zesecuzione, timestamp_run/fin |
| ZTB_QRY_ESITI | Dettaglio esiti — record per riga di risultato, CAMPO00-CAMPO35 dinamici |
| ZTB_INTERDEP_L3 | Interdipendenze tra interfacce |
| ZTB_APPL_IF17_00 | Periodo contabile per entity |
| ZTB_APPL_IF17_14 | Passo per entity |

## Struttura ZTB_QRY_ANAG

| Campo | Data Element | Tipo | Descrizione |
|-------|-------------|------|-------------|
| CLIENT | MANDT | CLNT3 | Mandante |
| ID_CONTROLLO | ZDE_ID_CONTROLLO | CHAR10 | Id controllo |
| ENTITY | ZDE_LEGAL_ENTITY | CHAR3 | Legal Entity |
| QUERY | | CHAR100 | Nome query (es. Z_QRY_CHECK_RA) |
| ZINTERFACCIA | ZDE_INTERFACCIA | CHAR50 | Interfaccia |
| NOME_CONTROLLO | ZNOME_CONTROLLO | | Nome controllo |
| NOME_FILE | ZDE_FNAME | | Nome file SQL su AL11 |
| PATH | ZDE_FILEPATH | | Path file su AL11 |
| ZFLAG_ENABLE | | FLAG | Abilitazione query |
| DESCRIZIONE_CONTROLLO | ZDE_DESCRIZIONE | CHAR255 | Descrizione |
| Z_CLUSTER | ZDE_CLUSTER | CHAR50 | Cluster |
| CAMPO00-CAMPO35 | ZDE_CAMPO | | Header colonne dinamiche risultato |

## Struttura ZTB_QRY_OVERVIEW

| Campo | Data Element | Tipo | Lungh. | Descrizione |
|-------|-------------|------|--------|-------------|
| CLIENT | MANDT | CLNT | 3 | Mandante |
| ID_RUN | | CHAR | 32 | ID Run (UUID) |
| ID_CONTROLLO | ZDE_ID_CONTROLLO | CHAR | 10 | Id controllo |
| ENTITY | ZDE_LEGAL_ENTITY | CHAR | 3 | Legal Entity |
| CALMONTH | | CHAR | 6 | Periodo (YYYYMM) |
| QUERY | | CHAR | 100 | Nome query |
| ZINTERFACCIA | ZDE_INTERFACCIA | CHAR | 50 | Interfaccia |
| ZPASSO | ZDE_PASSO_CU | CHAR | 2 | Periodicita Chiusura |
| TIMESTAMP_RUN | ZDE_TIMESTAMP | CHAR | 14 | Timestamp avvio |
| ZESECUZIONE | | INT2 | 5 | Numero Esecuzione |
| TIMESTAMP_RUN_FIN | ZDE_TIMESTAMP | CHAR | 14 | Timestamp fine |
| TIMESTAMP | ZDE_TIMESTAMP | CHAR | 14 | Timestamp query |
| NOME_CONTROLLO | | CHAR | 50 | Nome Controllo |
| DESCRIZIONE_CONTROLLO | ZDE_DESCRIZIONE | CHAR | 255 | Descrizione |
| ESITO | | CHAR | 10 | OK / KO / ERROR |
| ZSTATO | | CHAR | 4 | Icona stato (@42@=running, @5B@=OK, @5C@=KO) |
| ZESITI_KO | | INT4 | 10 | Conteggio esiti KO |
| ZESITI_WARNING | | INT4 | 10 | Conteggio esiti WARNING |
| Z_CLUSTER | ZDE_CLUSTER | CHAR | 50 | Cluster |

## Flusso di esecuzione

1. **Selezione** — entity, controllo, interfaccia, cluster, calmonth, passo
2. **Validazioni** — check entity/passo/interfaccia/cluster esistono nei domini
3. **Interdipendenze** — se flag attivo, espande interfacce dipendenti (grafo ricorsivo da ZTB_INTERDEP_L3)
4. **Check stato** — verifica in ZTB_QRY_OVERVIEW che non ci sia gia esecuzione in corso (@42@)
5. **Lettura query da file** — OPEN DATASET dal path in ZTB_QRY_ANAG (file SQL su AL11)
6. **Sostituzione placeholder** — REPLACE ALL OCCURRENCES nel SQL
7. **Update overview** — scrive riga in ZTB_QRY_OVERVIEW con stato @42@ (running)
8. **Lancio job batch** — SUBMIT ZREP_JOB_EXEC_QUERY_L3 VIA JOB
9. **Esecuzione SQL** — ZCL_DB_MANAGER=>RUN_SQL (ADBC)
10. **Scrittura esiti** — INSERT in ZTB_QRY_ESITI
11. **Update overview finale** — aggiorna esito (OK/KO), zstato (@5B@/@5C@), contatori

## Placeholder supportati

| Placeholder | Valore sostituito |
|-------------|-------------------|
| %%CALMONTH%% | Periodo corrente (es. 202601) |
| %%CALMONTH01%% - %%CALMONTH12%% | Anno corrente + mese fisso (es. 202601, 202602, ...) |
| %%INTERFACE%% | Interfaccia dallo step |
| %%STEP%% | Passo |
| %%LEGAL_ENTITY%% | Entity |

## Gestione errori

- Query SQL torna record in ZTB_QRY_ESITI con count > 0 → **KO** (icona @5C@)
- Query SQL non torna record → **OK** (icona @5B@)
- Eccezione CX_SQL_EXCEPTION o CX_AMDP_ERROR → **ERROR**, messaggio scritto in log
- Errori catturati con TRY/CATCH, risultato scritto nel campo ESITO di ZTB_QRY_OVERVIEW

## Gestione esiti (logica OK/KO)

```
SELECT MAX(id_record) FROM ztb_qry_esiti WHERE query = ... AND timestamp = ...
IF count = 0 → ESITO = 'OK', ZSTATO = '@5B@'
ELSE         → ESITO = 'KO', ZSTATO = '@5C@'
```

## Note per la nuova classe ZCL_AFC_QUERY

- Il SQL va spostato da file AL11 a campo STRING in tabella DB (ZAFC_QUERY_DEF)
- I placeholder vanno gestiti tramite tabella di mapping (ZAFC_QUERY_MAP) non hardcoded
- Override parametri a runtime (merge con default da tabella)
- Esecuzione via ADBC (CL_SQL_CONNECTION)
- La logica di esito (record trovati = KO) va mantenuta
- La classe deve essere general purpose, non legata a entity/interfaccia/passo specifici
