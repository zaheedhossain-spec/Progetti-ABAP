# FI-008 VIES — Logica BAdI OVS_ENH_CHECK

## Metodo: `IF_OVS_CHECK~GET_DISABLEMENT_VALUES`

Il metodo riceve `CT_VALUES` (lista BP da valutare) e deve **eliminare** quelli che NON sono bloccati — così verranno inviati a VIES. Quelli bloccati restano in `CT_VALUES` e vengono esclusi dalla validazione.

---

## Giro Cliente

**`BUT000` → `CT_VALUES-BPNUM = PARTNER` → prendi `PARTNER_GUID`**

CT_VALUES contiene il numero BP (es. `1000012345`). Cerco in BUT000 quel numero e mi prendo il GUID interno (una stringa tipo `A1B2C3...`). Il GUID è il "passepartout" per trovare cliente/fornitore collegato.

---

**`CVI_CUST_LINK` → `PARTNER_GUID` → prendi `CUSTOMER`**

Con quel GUID cerco in CVI_CUST_LINK se esiste un cliente collegato a quel BP. Se esiste, mi restituisce il KUNNR (es. `0000100045`). Se non esiste → quel BP non ha un cliente → salto il controllo clienti.

---

**`KNB1` → `KUNNR` → prendi `SPERR` (tutti i record)**

KNB1 ha una riga **per ogni società** in cui il cliente è configurato. Un cliente può essere presente in 3 società: riga per IT01, riga per IT02, riga per IT03. Faccio `SELECT *` per prenderle tutte.

---

**"Se trovi uno SPERR = 'X' esci e non controllare fornitore"**

Se il cliente è bloccato **anche in una sola società** → il BP è bloccato. Non serve controllare se è anche fornitore — basta un blocco per escluderlo da VIES. La riga rimane in CT_VALUES (= non viene validata).

---

**"Se tutti SPERR = '' → passa al controllo fornitori"**

Se nessuna società ha il cliente bloccato → non possiamo ancora decidere. Forse è bloccato come **fornitore**. Allora facciamo lo stesso giro con CVI_VEND_LINK → LFB1.

---

## Giro Fornitore

Stesso identico percorso:

`BUT000` → `PARTNER_GUID` → `CVI_VEND_LINK` → `VENDOR` (LIFNR) → `LFB1` → `SPERR`

- Se trovi `SPERR = 'X'` in almeno una società → BP bloccato → rimane in CT_VALUES
- Se tutti `SPERR = ''` → **elimina la riga da CT_VALUES** → il BP verrà validato da VIES

---

## Logica finale

> Un BP viene escluso da VIES se è bloccato **come cliente** (KNB1) **oppure** come **fornitore** (LFB1) in almeno una società. Solo se non è bloccato in nessuno dei due ruoli viene validato.

---

## Schema tabelle coinvolte

```
CT_VALUES-BPNUM
      │
      ▼
BUT000 (PARTNER → PARTNER_GUID)
      │
      ├──▶ CVI_CUST_LINK (PARTNER_GUID → CUSTOMER/KUNNR)
      │         └──▶ KNB1 (KUNNR → SPERR per società)
      │
      └──▶ CVI_VEND_LINK (PARTNER_GUID → VENDOR/LIFNR)
                └──▶ LFB1 (LIFNR → SPERR per società)
```
