# Documentazione Tecnica — ZICR_DATA_BALANCE

## 1. Informazioni generali

| Campo | Valore |
|---|---|
| **Nome programma** | ZICR_DATA_BALANCE |
| **Tipo** | Report (eseguibile) |
| **Area funzionale** | FI — Intercompany Reconciliation (ICR) |
| **Cliente** | Benetton |
| **Descrizione** | Report per la visualizzazione e riconciliazione dei saldi intercompany tra società del gruppo, con dati di stato patrimoniale e conto economico |

---

## 2. Scopo del programma

Il report ZICR_DATA_BALANCE estrae i dati di riconciliazione intercompany dalle tabelle ICR standard SAP (`FBICRC001A` per lo stato patrimoniale e `FBICRC002A` per il conto economico), li arricchisce con informazioni da diverse tabelle custom e standard, e li presenta in un ALV grid con diversi livelli di aggregazione.

Il programma permette di confrontare i saldi tra due società del gruppo (company e partner) per un dato anno/periodo, mostrando per ogni riga il conto contabile, la voce di bilancio riclassificata, gli importi in valuta di transazione e valuta locale, e lo stato di elaborazione ICR.

---

## 3. Schermata di selezione

### Blocco 1 — Parametri di selezione

| Parametro | Tabella.Campo | Tipo | Obbligatorio | Note |
|---|---|---|---|---|
| `S_RYEAR` | FBICRC001A-RYEAR | Select-Option | Si | Anno di riferimento, default = anno corrente. No estensione, no intervalli |
| `S_MONAT` | BKPF-MONAT | Select-Option | Si | Periodo contabile, default = 1. No estensione, no intervalli |
| `S_MONAT2` | BKPF-MONAT | Select-Option | No | Periodo calcolato internamente (nascosto, NO-DISPLAY) |
| `S_RCOMP` | FBICRC001A-RCOMP | Select-Option | No | Società (company code) |
| `S_RACCT` | FBICRC001A-RACCT | Select-Option | No | Conto contabile (nascosto, NO-DISPLAY) |
| `S_RASSC` | FBICRC001A-RASSC | Select-Option | No | Società partner (associated company) |

### Blocco 2 — Livello di dettaglio

| Parametro | Tipo | Descrizione |
|---|---|---|
| `PR_R0` | Radio button (default) | Massimo dettaglio: mostra stato elaborazione, conto, voce di bilancio |
| `PR_R1` | Radio button | Senza stato elaborazione |
| `PR_R2` | Radio button | Senza conto contabile e descrizione |
| `PR_R3` | Radio button | Minimo dettaglio: solo voce di bilancio e importi |

---

## 4. Logica di elaborazione — Flusso principale

### 4.1 Determinazione sistema RFC (righe 99-110)

Il programma determina la destinazione RFC del sistema FMS (Financial Management System) in base al system ID corrente:

| System ID (SY-SYSID) | Destinazione RFC |
|---|---|
| AFD (Development) | FSDCLNT100 |
| FIQ (Quality) | FSQCLNT100 |
| FIP (Production) | FSPCLNT100 |
| Altro | FSDCLNT100 (default) |

### 4.2 Caricamento società valide FMS (righe 115-121)

Tramite la FORM `RFC_LOAD_ZFGL_VALID_SOC` viene eseguita una chiamata RFC al sistema FMS per leggere dalla tabella `ZFGL_VALID_SOC` le società valide (dove `SYSID = 'FMS'` e la data odierna è compresa tra `DATEFROM` e `DATETO`).

Se la tabella risulta vuota, il programma termina con messaggio di errore.

### 4.3 Estrazione dati Stato Patrimoniale (righe 141-149)

Viene eseguita una SELECT sulla tabella `FBICRC001A` con i seguenti filtri:
- Condizione WHERE dinamica che seleziona sia il lato "company" che il lato "partner" (RCOMP/RASSC in entrambe le direzioni)
- Ledger `I1` (stato patrimoniale)
- Anno e periodo da selezione
- Versione `001`
- Tipo record: unassigned (1) e assigned (2)

### 4.4 Risoluzione conti clienti/fornitori (righe 152-210)

Per ogni riga estratta, se il conto contabile (`RACCT`) coincide con il numero cliente (`KUNNR`) o fornitore (`LIFNR`), il programma sostituisce il conto con il **conto di riconciliazione** leggendo da:
- **KNB1** (clienti) o **LFB1** (fornitori) per società AFS (presenti nel sistema locale)
- **RFC_READ_TABLE** verso il sistema FMS per società FMS (presenti nella tabella `ZFGL_VALID_SOC`)

Questo passaggio converte il numero di business partner nel conto contabile di riconciliazione effettivo.

### 4.5 Estrazione dati Conto Economico (righe 213-235)

Viene eseguita una SELECT sulla tabella `FBICRC002A` (APPENDING, quindi aggiunge ai dati di SP):
- Ledger `I2` (conto economico)
- Il periodo viene ricalcolato: se il mese selezionato non è gennaio, il range diventa da 01 al mese selezionato (cumulativo)
- Stessi filtri di company/partner dell'SP

### 4.6 Unificazione conti — YFGLT012 (righe 253-312)

Per ogni riga, il programma cerca nella tabella custom `YFGLT012` se esiste una regola di unificazione per il conto contabile. Se trovata, il conto viene trasformato secondo la logica:
```
nuovo_conto = prefisso + conto_originale(da offset) + suffisso
```
Il risultato viene salvato nel campo `RZZACCT`.

Inoltre viene assegnato il processo di riconciliazione (`RPROC`):
- `001` per stato patrimoniale (ledger I1)
- `002` per conto economico (ledger I2)

Viene recuperata la descrizione del conto dalla tabella `SKAT` (piano dei conti `BEGR`).

I dati vengono aggregati con `COLLECT` nella tabella `LT_DTAB_COLL`.

### 4.7 Recupero Set ID (righe 315-340)

Per ogni conto, il programma cerca il Set ID corrispondente nella tabella `FBRC0095` e ne recupera la descrizione dalla tabella `FBRC0090T`.

### 4.8 Determinazione voce dare/avere — FAGL_011ZC (righe 344-374)

In base al segno dell'importo TSL:
- Se positivo: cerca la voce con flag `XSOLL = 'X'` (dare)
- Se negativo: cerca la voce con flag `XHABN = 'X'` (avere)

La ricerca avviene nella tabella `FAGL_011ZC` con versione `BPC1`.

### 4.9 Riclassificazione — ZFEC_RIC_CE (righe 378-479)

Il programma esegue la riclassificazione del conto economico in due passaggi:

1. **Riclassificazione principale**: tramite la function module `ZFEC_SET_LIST` viene caricata la tabella di riclassificazione `ZFEC_RIC_CE`. Per ogni riga, il conto unificato (`RZZACCT`) viene cercato nella tabella e, se trovato, viene assegnata la voce riclassificata (`ITEM`).

2. **Riclassificazione intercompany**: se la riga ha un partner (`RASSC`), la voce viene ulteriormente trasformata tramite la tabella `YFGLT005` (conto_origi → conto_ricla).

### 4.10 Recupero ITUSE e descrizione — TF100 / FAGL_011QT (righe 484-546)

Per ogni riga con un item valorizzato:
- Dalla tabella `TF100` (versione `Z1`) viene recuperato il tipo di utilizzo (`ITUSE`) e il segno (`SIGN`)
- Dalla tabella `FAGL_011QT` (versione `BPC1`) viene recuperata la descrizione testuale della voce

### 4.11 Stato di elaborazione ICR (righe 551-654)

Viene costruita una tabella di lookup degli stati ICR:
- Da `FBRC0070C`: valori di stato con icone
- Da `FBRC0070T`: testi descrittivi degli stati

Per ogni riga con stato diverso da zero, viene generata un'icona con testo tramite la function module `ICON_CREATE`.

### 4.12 Preparazione dati display (righe 659-715)

I dati vengono trasferiti nella tabella di output `GT_DISPLAY`:
- Viene costruito il campo `PARTNERS` (coppia società ordinata: minore/maggiore)
- In base al radio button selezionato, vengono azzerati i campi non necessari
- Il campo `ZITUSE` viene classificato come `BS` (Balance Sheet) o `PL` (Profit & Loss)
- I dati vengono aggregati con `COLLECT`

**Modifica del 03/09/2026 (Gabriele Giovannangeli):** se l'importo in seconda valuta locale (`DMBE2`) è vuoto e la prima valuta è EUR, il valore di `DMBTR` viene copiato in `DMBE2`.

### 4.13 Visualizzazione ALV (righe 717-854)

Il report utilizza `REUSE_ALV_GRID_DISPLAY` con:
- Field catalog generato automaticamente dalla struttura `ZICR_S_DATA_BALANCE_DISPLAY_01`
- Personalizzazione delle posizioni delle colonne
- Rimozione colonne in base al livello di dettaglio selezionato
- Aggiunta del campo custom `PARTNERS`
- Ordinamento per partners, tipo (BS/PL), società

---

## 5. Tabelle utilizzate

### Tabelle standard SAP

| Tabella | Descrizione | Utilizzo |
|---|---|---|
| FBICRC001A | ICR — Saldi stato patrimoniale | Estrazione dati SP |
| FBICRC002A | ICR — Saldi conto economico | Estrazione dati CE |
| KNB1 | Dati generali cliente per società | Conto riconciliazione clienti |
| LFB1 | Dati generali fornitore per società | Conto riconciliazione fornitori |
| SKAT | Testi conti contabili | Descrizione conto |
| FAGL_011ZC | Assegnazione voci FS | Voce dare/avere |
| FAGL_011QT | Testi voci FS | Descrizione voce |
| TF100 | Voci bilancio consolidato | ITUSE e segno |
| FBRC0070C | Stati elaborazione ICR | Icone stato |
| FBRC0070T | Testi stati elaborazione ICR | Testi stato |
| FBRC0095 | Assegnazione conti a Set | Set ID |
| FBRC0090T | Testi Set | Descrizione Set |

### Tabelle custom

| Tabella | Descrizione | Utilizzo |
|---|---|---|
| ZFGL_VALID_SOC | Società valide per sistema (AFS/FMS) | Discriminare lettura locale vs RFC |
| YFGLT012 | Regole unificazione conti | Trasformazione conto → conto unificato |
| YFGLT005 | Riclassificazione conti IC | Conto originale → conto riclassificato |
| ZFEC_RIC_CE | Tabella riclassificazione CE/CDV | Assegnazione voce riclassificata |
| ZICRSET | Configurazione ICR | Dichiarata in TABLES (uso implicito) |

### Strutture custom

| Struttura | Descrizione |
|---|---|
| ZICR_S_DATA_BALANCE | Struttura dati di lavoro |
| ZICR_S_DATA_BALANCE_DISPLAY | Struttura dati display (aggregata) |
| ZICR_S_DATA_BALANCE_DISPLAY_01 | Struttura ALV display |

---

## 6. Function Module utilizzate

| FM | Tipo | Descrizione |
|---|---|---|
| CONVERSION_EXIT_ALPHA_OUTPUT | Standard | Rimuove zeri iniziali da company code |
| CONVERSION_EXIT_BFIMC_INPUT | Standard | Conversione item consolidamento |
| RFC_READ_TABLE | Standard (RFC) | Lettura tabelle su sistema remoto FMS |
| ICON_CREATE | Standard | Creazione icona con testo per ALV |
| REUSE_ALV_FIELDCATALOG_MERGE | Standard | Generazione field catalog ALV |
| REUSE_ALV_GRID_DISPLAY | Standard | Visualizzazione ALV grid |
| ZFEC_SET_LIST | Custom | Caricamento tabella riclassificazione |

---

## 7. FORM (subroutine)

| FORM | Descrizione |
|---|---|
| RFC_READ_TABLE | Lettura di un singolo campo da una tabella su sistema FMS via RFC. Costruisce la query WHERE dinamica e restituisce il valore letto |
| RFC_LOAD_ZFGL_VALID_SOC | Caricamento della lista società valide FMS. Filtra per data validità e SYSID = 'FMS' |

---

## 8. Diagramma di flusso

```
START
  |
  v
Determina destinazione RFC (AFD/FIQ/FIP)
  |
  v
Carica società valide FMS (RFC_LOAD_ZFGL_VALID_SOC)
  |
  v
Estrai saldi Stato Patrimoniale (FBICRC001A, ledger I1)
  |
  v
Risolvi conti riconciliazione clienti/fornitori (KNB1/LFB1 o RFC)
  |
  v
Estrai saldi Conto Economico (FBICRC002A, ledger I2) — cumulativo
  |
  v
Unifica conti (YFGLT012)
  |
  v
Recupera Set ID (FBRC0095/FBRC0090T)
  |
  v
Determina voce dare/avere (FAGL_011ZC)
  |
  v
Riclassifica (ZFEC_RIC_CE + YFGLT005)
  |
  v
Recupera ITUSE e descrizione (TF100 + FAGL_011QT)
  |
  v
Assegna icone stato elaborazione (FBRC0070C/T)
  |
  v
Prepara display (partners, aggregazione, DMBE2 fix)
  |
  v
Visualizza ALV
  |
  v
END
```
