# Haier — Contesto progetto

## Sistema SAP
- Ambiente: S/4HANA on-premise
- Area principale: TM, MM, SD, PP + integrazione SAP IBP

## Moduli attivi
- **TM** (Transportation Management): pianificazione trasporti, ordini di spedizione, freight orders
- **MM** (Materials Management): acquisti, gestione materiali, magazzino
- **SD** (Sales & Distribution): ordini di vendita, consegne, fatturazione
- **PP** (Production Planning): ordini di produzione, MRP, pianificazione
- **IBP** (Integrated Business Planning): integrazione S/4HANA ↔ SAP IBP per pianificazione della domanda

## Naming convention
- Prefisso oggetti: `ZTM_` per TM, `ZMM_` per MM, `ZSD_` per SD, `ZPP_` per PP
- Report: `Z<MODULO>_R_*`
- Classi: `Z<MODULO>_CL_*`

## Note operative
- Attenzione alle integrazioni IBP: modifiche in SD/MM possono impattare i flussi di pianificazione
- Per nuovi oggetti chiedere sempre il TR attivo prima di procedere
