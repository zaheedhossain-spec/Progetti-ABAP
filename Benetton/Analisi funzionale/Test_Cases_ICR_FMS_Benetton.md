# Benetton | ICR FMS — Piano di Test

**Documento di riferimento:** Analisi_Tecnico_Funzionale_ICR_FMS_Benetton_v1.0
**Versione:** 1.0
**Data:** 2026/08/21

---

## Test Cases

| ID | Scenario | Prerequisito | Risultato atteso | Esito |
|----|----------|--------------|------------------|-------|
| TC01 | P001 - selezione documenti FMS inclusi nei set | Company, trading partner e conto presenti nei set ZICR_BUKRS, ZICR_VBUND, ZICR_SETP001 | Documenti caricati in FBICRC001A. | Da eseguire |
| TC02 | P001 - esclusione master data fittizi | Codice presente in ZICR_MASTERDATA_EXCLUDE | Documento escluso dalla selezione e log coerente. | Da eseguire |
| TC03 | P002 - caricamento da AFS via job batch | RFC attivo (FIDCLNT400/FIQCLNT400/FIPCLNT400) e variante JOB_ICR corretta | FBICRC002_DOCNR_SELECT completato senza errori; dati presenti in FBICRC002A. | Da eseguire |
| TC04 | Mapping N trading partner -> 1 società G/L (N3/RON3 -> N3) | Record attivi in ZICR_TP_MAP con ACTIVE = X e validità corretta | Partite riconciliate rispetto a RCOMP N3 indipendentemente dal trading partner originale. | Da eseguire |
| TC05 | Reference blank - nessuna assegnazione automatica impropria | Due o più documenti IC con campo Reference vuoto | BAdI ZFB_RC_ASSIGNMENT disassegna i match; documenti lasciati ad analisi manuale. | Da eseguire |
| TC06 | Troncamento divisa (normalizzazione a 3 digit) | Codice divisa con 4° e/o 5° digit valorizzato | Valore finale coerente a 3 digit dopo passaggio in ZRESTRICT_SELECTION (P001) / user-exit E02 (P002). | Da eseguire |
| TC07 | Numero documento con zeri iniziali | Documento con zeri iniziali nel campo riferimento | Riferimento normalizzato correttamente (zeri iniziali rimossi). | Da eseguire |
| TC08 | Campi GSBER e HWAE2 visibili nel report ZICR_DATA_BALANCE | Dati presenti nelle tabelle ICR (FBICRC001A / FBICRC002A) con GSBER e HWAE2 valorizzati | Campi visibili e correttamente valorizzati nell'ALV del report ZICR_DATA_BALANCE. | Da eseguire |
| TC09 | Assegnazione manuale con somma partite diversa da zero | Selezione di partite IC con importi sbilanciati | Errore bloccante in fase di conferma assegnazione manuale. | Da eseguire |
| TC10 | Catena batch completa end-to-end | Job schedulati con dipendenze corrette (After job): FMS P001 -> AFS P002 -> FMS P002 | Esecuzione sequenziale senza overlap; protocollo finale OK; log e mail coerenti. | Da eseguire |

---

## Dettaglio scenari di test

### TC01 — P001: Selezione documenti FMS

**Processo:** 001 (Partite Aperte)
**Transazione:** FBICS1
**BAdI coinvolta:** ZRESTRICT_SELECTION

**Passi:**
1. Verificare che i set ZICR_BUKRS, ZICR_VBUND, ZICR_SETP001 contengano le company code e i trading partner di test.
2. Eseguire FBICS1 con la variante JOB_ICR_P1.
3. Verificare in SE16N che i documenti attesi siano presenti in FBICRC001A.

**Criteri di accettazione:**
- Tutti i documenti appartenenti al perimetro definito nei set sono presenti in FBICRC001A.
- Nessun documento escluso dai set appare nella tabella.

---

### TC02 — P001: Esclusione master data fittizi

**Processo:** 001
**Set:** ZICR_MASTERDATA_EXCLUDE

**Passi:**
1. Inserire un codice master data fittizio nel set ZICR_MASTERDATA_EXCLUDE.
2. Creare/individuare un documento IC collegato a tale master data.
3. Eseguire FBICS1.
4. Verificare che il documento non sia presente in FBICRC001A.

**Criteri di accettazione:**
- Documento escluso dalla selezione.
- Log applicativo riporta l'esclusione.

---

### TC03 — P002: Caricamento da AFS via job

**Processo:** 002
**Programma:** FBICRC002_DOCNR_SELECT
**Sistema sorgente:** AFS via RFC

**Passi:**
1. Verificare connettività RFC (FIDCLNT400 / FIQCLNT400 / FIPCLNT400) tramite SM59.
2. Eseguire il job FI_ICR_CARICAMENTO_AFS con variante JOB_ICR.
3. Verificare completamento in SM37 senza errori.
4. Controllare i dati caricati in FBICRC002A.

**Criteri di accettazione:**
- Job completato con status "Finished".
- Dati P002 presenti in FBICRC002A con FAGL_DOCNR correttamente valorizzato.

---

### TC04 — Mapping N trading partner -> 1 società G/L

**Tabella custom:** ZICR_TP_MAP
**BAdI:** FB_ICRC_001 / MAP_COMPANY_IDS

**Passi:**
1. Popolare ZICR_TP_MAP con mapping di test (es. N3/N5 -> N3, N3/BHX3 -> RON3).
2. Creare documenti IC con trading partner N5 e BHX3 nella company code N3.
3. Eseguire la selezione P001 (FBICS1) e P002 (FBICS2).
4. Verificare che il campo RCOMP sia derivato secondo il mapping.

**Criteri di accettazione:**
- Documenti con TP diversi ma mappati alla stessa RCOMP vengono riconciliati insieme.
- Record con ACTIVE = blank o fuori validità temporale sono ignorati.

---

### TC05 — Reference blank: nessuna assegnazione impropria

**BAdI:** ZFB_RC_ASSIGNMENT

**Passi:**
1. Individuare almeno 2 documenti IC con campo Reference vuoto.
2. Eseguire assegnazione automatica (FBICA1 per P001 / FBICA2 per P002).
3. Verificare che i documenti con Reference blank NON siano stati assegnati automaticamente.

**Criteri di accettazione:**
- Documenti con Reference blank restano nello stato "non assegnato".
- Warning/log funzionale generato per analisi manuale.

---

### TC06 — Troncamento divisa

**BAdI:** ZRESTRICT_SELECTION (P001), user-exit E02 in ZRGIMF000 (P002)

**Passi:**
1. Individuare un documento con codice divisa a 5 caratteri (es. USDXX).
2. Eseguire selezione P001 e P002.
3. Verificare che il codice divisa sia troncato a 3 caratteri in FBICRC001A / FBICRC002A.

**Criteri di accettazione:**
- Codice divisa normalizzato a 3 digit (es. USD).
- Nessun errore di conversione o perdita dati.

---

### TC07 — Zeri iniziali nel numero documento

**BAdI:** ZRESTRICT_SELECTION (P001), FBICRC002_DOCNR_SELECT / ZICR2 (P002)

**Passi:**
1. Individuare un documento con zeri iniziali nel campo riferimento (es. 0000012345).
2. Eseguire selezione e verificare normalizzazione in tabelle ICR.

**Criteri di accettazione:**
- Il riferimento è memorizzato senza zeri iniziali (es. 12345).
- L'assegnazione automatica funziona correttamente dopo la normalizzazione.

---

### TC08 — Campi GSBER e HWAE2 nel report

**Report:** ZICR_DATA_BALANCE
**Strutture:** ZICR_S_DATA_BALANCE, ZICR_S_DATA_BALANCE_DISPLAY, ZICR_S_DATA_BALANCE_DISPLAY_01

**Passi:**
1. Verificare che i campi GSBER e HWAE2 siano presenti nelle strutture Z (SE11).
2. Individuare documenti con GSBER e HWAE2 valorizzati nelle tabelle ICR.
3. Eseguire ZICR_DATA_BALANCE.
4. Verificare che le colonne GSBER e HWAE2 siano visibili e correttamente valorizzate nell'ALV.

**Criteri di accettazione:**
- Colonne visibili nell'output ALV.
- Valori coerenti con i dati delle tabelle ICR sorgente.
- MOVE-CORRESPONDING funziona correttamente (nomi campo allineati).

---

### TC09 — Assegnazione manuale: somma diversa da zero

**Passi:**
1. Nella transazione di riconciliazione, selezionare manualmente partite IC con somma importi != 0.
2. Tentare la conferma dell'assegnazione.

**Criteri di accettazione:**
- Sistema blocca la conferma con messaggio di errore ("somma partite non pari a zero").
- L'utente non può procedere fino a quando la selezione non è bilanciata.

---

### TC10 — Catena batch completa

**Job:** FI_ICR_CARICAMENTO_FMS_1 -> FI_ICR_CARICAMENTO_AFS -> FI_ICR_CARICAMENTO_FMS_2

**Passi:**
1. Schedulare i 3 job con dipendenze "After job".
2. Monitorare in SM37 l'esecuzione sequenziale.
3. Al completamento, verificare:
   - Dati P001 in FBICRC001A.
   - Dati P002 in FBICRC002A.
   - Log e spool coerenti.
   - Mail di protocollo inviata (se ZICR_LOAD_MANUAL configurato).

**Criteri di accettazione:**
- Tutti i job completati con status "Finished" nell'ordine corretto.
- Nessuna sovrapposizione temporale.
- Volumi coerenti con le aspettative.
- Protocollo finale contiene esito, contatori e eventuali errori.
