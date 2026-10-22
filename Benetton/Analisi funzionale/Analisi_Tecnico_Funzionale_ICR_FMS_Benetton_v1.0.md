# Benetton | Attivazione ICR in SAP FMS — Analisi tecnico-funzionale

| Campo | Valore |
|-------|--------|
| Document Name | Technical Functional Analysis - Attivazione ICR in FMS |
| Creation Date | 2026/07/27 |
| Version | 1.0 - versione iniziale |
| Functional Designers | Giuseppe Lepore; Martina Camatel; Maria del Pilar Zamora |
| Module/Area | FI / Intercompany Reconciliation / SAP FMS |
| Business Process | Intercompany Reconciliation - Processi 001 e 002 |
| Development Type | Customizing, ABAP enhancement, report custom, job scheduling |
| Direction/Interface | Inbound data extraction via RFC diretto AFS -> FMS; elaborazione interna FMS |

## Version History

| Versione | Data | Autore | Modifiche |
|----------|------|--------|-----------|
| 1.0 | 2026/08/21 | Giuseppe Lepore; Martina Camatel; Maria del Pilar Zamora | Prima stesura analisi funzionale e tecnica. |

## References

| Tipo documento | Nome documento / fonte | ID |
|----------------|------------------------|-----|
| Guida customizing ICR AFS | ICR_Benetton_Customizing_V01 | 001 |
| Guida processo ICR AFS | ICR_Guida_processo 001_V00 | 002 |
| Analisi TO-BE | Attivazione ICR in SAP FMS | 003 |
| SAP Help Portal | SAP Intercompany Reconciliation - processi 001/002/003 e fasi operative | 004 |

---

## 1. Executive Summary

Il presente documento integra l'analisi tecnico-funzionale per l'attivazione del processo ICR (Intercompany Reconciliation) in SAP FMS, con l'obiettivo di replicare e razionalizzare le logiche già adottate in AFS e di introdurre le evoluzioni richieste dal business.

Il modello proposto abilita la riconciliazione intercompany tramite i processi **001 (Partite Aperte)** e **002 (Conti Co.Ge gestiti a saldo)**, includendo estrazione dati via RFC, normalizzazione dei dati, regole di restrizione, mapping multi-trading partner, assegnazione automatica, caricamento manuale controllato e schedulazione batch giornaliera.

---

## 2. Overview e obiettivi

SAP ICR consente il controllo periodico dei documenti contabili intercompany e supporta le attività di chiusura attraverso selezione dati, assegnazione automatica/manuale, riconciliazione, comunicazione e correzione delle differenze. Il modello standard opera a livello di company e trading partner e confronta i documenti principalmente in divisa di transazione per ridurre differenze legate a conversioni valutarie.

Per Benetton, l'attivazione in FMS deve garantire continuità rispetto all'attuale processo AFS, ma anche maggiore controllo sui casi particolari:
- Mapping di più trading partner verso una stessa società G/L
- Esclusioni custom durante l'estrazione
- Gestione della divisa 2 e il settore contabile
- Allineamento dei dati caricati nel ledger speciale I2

### 2.1 Macro-blocchi di intervento

| Area | Descrizione | Output atteso |
|------|-------------|---------------|
| Attività ABAP | Tabella/custom set di mapping, transazione ZICR_LOAD_MANUAL, report ZICR_DATA_BALANCE, set-up RFC. Inserimento campo GSBER in selection screen FBICR1, FBICR2, e ZICR_DATA_BALANCE | Oggetti tecnici attivi, trasportati e documentati. |
| BAdI/User-exit | Adeguamento FB_ICRC_001, ZRESTRICT_SELECTION, ZFB_RC_ASSIGNMENT, ZFSCD_SL_BADI_VZK, user-exit Z245/Z246/Z247/Z248. | Business rules coerenti tra P001 e P002. |
| Batch chain | Schedulazione sequenziale dei job FMS/AFS/FMS con varianti dedicate. | Esecuzione automatica giornaliera monitorabile. |
| Controlli e test | Piano test positivo/negativo, riconciliazione manuale, regressione e monitoraggio job. | Evidenza di accettazione funzionale e tecnica. |

> **Decisione architetturale chiave:** FMS viene confermato come sistema di riconciliazione centrale. AFS resta sorgente per le società residenti su AFS e invia/espone i dati tramite RFC diretto e catene batch dedicate.

---

## 3. Scope funzionale e prerequisiti

### 3.1 Scope IN

- Attivazione e adeguamento del processo ICR in SAP FMS per processi 001 e 002.
- Gestione dei dati provenienti sia da FMS sia da AFS tramite destinazioni RFC dedicate per ambiente.
- Replica delle logiche custom AFS necessarie per coerenza con il modello operativo esistente (transazione ZICR_LOAD_MANUAL e report ZICR_DATA_BALANCE).
- Introduzione del mapping N trading partner -> 1 società G/L per scenari come N3/RON3 -> N3.
- Schedulazione batch giornaliera e definizione delle dipendenze tra job.
- Estensione dei report/display custom con **Settore Contabile (BSEG-GSBER)** e **Divisa 2 (BKPF-HWAE2)**.
- Implementazione BAdI attive in AFS.

### 3.2 Scope OUT / non obiettivi

- Revisione del modello di consolidamento di gruppo non direttamente collegata a ICR.
- Modifica massiva delle anagrafiche trading partner, salvo correzioni puntuali emerse dai test.
- Sostituzione del processo ICR con SAP ICMR, salvo valutazione progettuale separata.
- Automazione delle scritture correttive oltre le funzionalità standard o già previste nel perimetro.

### 3.3 Prerequisiti applicativi

| Prerequisito | Dettaglio | Owner suggerito |
|-------------|-----------|-----------------|
| Customizing società da riconciliare | Verifica parametri per P001/P002, sorgenti dati, tipo trasmissione e RFC. | FI Functional |
| Set ICR | Manutenzione ZICR_BUKRS, ZICR_VBUND, ZICR_VBUND2, ZICR_SETP001, ZICR_SETP002, ZICR_MASTERDATA_EXCLUDE, ZICR_BLART_EXCLUDE. | FI Functional |
| RFC destination | FIDCLNT400, FIQCLNT400, FIPCLNT400 e corrispondenti ambienti non produttivi. | Basis / Integration |
| Oggetti ABAP | Programmi, BAdI, user-exit e strutture Z disponibili in ambiente di sviluppo FMS. | ABAP |
| Autorizzazioni | Ruoli per esecuzione FBICS*/FBICA*, ZICR*, SM37, gestione varianti e lettura log. | Security |

---

## 4. Architettura applicativa e flusso end-to-end

Il processo end-to-end mantiene FMS come hub di riconciliazione. I documenti FMS vengono selezionati localmente; i documenti AFS vengono letti tramite RFC diretto o preparati da job dedicati nel sistema sorgente e successivamente storicizzati nel database ICR del sistema di riconciliazione.

### 4.1 Flusso logico

1. **Preparazione dati:** aggiornamento set di inclusione/esclusione, disponibilità RFC e anagrafiche trading partner coerenti.
2. **Data selection P001:** selezione open items tramite FBICS1 / FBICRC001_DATA_SEL con eventuale restrizione della BAdI ZRESTRICT_SELECTION.
3. **Data assignment P001:** assegnazione automatica con FBICA1 / FBICRC001_DATA_ASSIGN e logiche della BAdI ZFB_RC_ASSIGNMENT.
4. **Preparazione P002 AFS:** esecuzione FBICRC002_DOCNR_SELECT nel sistema sorgente per normalizzazione/campi supplementari.
5. **Data selection P002 FMS:** caricamento in FBICRC002A tramite FBICS2 / FBICRC002_DATA_SEL con eventuale modifiche della BAdI ZFB_ICRC_002 e restrizione della BAdI ZRESTRICT_SELECTION.
6. **Data assignment P002:** attribuzione documenti a saldo con FBICA2 / FBICRC002_DATA_ASSIGN e logiche della BAdI ZFB_RC_ASSIGNMENT.
7. **Reconciliation manuale:** analisi delle differenze, controllo partite a somma zero e comunicazione verso i referenti contabili.
8. **Monitoraggio:** controllo job, spool, log applicativi, protocollo mail e tabelle ICR.

> **Nota tecnica:** Le logiche di selezione devono essere mantenute coerenti tra P001 e P002, pur essendo implementate in punti tecnici diversi: BAdI ZRESTRICT_SELECTION per P001 e user-exit/regole ledger per P002.

---

## 5. Disegno tecnico-funzionale

### 5.1 Mapping custom relazioni ICR per più trading partner

**Business case:** la company code N3 deve poter riconciliare documenti associati a trading partner N3 e RON3 come se facessero riferimento alla stessa controparte logica. Lo standard ICR non copre in modo completo il rapporto 1 company code a N trading partner intercambiabili ai fini dell'assegnazione automatica.

La soluzione prevede l'introduzione di una **tabella custom di mapping ZICR_TP_MAP** che in fase di selezione dei documenti, consenta di derivare correttamente la Società G/L (RCOMP) in base alla relazione intercompany stabilita nella tabella, tramite le BAdI FB_ICRC_001 (P001) e ZFB_ICRC_002 (P002) nel sistema di riconciliazione FMS.

#### Struttura tabella ZICR_TP_MAP

| Campo | Descrizione | Regola / nota |
|-------|-------------|---------------|
| MANDT | Client SAP | Campo tecnico chiave. |
| OBUKRS | Soc Origine | Società Origine nella registrazione IC |
| RASSC | Trading Partner | Trading partner nella registrazione IC |
| RCOMP | Società G/L di riconciliazione | Valore target utilizzato per attribuzione ICR. |
| ACTIVE | Flag attivazione | X = mapping valido; blank = escluso. |
| VALID_FROM | Data inizio validità | Obbligatoria in caso di storicità. |
| VALID_TO | Data fine validità | Default suggerito: 31.12.9999. |

#### Esempio dati

| MANDT | OBUKRS | RASSC | RCOMP | ACTIVE | VALID_FROM | VALID_TO |
|-------|--------|-------|-------|--------|------------|----------|
| 100 | N3 | N5 | N3 | X | 01.01.2026 | 31.12.9999 |
| 100 | N3 | BHX3 | RON3 | X | 01.01.2026 | 31.12.9999 |

#### 5.1.1 Criteri di implementazione

- La tabella custom ZICR_TP_MAP deve essere mantenibile tramite SM30 o transazione custom protetta da autorizzazione.
- In caso di sovrapposizione temporale per lo stesso RASSC, il programma deve bloccare il salvataggio o segnalare errore applicativo.
- La lettura deve filtrare solo record ACTIVE = X e validi alla data di riferimento documento o alla data di esecuzione, in base alla chiave funzionale concordata.

### 5.2 Creazione della transazione custom ZICR_LOAD_MANUAL

La transazione ZICR_LOAD_MANUAL centralizza l'esecuzione manuale delle fasi ICR, supportando l'esecuzione sequenziale di selezione, assegnazione e riconciliazione per P001 e P002. Deve inoltre inviare via e-mail un protocollo con esito, errori e numero documenti attribuiti automaticamente.

Il caricamento inizia con la **fase 1** relativa al processo 001 - partite aperte:
- Tramite la transazione **FBICS1** vengono selezionati e storicizzati nella tabella FBICRC001A le partite aperte di contabilità generale e le partite Clienti/Fornitori oggetto di riconciliazione intercompany.
- Tramite la transazione **FBICA1**, le partite vengono attribuite in base alle regole di riconciliazione.

Nella **fase 2** vengono eseguite le rispettive operazioni di riconciliazione dei documenti dei conti Co.Ge gestiti a saldo:
- Tramite la transazione **ZICR2** il sistema individua il documento FI corrispondente e inserisce le informazioni chiave del documento FI nei campi FAGL_* della tabella FBICRC002A; il numero corretto del documento FI sarà contenuto in FAGL_DOCNR.
- Tramite la transazione **FBICS2** vengono selezionati e storicizzati nella tabella FBICRC002A i documenti dei conti Co.Ge gestiti a saldo.
- Tramite la transazione **FBICA2**, i documenti dei conti Co.Ge gestiti a saldo vengono attribuiti in base alle regole di riconciliazione.

#### 5.2.1 Requisiti funzionali della transazione

| Requisito | Descrizione | Priorità |
|-----------|-------------|----------|
| Selezione fasi | Flag per eseguire P001, P002 o entrambi, con controllo coerenza varianti. | Must |
| Varianti protette | Input varianti job/programmi con default JOB_ICR_P1, JOB_ICR, JOB_ICR_FMS, JOB_ICR_P2. | Must |
| Invio mail | Campo destinatari e flag invio mail; allegato o corpo mail con esito, log, counts e errori. | Should |
| Gestione errori | Interruzione controllata se una fase propedeutica va in errore. | Must |
| Log applicativo | Scrittura su application log standard | Should |

### 5.3 Creazione del report custom ZICR_DATA_BALANCE

Il report ZICR_DATA_BALANCE legge principalmente le tabelle FBICRC001A e FBICRC002A e valorizza le strutture:
- ZICR_S_DATA_BALANCE
- ZICR_S_DATA_BALANCE_DISPLAY
- ZICR_S_DATA_BALANCE_DISPLAY_01

L'integrazione richiesta riguarda **Settore Contabile (BSEG-GSBER)** e **Divisa 2 (BKPF-HWAE2)**.

| Campo | Origine | Strutture da estendere | Controllo richiesto |
|-------|---------|------------------------|---------------------|
| GSBER | BSEG-GSBER / campi ICR già alimentati | ZICR_S_DATA_BALANCE; ZICR_S_DATA_BALANCE_DISPLAY; ZICR_S_DATA_BALANCE_DISPLAY_01 | Verificare dominio, lunghezza e label ALV. |
| HWAE2 | BKPF-HWAE2 / campi ICR o logica supplementare | ZICR_S_DATA_BALANCE; ZICR_S_DATA_BALANCE_DISPLAY; ZICR_S_DATA_BALANCE_DISPLAY_01 | Verificare mapping P001/P002 e output display. |

> **Rischio:** Se il nome campo differisce tra tabelle ICR e strutture Z, MOVE-CORRESPONDING non valorizza il dato. È necessario un unit test tecnico sul popolamento dei campi e un test funzionale sull'ALV/display.

Poiché i campi sono già presenti nelle tabelle ICR di origine, l'estensione delle strutture Z consente la valorizzazione automatica tramite `SELECT * INTO CORRESPONDING FIELDS` e successivi `MOVE-CORRESPONDING`, purché nomi e tipi campo siano coerenti tra origine, struttura intermedia e struttura display.

### 5.4 Integrazione del campo settore contabile (BSEG-GSBER)

Oltre all'integrazione del campo nell'output del report custom, è richiesto anche il suo inserimento come parametro input nelle seguenti transazioni:
- FBICR1
- FBICR2
- ZICR_DATA_BALANCE

### 5.5 Set-up collegamento RFC

Per le società residenti in AFS non è richiesta parametrizzazione locale nel sistema sorgente come sistema di riconciliazione; nel customizing di FMS, nodo Società da riconciliare, deve essere assegnata la destinazione RFC per le sorgenti dati rilevanti e per il tipo trasmissione asincrono tramite collegamento RFC diretto.

| Processo | Sorgente dati | Tipo trasmissione | Destinazioni RFC |
|----------|---------------|-------------------|------------------|
| P001 | Partite aperte clienti/fornitori; partite aperte Co.Ge. | Asincrono tramite RFC diretto | FIDCLNT400; FIQCLNT400; FIPCLNT400 |
| P002 | Documenti del processo attuale / conti Co.Ge. a saldo | Asincrono tramite RFC diretto | FIDCLNT400; FIQCLNT400; FIPCLNT400 |

---

## 6. Implementazioni BAdI, user-exit e regole di selezione

### 6.1 Matrice BAdI/user-exit

| Oggetto | Processo | Punto di utilizzo | Responsabilità funzionale |
|---------|----------|-------------------|---------------------------|
| FB_ICRC_001 / ZRESTRICT_SELECTION | P001 | Carico dati FBICS1 / CHANGE_DATA_TABLE | Restrizione dati, normalizzazione divisa, troncamento zeri, controlli riconciliazione manuale. |
| FB_ICRC_001 / MAP_COMPANY_IDS | P001/P002 | Mapping company IDs | Normalizzazione rapporto RASSC/RCOMP secondo ZICR_TP_MAP. |
| ZFB_ICRC_002 | P002 | Carico dati FBCS2 / CHANGE_DATA_TABLE | Aggiornare stato di processo dopo assegnazione manuale; Correggere FAGL_DOCNR; Riallineare importi, segni e valute da BKPF/BSEG; Rimuovere zeri iniziali; Rimappare RASSC tramite ZICR_VBUND. |
| ZFB_RC_ASSIGNMENT | P001/P002 | Assegnazione automatica | Disassegnazione documenti con Reference blank e controlli post-matching. |
| ZGGBR400 - Z245/Z246/Z247/Z248 | P002 | Regole di selezione ledger I2 | Esclusioni e controlli su riferimento/VBUND nel processo 002. |
| ZFB_RC_PRESENTATION | P001/P002 | Presentazione dati ICR | Eventuale adattamento display/icone/stati. Visualizzare con status blank le partite disassegnate manualmente. |

### 6.2 Restrict selection e criteri di esclusione

Le logiche di restrizione devono escludere dall'ICR documenti non rilevanti o potenzialmente distorsivi. Per P001 sono implementate in ZRESTRICT_SELECTION; per P002 sono applicate nel flusso di upload verso il ledger speciale I2 tramite regola di selezione e user-exit Z245 nel programma ZGGBR400.

#### 6.2.3 Normalizzazioni dati

- **Troncamento divisa:** uniformare il codice valuta troncando il 4° e 5° digit tramite ZRESTRICT_SELECTION per P001, a posteriori e user-exit E02 nel programma ZRGIMF000 per P002 online.
- **Troncamento zeri iniziali:** normalizzazione numero documento in ZRESTRICT_SELECTION per P001 e FBICRC002_DOCNR_SELECT / ZICR2 per P002.
- **Divise supplementari:** per P002, recupero della divisa interna e della divisa interna 2 dal documento contabile e trasferimento verso lo Special Ledger.
- **Numero documento FI:** riporto del numero documento FI nel campo documento di riferimento, con FAGL_DOCNR come chiave per individuazione corretta del documento FI.

### 6.4 Modifica dati tabella record ICR – P002

Il metodo interviene su CT_DATA, dopo l'assegnazione/abbinamento dei record ICR, per:
- Aggiornare lo stato di processo PSTAT dopo assegnazione manuale
- Correggere il numero documento FI FAGL_DOCNR in casi con più documenti FI candidati
- Riallineare importi, segni e valute da BKPF/BSEG
- Rimuovere zeri iniziali da alcuni numeri documento
- Rimappare il campo partner company RASSC tramite tabella custom ZICR_VBUND

In particolare:
- Dopo un'assegnazione manuale, forza lo stato PSTAT a **080** o **070** in base al tipo record RTYPE.
- Per assegnazioni non manuali, corregge il documento FI FAGL_DOCNR cercando in BKPF i documenti con stesso riferimento AWTYP/AWKEY e scegliendo quello coerente con il conto RACCT tramite BSEG-HKONT.
- Aggiorna importi e valute da BSEG/BKPF, gestendo il segno dare/avere con SHKZG.
- Elimina gli zeri iniziali da FAGL_DOCNR e REFNR.
- Rimappa il trading partner RASSC usando la tabella custom ZICR_VBUND.

### 6.5 Assegnazione automatica e gestione Reference blank

Nella BAdI ZFB_RC_ASSIGNMENT viene gestito il caso di partite con campo Reference vuoto. Lo standard può interpretare il blank come valore comune e attribuire automaticamente documenti non realmente correlati. La logica custom deve quindi disassegnare tali match o impedirne la conferma automatica, lasciandoli all'analisi manuale.

| Scenario | Comportamento richiesto | Messaggio / log |
|----------|------------------------|-----------------|
| Reference valorizzato e criteri coerenti | Assegnazione automatica consentita. | Log informativo con numero partite assegnate. |
| Reference blank su più documenti | Disassegnazione o blocco auto-assignment. | Warning/errore funzionale per analisi manuale. |
| Somma partite manuali diversa da zero | Blocco conferma assegnazione manuale. | Messaggio errore: somma partite non pari a zero. |

---

## 7. Scheduling batch e operatività

La schedulazione deve garantire il corretto ordine di esecuzione: prima il caricamento/assegnazione P001 in FMS, poi la preparazione P002 in AFS, infine selezione e assegnazione P002 in FMS. Le dipendenze devono preferibilmente essere definite tramite **start condition 'After job'** invece che solo orario fisso.

| Sequenza | Job | Sistema | Programmi | Variante | Dipendenza |
|----------|-----|---------|-----------|----------|------------|
| 1 | FI_ICR_CARICAMENTO_FMS_1 | FMS | FBICRC001_DATA_SEL; FBICRC001_DATA_ASSIGN | JOB_ICR_P1 | Start giornaliero o evento. |
| 2 | FI_ICR_CARICAMENTO_AFS | AFS | FBICRC002_DOCNR_SELECT | JOB_ICR | Dopo completamento job 1. |
| 3 | FI_ICR_CARICAMENTO_FMS_2 | FMS | FBICRC002_DATA_SEL; FBICRC002_DOCNR_SELECT; FBICRC002_DATA_ASSIGN | JOB_ICR_FMS; JOB_ICR; JOB_ICR_P2 | Dopo completamento job 2. |

### 7.1 Monitoraggio operativo

| Controllo | Strumento | Frequenza | Azione in caso errore |
|-----------|-----------|-----------|----------------------|
| Stato job | SM37 / alerting | Giornaliera | Analizzare job log e rieseguire da step fallito se consistente. |
| Spool programmi | SP01 / SM37 spool | Giornaliera | Verificare numero documenti selezionati e assegnati. |
| Tabelle ICR | SE16N/ALV su FBICRC001A, FBICRC002A | Su richiesta / chiusura | Confrontare volumi con periodo precedente e individuare scostamenti. |
| Log mail | Protocollo ZICR_LOAD_MANUAL / mail | Per esecuzioni manuali | Conservare evidenze in cartella di controllo chiusura. |

---

## 8. Data model, controlli e governance

### 8.1 Tabelle e strutture principali

| Oggetto | Tipo | Utilizzo |
|---------|------|----------|
| FBICRC001A | Tabella standard ICR | Documenti P001 - open items Co.Ge. e oggetti rilevanti per la riconciliazione. |
| FBICRC002A | Tabella standard ICR | Documenti P002 - conti Co.Ge. a saldo / ledger I2. |
| ZICR_TP_MAP | Tabella custom proposta | Mapping RASSC -> RCOMP per gestione N trading partner verso 1 società G/L. |
| ZICR_S_DATA_BALANCE* | Strutture custom | Strutture intermedie/display per report ZICR_DATA_BALANCE. |
| Set ZICR_* | Customizing set | Restrizioni per company, trading partner, conti, master data e tipi documento. |

### 8.2 Controlli di qualità dati

- Confronto volumi tra AFS e FMS per company code, periodo, processo e ledger.
- Verifica documenti con transaction currency pari a zero o codice valuta anomalo.
- Verifica record senza RASSC/RCOMP o con mapping non presente in ZICR_TP_MAP.
- Verifica partite assegnate automaticamente con Reference blank, da bloccare o ricondurre a processo manuale.
- Verifica coerenza tra FAGL_DOCNR, REFDOCNR e documento FI originale per P002.

> **Raccomandazione:** Introdurre una query/report di controllo pre-chiusura che evidenzi: documenti esclusi dai set, documenti con valuta anomala, partner non mappati, reference blank e differenze tra source system e tabelle ICR.

---

## 9. Piano di test

| ID | Scenario | Prerequisito | Risultato atteso | Esito |
|----|----------|--------------|------------------|-------|
| TC01 | P001 - selezione documenti FMS inclusi nei set | Company, trading partner e conto presenti nei set | Documenti caricati in FBICRC001A. | Da eseguire |
| TC02 | P001 - esclusione master data fittizi | Codice presente in ZICR_MASTERDATA_EXCLUDE | Documento escluso e log coerente. | Da eseguire |
| TC03 | P002 - caricamento da AFS via job | RFC attivo e variante JOB_ICR corretta | FBICRC002_DOCNR_SELECT completato senza errori. | Da eseguire |
| TC04 | Mapping N3/RON3 -> N3 | Record attivi in ZICR_TP_MAP | Partite riconciliate rispetto a RCOMP N3. | Da eseguire |
| TC05 | Reference blank | Due o più documenti con riferimento vuoto | Nessuna assegnazione automatica impropria. | Da eseguire |
| TC06 | Troncamento divisa | Codice divisa con 4°/5° digit valorizzato | Valore finale coerente a 3 digit. | Da eseguire |
| TC07 | Numero documento con zeri iniziali | Documento con zeri iniziali nel riferimento | Riferimento normalizzato correttamente. | Da eseguire |
| TC08 | Campi GSBER/HWAE2 nel report | Dati presenti nelle tabelle ICR | Campi visibili e valorizzati in ZICR_DATA_BALANCE. | Da eseguire |
| TC09 | Assegnazione manuale con somma diversa da zero | Selezione partite sbilanciate | Errore bloccante in fase di conferma. | Da eseguire |
| TC10 | Catena batch completa | Job schedulati con dipendenze corrette | Esecuzione sequenziale e protocollo finale OK. | Da eseguire |

---

## 10. Operational considerations

| Tema | Considerazione | Mitigazione suggerita |
|------|---------------|----------------------|
| Governance set | La manutenzione non controllata dei set può alterare il perimetro ICR. | Richiedere approvazione FI e tracciamento modifiche. |
| Performance | Lettura RFC e selezioni su grandi volumi possono impattare la finestra batch. | Eseguire test volumetrici e valutare indici/filtri/parallelismi. |
| Riesecuzione job | Riesecuzioni parziali possono duplicare o sovrascrivere dati se non gestite. | Definire procedura di restart per processo e periodo. |
| Audit | Le modifiche a mapping e set devono essere ricostruibili. | Attivare log tabella o change document per oggetti custom. |
| Sicurezza | ZICR_LOAD_MANUAL consente esecuzioni critiche. | Limitare accesso a utenti autorizzati e registrare esecuzioni. |
| Allineamento FMS/AFS | Logiche diverse tra sistemi possono produrre esiti non coerenti. | Comparare codice/exit AFS e FMS e formalizzare deviazioni accettate. |

---

## 11. Open points & decision log

| ID | Descrizione | Impatto | Owner | Status |
|----|-------------|---------|-------|--------|
| OP01 | Confermare se MAP_COMPANY_IDS deve intervenire sulla fase di selezione dei dati ICR, assignment o entrambe le fasi. | Alto | FI/ABAP | Open |
| OP02 | Confermare data di validità mapping: data documento, data registrazione o data esecuzione. | Medio | FI | Open |
| OP03 | Confermare lista definitiva company code/trading partner Benetton in scope. | Alto | Business/FI | Open |
| OP04 | Verificare replica completa exit Z245-Z248 da AFS a FMS e necessità di adattamento per FMS. | Alto | ABAP | Open |
| OP05 | Definire destinatari e formato del protocollo mail ZICR_LOAD_MANUAL. | Medio | Business/FI | Open |
| OP06 | Confermare gestione documenti con divisa transazione/importo pari a zero nel P002. | Alto | FI/ABAP | Open |
| OP07 | Validare orari definitivi della catena batch in base alla finestra di chiusura. | Medio | Operations | Open |

---

## 12. Appendix — Checklist di readiness al go-live

| Area | Checklist | Completato |
|------|-----------|------------|
| Customizing | Società da riconciliare configurate per P001/P002 con RFC corrette. | ☐ |
| ABAP | BAdI, user-exit, report e transazione custom attivi e trasportati. | ☐ |
| Dati | Set ZICR_* completi e approvati dal business. | ☐ |
| Mapping | ZICR_TP_MAP popolata, validata e protetta. | ☐ |
| Batch | Job schedulati con dipendenze e monitoraggio in SM37. | ☐ |
| Test | Test case TC01-TC10 eseguiti con evidenze. | ☐ |
| Security | Ruoli e autorizzazioni assegnati agli utenti di processo. | ☐ |
| Runbook | Procedura operativa e restart procedure condivise con Operations. | ☐ |
