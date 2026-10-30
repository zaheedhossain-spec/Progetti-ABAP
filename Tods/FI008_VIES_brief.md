# FI-008 — VAT Information Exchange System (VIES)
**Tod's S/4HANA | Versione AF: 0.1 | Autore: M. Mercuri | Release target: 01.12.2026**

---

## Obiettivo

Attivare il **controllo massivo delle partite IVA comunitarie (VIES check)** in SAP S/4HANA per i Business Partner clienti e fornitori del Gruppo Tod's.
Sostituisce le verifiche manuali attuali con un job schedulato settimanale + possibilità di esecuzione manuale.

---

## In scope / Out of scope

| In scope | Out of scope |
|---|---|
| Validazione massiva via job settimanale | Validazione online durante creazione/modifica BP |
| Esecuzione manuale OVF_MASS_CHECK | Validazione nei processi transazionali (OdA, fatture, ecc.) |
| Esclusione automatica BP bloccati (BAdI) | Aggiornamento automatico anagrafiche post-esito |
| Storico validazioni OVS_HISTORY | Workflow approvativi / remediation automatica |
| Campo STCEG, paesi UE + XI (Irlanda del Nord) | Paesi extra-UE e numeri GB (UK) |

---

## Componenti SAP coinvolti

| Componente | Tipo | Descrizione |
|---|---|---|
| `OVF_MASS_CHECK` | Transazione std | Esecuzione controllo massivo (manuale o job) |
| `OVS_HISTORY` | Transazione std | Storico validazioni e relativi esiti |
| `OVF_DISABLEMENT` | Transazione std | Esclusione manuale BP dal controllo |
| `OVS_CHECKS` | Customizing | Definizione Check ID VIES e result codes |
| `OVS_CHECKACTIV` | Transazione std | Attivazione servizio: associa SM59 destination al Check ID |
| `SM59` | Configurazione | Destinazione HTTP verso VIES (`VIES_DIRECT`) |
| **BAdI `OVS_ENH_CHECK`** | **ABAP sviluppo** | Logica esclusione BP bloccati |
| `KNB1-SPERR` | Campo | Blocco contabilizzazione clienti per società |
| `LFB1-SPERR` | Campo | Blocco contabilizzazione fornitori per società |
| `STCEG` | Campo | Numero IVA comunitario (input per VIES) |

> **Framework usato: OVS** (non OVF — OVF è legacy, OVS è standard SAP raccomandata per nuove implementazioni)

---

## Sviluppo ABAP richiesto

### BAdI OVS_ENH_CHECK — metodo `IF_OVS_CHECK~GET_DISABLEMENT_VALUES`

**Scopo:** restituire i BP da escludere dalla validazione massiva prima dell'invio al servizio VIES.

**Parametri rilevanti:**
- `it_partners` — tabella input: coppie Tipo Partner / Numero Partner da valutare
- `ct_values` — tabella in modifica: righe da popolare con Partner + Check ID + valore da disabilitare (tutte le colonne obbligatorie)

**Logica:**
1. Iterare `it_partners`
2. Per ogni partner determinare il tipo (cliente / fornitore)
3. **Clienti** → leggere `KNB1`, verificare campo `SPERR` (blocco per società)
4. **Fornitori** → leggere `LFB1`, verificare campo `SPERR`
5. Se bloccato → aggiungere riga in `ct_values` per escluderlo

---

## Attività di configurazione (Basis/Funzionale)

1. **SAP Notes** — applicare le note necessarie ad attivare framework OVS + validazione VIES
2. **`OVS_CHECKS`** — definire Check ID VIES, configurare result codes, attivare Selective Online Validation, impostare Requestor VAT Number (P.IVA società richiedente con prefisso paese)
3. **`SM59`** — creare destinazione HTTP tipo G:
   - Nome: `VIES_DIRECT` (prefisso `VIES` obbligatorio, case sensitive)
   - Host: `ec.europa.eu` — servizio `checkVatService`
   - Autenticazione: nessuna (servizio pubblico)
   - ⚠️ **Non trasportabile** — va ricreata manuale in ogni ambiente (DEV, QAS, PRD)
   - ⚠️ In S/4HANA Private Cloud: aprire richiesta a SAP via SAP for Me per sblocco firewall (pianificare in anticipo)
4. **`OVS_CHECKACTIV`** — associare `VIES_DIRECT` al Check ID → servizio attivo
5. **Job schedulato** — definire variante, periodicità settimanale, criteri selezione BP, finestra notturna

---

## Utenti da autorizzare (da confermare prima del rilascio)

Accesso a `OVF_MASS_CHECK` + `OVS_HISTORY`:

| Nome | User |
|---|---|
| Giuliano Rossi | ROSSIG |
| Daniele Gatti | GATTID |
| Claudia Bruno | BRUNOC |
| Laura Moretti | MORETTIL |
| Daniela Spina | SPINAD |
| Cesario Di Gregorio | DIGREGORIOC |
| Michele Minutillo | MENGAM |
| Vitali Paolo | VITALIP |
| Alessiani Andrea | ALESSIANIA |
| Marziali Stefano | MARZIALIS |

---

## Rischi / dipendenze

| Rischio | Mitigazione |
|---|---|
| STCEG non valorizzato o errato nelle anagrafiche | Data quality check prima del go-live |
| Indisponibilità servizio VIES (CE) | Job in fascia notturna, riesecuzione manuale |
| Tempi apertura firewall SAP (Private Cloud) | Aprire richiesta SAP for Me con largo anticipo |
| Autorizzazioni utenti non pronte | Conferma lista utenti prima della UAT |
| Requestor VAT Number: solo uno configurabile | Concordare con Tod's quale P.IVA usare se più società |

---

## Punti aperti

Nessuno documentato (N/A nell'AF v0.1). Verificare prima del rilascio:
- Conferma lista utenti autorizzati dal business
- P.IVA società da usare come Requestor VAT Number
- Frequenza job (settimanale ipotizzata, da validare con Tod's)
- Connessione via CPI valutata ma non prevista (da confermare)
