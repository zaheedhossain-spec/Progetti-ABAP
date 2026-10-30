# CLAUDE.md — Progetto Tod's

## Cliente
Tod's — nuovo cliente PwC Italia (da ottobre 2026).
Sistema S/4HANA su macchina virtuale. Connessione ADT non ancora configurata.

## Scope
Tutti i moduli: FI/CO, MM/SD, PP/PM, BW/HANA, TM.

## TR Naming Convention

| Tipo | Pattern |
|------|---------|
| Standard (RICEFW) | `[Iniziali]_PwC_Tods_[RICEFWID]_[Descrizione]_[Data]` |
| Customizing puro (in RFP scope) | `[Iniziali]_PwC_Tods_[Area]_[Descrizione]_[Data]` |

- TR di customizing fuori RFP scope → vanno nella lista RICEFW e seguono la naming standard.
- `[Data]` formato: YYYYMMDD o MMYYYY (da allineare con il team).

## Connessione ADT
Non configurata — sistema su VM, nessun accesso remoto per ora.
Quando disponibile, aggiornare host/client in questo file e nel MCP sap-adt.

## Note
- Nessun prefix oggetto dedicato: seguire naming globale (`Z + modulo + nome`)
- Per ogni RICEFW aprire una cartella dedicata sotto `Tods/`
