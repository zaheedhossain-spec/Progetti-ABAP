# Moncler CO -- Documentazione Oggetti

## CO01 - B3: Gestione Costi Standard (Prezzo Pianificato)

### ZCO_PLNPRICE_OPT (Report)

Report principale per la gestione dei prezzi pianificati nell'anagrafica materiale, utilizzando tabelle personalizzate di info record acquisti. Supporta diverse modalita di esecuzione: caricamento per materiale generico (K), anteprima (P), caricamento CSV (T), visualizzazione log (L), estrazione prezzi standard nulli (E) e cancellazione log (D). Utilizza elaborazione parallela tramite aRFC con gruppi server RFC, suddividendo il lavoro per materiale generico, e richiama BAPI_MATERIAL_MAINTAINDATA_RT per aggiornare i campi del prezzo pianificato (PLNDPRICE1/PLNDPRDATE1) e lo stato acquisti (Z1 per giornaliero, Z2 per mensile). Include un controllo autorizzativo su F_BKPF_BUK e risolve lo SKU al materiale generico tramite una decomposizione model_part_color dei codici SKU a 4 segmenti.

- **Tipo:** Report (con include TOP)
- **Tabelle/CDS utilizzate:** ZTCO_PLNPRICELOG, ZTCO_CSV_PLNPRC, ZTCO_STD_PRICE_0, ZTMD_COND_VEND, MARA, T001K, T001W, ZTFI_INTRASTAT, ZCDS_PLNPRICE_SKU, ZCO_CDS_A920_A921_PLNPR, ZCO_CDS_GENERIC, ZCO_CDS_PLND_MODE, ZCO_CDS_PLN_DETAILS, ZCO_CDS_PLN_MARA
- **BAPI principali:** BAPI_MATERIAL_MAINTAINDATA_RT

### ZCO_PLNPRICE_OPT_TOP (Include)

Include TOP per ZCO_PLNPRICE_OPT contenente tutte le definizioni di tipo, variabili globali, parametri della selection screen e costanti. Definisce la struttura dati principale ty_plnprice (con bukrs, bwkey, matnr, season, model/parte/color, campi prezzo, prezzo pianificato calcolato zplnprc), tipi di output e limiti per l'elaborazione parallela (cs_lim_foreground=500, cs_preview_limit=1000).

- **Tipo:** Include (TOP)
- **Tabelle/CDS utilizzate:** T001K, T001W, ZTMD_COND_VEND, MARA, ZTFI_INTRASTAT

### ZFMCO_PLNPRICE_OPT (Function Module)

Function module worker per l'elaborazione parallela dei prezzi pianificati. Riceve un set di righe materiale (tipo ZTCO_PLNPRICE), risolve i materiali SKU tramite ZCDS_PLNPRICE_SKU e richiama BAPI_MATERIAL_MAINTAINDATA_RT per ciascun gruppo di materiali. Supporta la modalita test con rollback. Restituisce i risultati dell'elaborazione tramite la tabella CT_RETURN (ZTCO_PLNPRICELOG).

- **Tipo:** Function Module (abilitato RFC, function group ZFGCO_PLNPRICE)
- **Tabelle/CDS utilizzate:** ZCDS_PLNPRICE_SKU, ZTCO_PLNPRICE, ZTCO_PLNPRICELOG
- **BAPI principali:** BAPI_MATERIAL_MAINTAINDATA_RT

### ZCDS_MAXCURR (CDS View)

Recupera il tasso di cambio massimo dalla tabella TCURR, in join con ZCDS_MAXDATECURR per ottenere il tasso di cambio valido piu recente per una data coppia di valute.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** TCURR, ZCDS_MAXDATECURR

### ZCDS_PLNPRICE_SKU (CDS View)

Fornisce la mappatura distinta dei materiali generici (SATNR) ai materiali SKU (MATNR) per stabilimento (WERKS), alimentata da MARA e MARC. Utilizzata per espandere un materiale generico nei suoi SKU costitutivi per gli aggiornamenti del prezzo pianificato.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MARA, MARC

### ZCO_CDS_A920_A921_PLNPR (CDS View)

Estrae le condizioni di prezzo dalle tabelle condizioni A920 e A921, in join con KONP per i valori delle condizioni. Filtra per tipo condizione ZIC1, applicazione M, e valida rispetto ai parametri di data per recuperare le condizioni dell'info record acquisti rilevanti per il calcolo del prezzo pianificato.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** A920, A921, KONP

### ZCO_CDS_GENERIC (CDS View)

Restituisce i materiali generici distinti (attyp='02') da ZCO_CDS_PLN_MARA, raggruppati per societa (bukrs), area di valutazione (bwkey) e stagione. Utilizzata per costruire la lista di suddivisione per il dispatch dell'elaborazione parallela.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ZCO_CDS_PLN_MARA

### ZCO_CDS_PLND_MODE (CDS View)

Vista completa per il calcolo del prezzo pianificato. Effettua il join tra PLN_MARA + PLN_DETAILS + condizioni di prezzo A920_A921 + TCURF per la conversione valuta. Calcola il prezzo pianificato finale per ciascun materiale applicando i fattori di conversione valuta agli importi dei record condizione.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ZCO_CDS_PLN_MARA, ZCO_CDS_PLN_DETAILS, ZCO_CDS_A920_A921_PLNPR, TCURF

### ZCO_CDS_PLN_DETAILS (CDS View)

Vista di dettaglio a livello generico che effettua il join tra PLN_MARA e ZTMD_MARAFG1 (anagrafica fashion), ZTCO_SALES_ORG (mappatura personalizzata organizzazione vendite) e KNVV (pricing cliente) per determinare il tipo listino prezzi e la valuta applicabile a ciascun materiale generico.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ZCO_CDS_PLN_MARA, ZTMD_MARAFG1, ZTCO_SALES_ORG, KNVV

### ZCO_CDS_PLN_MARA (CDS View)

Vista base a livello SKU per l'elaborazione del prezzo pianificato. Effettua il join tra T001K, T001, MBEW, MARA, MARC, ZTMD_MARAFG1 e FSH_SEASONS_MAT con filtro attyp='02' (solo materiali generici). Fornisce i dati fondamentali materiale/valutazione/stagione utilizzati dalle viste CDS di livello superiore.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** T001K, T001, MBEW, MARA, MARC, ZTMD_MARAFG1, FSH_SEASONS_MAT


---

## CO02 - B2: Gestione Costi Effettivi (Freight e Duty)

### ZCO_ACTFREDUT_PARAL_NEW (Report)

Report principale per il calcolo, la contabilizzazione e la revisione dei costi effettivi di freight e duty applicati ai materiali acquistati. Opera in quattro modalita: S1 (Calcola e Visualizza), S2 (Calcola e Contabilizza), S3 (Visualizza Risultati Contabilizzati), S4 (Visualizzazione Tabella Rivalutazione). Utilizza elaborazione parallela per stabilimento tramite worker aRFC. La pipeline di calcolo legge gli importi year-to-date da ACDOCA per i set di conti acquisto, freight e duty (Z_FREIGHT, Z_DUTIES, Z_PURCHASE, Z_INVENTORIES, Z_INVENTORIES_OVH da SETLEAF), calcola percentuali standard/mensili/cumulative/delta e deriva i valori di rivalutazione per materiale utilizzando i dati del Material Ledger (MLDOC/MLDOCCCS/CKMLHD/KEPH). Contabilizza i documenti di rivalutazione tramite BAPI_ACC_DOCUMENT_POST per rettifiche di stock, COGS e consumi, includendo lo storno automatico nel periodo successivo. Gestisce le societa in cutover senza storico dell'anno precedente sommando i saldi annuali da FAGL_GET_ACCOUNT_BALANCE. Salva i risultati in ZTCO_MATACTVAL, ZTCO_ACT_PERC, ZTCO_ACT_EXP e ZTCO_FREDUT_POST. Applica gli aggiustamenti decimali valuta basati su TCURX per valute non standard.

- **Tipo:** Report (con include TOP e include F01/F02/F03)
- **Tabelle/CDS utilizzate:** ACDOCA, SETLEAF, ZTCO_MATACTVAL, ZTCO_ACT_PERC, ZTCO_ACT_EXP, ZTCO_FREDUT_POST, ZTCO_ACTCLOSING, ZCO_MTRMST, ZTCO_RTLCOGS, A038, KONP, T001, T001W, T025T, MBEW, MBEWH, MARA, MARC, TCURX, ZCDS_ACTFREDUT_PLNACT_RELEV, ZCDS_ACTFREDUT_PLNACT_KEPH_MAX, ZCDS_ACTFREDUT_PLNACT_MLDOC, ZCDS_ACTFREDUT_PLNACT_MLDOC_N, ZCDS_ACTFREDUT_MLDOC_ZERO, ZCDS_ACTFREDUT_ACDOCA, ZCDS_ACTFREDUT_ACDOCA_CONS, ZCDS_ACTFREDUT_REP
- **BAPI principali:** BAPI_ACC_DOCUMENT_POST

### Z_ACTFREDUT_PARALLEL_TOP (Include)

Include TOP per il report CO02. Definisce strutture di tipo estese: ty_actfredut (aggregazione spese), ty_actcost_prc (righe percentuali per tipo valutazione), ty_plnactval (confronto valori pianificati/effettivi), ty_matactval (oltre 40 campi che coprono valori stock, percentuali, calcoli delta per materiale/freight/duty), ty_matstockpost, ty_actclosing, ty_output, ty_act_recap. Definisce inoltre i tipi per l'elaborazione parallela (ty_ap_plant, ty_ap_context, ty_ap_meta, ty_ap_task) e le costanti per i tipi di costo (PM/FE/DU), i tipi di valutazione (S/M/C/D) e i numeri di conto C/G dedicati per le contabilizzazioni di freight/duty/materiale.

- **Tipo:** Include (TOP)
- **Tabelle/CDS utilizzate:** (solo definizioni di tipo, nessun accesso diretto al DB)

### ZCDS_ACTCLOSING (CDS View)

Legge la tabella di configurazione personalizzata di chiusura ZTCO_ACTCLOSING, che mappa le coppie di conti inventario (racctmat/racctfre/racctdut per materiale/freight/duty) e le relative contropartite di storno per societa. Utilizzata durante lo step di contabilizzazione della rivalutazione inventario di chiusura.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ZTCO_ACTCLOSING

### ZCDS_ACTFREDUT_ACDOCA (CDS View)

Estrae le voci COGS (Costo del Venduto) da ACDOCA per il conto Z7650701, aggregando co_megbtr (importo entita gestionale) per attributi del segmento di redditivita (cliente, organizzazione vendite, canale di distribuzione, ecc.). Parametrizzata per periodo e anno fiscale.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ACDOCA

### ZCDS_ACTFREDUT_ACDOCA_CONS (CDS View)

Estrae le voci di consumo da ACDOCA per conti multipli della serie Z (Z755/Z760/Z745/Z740), in join con MBEWH per la classe di valutazione (bklas). Utilizzata per costruire i documenti di contabilizzazione dei consumi durante lo step di rivalutazione.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ACDOCA, MBEWH

### ZCDS_ACTFREDUT_MATACTVAL (CDS View)

Aggrega i valori effettivi a livello materiale da ZTCO_MATACTVAL, sommando i valori di stock (stkvalmp/stkvalfr/stkvaldu) per periodo, societa e stabilimento. Utilizzata per determinare i saldi di inventario iniziale per il calcolo delle percentuali freight/duty.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ZTCO_MATACTVAL

### ZCDS_ACTFREDUT_MLDOC_ZERO (CDS View)

Legge le registrazioni del Material Ledger (MLDOC) con un controllo di quantita zero, restituendo i documenti dove la quantita a stock (lbkum) e pari a zero. Utilizzata per gestire i casi limite nel calcolo dei costi effettivi dove i materiali hanno registrazioni nel ledger ma nessuno stock residuo.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MLDOC

### ZCDS_ACTFREDUT_PLNACT_KEPH_MAX (CDS View)

Recupera i dati di stima costo da KEPH (scomposizione componenti di costo) con normalizzazione per lotto. Divide le componenti di costo kst001 (materiale), kst004 (freight) e kst006 (duty) per la dimensione del lotto da MARC.LOSGR per ottenere i costi pianificati unitari.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** KEPH, MARC

### ZCDS_ACTFREDUT_PLNACT_MLDOC (CDS View)

Legge i documenti del Material Ledger per materiali con stock positivo (lbkum > 0), estraendo la scomposizione delle componenti di costo dall'elemento 001 di MLDOCCCS (TOT - valore periodico totale). Utilizzata per calcolare il costo unitario effettivo per i materiali che hanno ancora inventario.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MLDOC, MLDOCCCS

### ZCDS_ACTFREDUT_PLNACT_MLDOC_N (CDS View)

Stessa struttura di ZCDS_ACTFREDUT_PLNACT_MLDOC ma per materiali con stock zero (lbkum = 0). Utilizza TOTLL (totale a livello periodo) invece di TOT per acquisire il valore della componente di costo per l'inventario esaurito.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MLDOC, MLDOCCCS

### ZCDS_ACTFREDUT_PLNACT_RELEV (CDS View)

Identifica i materiali rilevanti per l'elaborazione dei costi effettivi. Effettua il join della base di estrazione con CKMLHD (assegnazione numero stima costo) e MBEWH (quantita storiche a stock e classe di valutazione). Solo i materiali con una stima costo valida e una classe di valutazione corrispondente vengono inclusi.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** CKMLHD, MBEWH, MARA, MARC

### ZCDS_ACTFREDUT_REP (CDS View)

Vista di reporting su ZTCO_MATACTVAL con campi calcolati: costo standard totale (materiale + freight + duty), costo effettivo totale e percentuali di varianza per materiale, freight, duty e totale complessivo. Utilizzata nella modalita S4 (Visualizzazione Tabella Rivalutazione) e per il reporting gestionale.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** ZTCO_MATACTVAL


---

## CO14 - B2: Report Stock Negativo

**Nota:** Il file del programma ABAP principale in questa cartella (zco_actfredut_paral_new.prog.abap) e identico al report principale di CO02. Lo sviluppo CO14 e caratterizzato dal proprio set di viste CDS, focalizzate sull'identificazione dello stock negativo e sull'analisi della valutazione. Le viste CDS elencate di seguito sono gli oggetti specifici di questo sviluppo.

### ZCDS_CCST_STOCK (CDS View)

Fornisce i dati storici di valutazione materiale da MBEWH (Storico Valutazione Materiale). Restituisce il prezzo standard (stprs), l'unita di prezzo (peinh), il loro rapporto e la quantita a stock corrente per un dato periodo. Confronta il prezzo unitario effettivo con un parametro di rapporto target per segnalare discrepanze nella valutazione.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MBEWH

### ZCDS_CCST_STOCK_MBEW (CDS View)

Stessa logica di ZCDS_CCST_STOCK ma legge dalla tabella corrente MBEW anziche dallo storico MBEWH. Fornisce il prezzo standard e la quantita a stock del periodo corrente per il confronto con il rapporto target.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MBEW

### ZCDS_NEG_STOCK (CDS View)

Vista principale per il rilevamento dello stock negativo. Effettua il join tra MBEW e MAKT (descrizioni materiale), T001K/T001 (societa), T001W (descrizioni stabilimento) e MARA (anagrafica materiale). Restituisce i dettagli del materiale incluso il prezzo standard per unita (stprs/peinh), la classe di valutazione e gli attributi model/part/color, filtrati per periodo, anno e societa. I materiali con valori lbkum negativi sono l'obiettivo principale.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MBEW, MAKT, T001K, T001, T001W, MARA

### ZCDS_NEG_STOCK_CURR (CDS View)

Identica a ZCDS_NEG_STOCK ma senza filtro per periodo, fornendo i dati correnti di MBEW. Utilizzata per visualizzare la situazione attuale di stock negativo senza restrizioni a uno specifico periodo storico.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MBEW, MAKT, T001K, T001, T001W, MARA

### ZCDS_NEG_STOCK_ST (CDS View)

Vista storica dello stock negativo da MBEWH (Storico Valutazione Materiale). Stessa struttura di ZCDS_NEG_STOCK ma legge dalla tabella storica, parametrizzata per periodo, anno e societa. Consente l'analisi dello stock negativo a qualsiasi fine periodo passato.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MBEWH, MAKT, T001K, T001, T001W, MARA

### ZCDS_NEG_STOCK_ST_MBEW (CDS View)

Versione corrente MBEW della vista stock negativo, con parametri di periodo (anno, periodo, societa). Strutturalmente equivalente a ZCDS_NEG_STOCK_ST ma alimentata dalla vista MBEW corrente anziche dallo storico MBEWH.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** MBEW, MAKT, T001K, T001, T001W, MARA


---

## CO17 - B2: Derivazione Profit Center nell'Anagrafica Materiale

### ZCL_IM_BADI_MATREF_IMPL (Class -- BAdI Implementation)

Classe di implementazione BAdI per l'interfaccia IF_EX_MATERIAL_REFERENCE (BAdI MATERIAL_REFERENCE). Intercetta gli eventi di creazione materiale e deriva automaticamente il profit center. Logica: legge la classe di valutazione (BKLAS) da MBEW per il materiale appena creato; se il campo profit center (PRCTR) in MARC e vuoto, cerca il profit center predefinito dalla tabella di configurazione personalizzata ZCO_MTRMST utilizzando la combinazione di stabilimento (werks), classe di valutazione (bklas) e tipo materiale = spazio (wildcard).

- **Tipo:** Class (implementazione BAdI)
- **BAdI:** MATERIAL_REFERENCE (IF_EX_MATERIAL_REFERENCE~CREATE_MATERIAL)
- **Tabelle/CDS utilizzate:** MBEW, ZCO_MTRMST


---

## Documento Unico: Oggetti Cross-Development

### ZCL_IM_ACC_DOC_BKPFF_DIM (Class -- BAdI Implementation)

Implementazione BAdI per IF_EX_ACC_DOCUMENT, metodo CHANGE. Arricchisce le voci del documento contabile con dimensioni CO/PA personalizzate durante la registrazione del documento. Effettua il parsing della struttura di estensione CI_COBL da c_extension2 per estrarre e assegnare campi personalizzati: linea (zzline), canale (zzchannel), stagione (zzseason), tipo vendita (zzsalestyp), mercato (zzmarket), brand (zzbrand), numero oggetto PA (paobjnr), fornitore (zzlifnr) e cliente (zzkunnr) alle corrispondenti posizioni ACCIT.

- **Tipo:** Class (implementazione BAdI)
- **BAdI:** ACC_DOCUMENT (IF_EX_ACC_DOCUMENT~CHANGE)
- **Tabelle/CDS utilizzate:** (nessuna direttamente; opera sulle strutture documento ACCIT, BAPIPAREX)

### ZXKKEU11 (Enhancement Include -- COPA User Exit)

Enhancement include per la derivazione valori CO-PA (Analisi della Redditivita) durante l'elaborazione dei documenti di fatturazione. Deriva molteplici dimensioni COPA per ogni voce di fatturazione basandosi sugli attributi dell'anagrafica materiale: anno stagione prodotto, stagionalita prodotto, stagione originale, flag permanente, stato articolo (Normal/Permanent/Carry Over/Sell Through basato sui campi ZTMD_POLIOGG e parametri TVARVC), stagione pianificazione, gerarchia canale (subchannel1/subchannel2/channel/sub_channel/mc_subchannel da ZTMD_CHANNEL_MAP) e stagione di vendita (da ZTCO_SELL_SEA con verifica validita date). Utilizza caching statico (st_copa) per le prestazioni.

- **Tipo:** Enhancement Include (exit COPA)
- **Tabelle/CDS utilizzate:** ZTMD_MARAFG1, ZTMD_ORIGSEASMAP, FSH_SEASONS_MAT, ZTMD_POLIOGG, ZTMD_PERMAN_MAP, TVARVC, ZTMD_CHANNEL_MAP, ZTCO_SELL_SEA

### ZCL_IM_AC_DOCUMENT (Class -- BAdI Implementation)

Implementazione BAdI per IF_EX_AC_DOCUMENT (enhancement ZAC_DOCUMENT). Intercetta la creazione del documento contabile allo step CHANGE_INITIAL. Per le voci di ordine d'acquisto (ktosl = 'EIN') che appartengono a societa Ensemble (set ZCO_COCODE_ENSEMBLE) e NON sono in stabilimenti esclusi (set ZCO_WERKS_R1) e NON sono tipi di ordine d'acquisto esclusi (set ZCO_BSART_ENSEMBLE), deriva le dimensioni del coding block (brand, stagione, mercato, tipo vendita, linea, canale) delegando alla classe di servizio singleton ZCL_CO_CODBLOCK_DERIV.

- **Tipo:** Class (implementazione BAdI)
- **BAdI:** AC_DOCUMENT (IF_EX_AC_DOCUMENT~CHANGE_INITIAL)
- **Tabelle/CDS utilizzate:** ZCO_CDS_READ_SET, EKKO, ZCL_CO_CODBLOCK_DERIV (classe di servizio)

### ZCO_CDS_READ_SET (CDS View)

Vista CDS di utilita che legge le voci della tabella SETLEAF per un dato nome set (parametro p_setname). Restituisce segno, opzione, valori range low/high. Utilizzata in molteplici sviluppi per leggere dinamicamente le definizioni set SAP (es. ZCO_BSART_ENSEMBLE, ZCO_COCODE_ENSEMBLE, ZCO_WERKS_R1, Z_FREIGHT, Z_DUTIES, Z_PURCHASE, ecc.) come tabelle range ABAP.

- **Tipo:** CDS View
- **Tabelle/CDS utilizzate:** SETLEAF

### ZXVVFU04 (Enhancement Include -- Retail POS Inbound)

Enhancement include invocato durante l'elaborazione inbound IDoc retail POS (Point of Sale) / WPUBON. Arricchisce le voci contabili con dati di riferimento dai segmenti IDoc: assegna il numero documento di riferimento (xblnr) dai segmenti E1WPZ01/E1WPZ02 tramite ZCL_FI_WPUTAB_IDOC_HANDLER, e il riferimento ricevuta (zuonr/xref3) da E1WPB02 tramite ZCL_FI_WPUBON_IDOC_HANDLER. Deriva inoltre le dimensioni del coding block (brand, mercato, canale) richiamando il function module ZFMCO_MAP_COBL, e aggiusta la data valuta per il tipo documento VB.

- **Tipo:** Enhancement Include (VVFU04)
- **Tabelle/CDS utilizzate:** (opera sulle strutture XACCIT, XVBRP; delega a classi handler e FM)

### ZCL_FI_WPUBON_IDOC_HANDLER (Class)

Classe handler singleton per l'elaborazione IDoc WPUBON01 (inbound ricevute retail/POS). Gestisce la manipolazione dei segmenti IDoc: mappa i tipi di transazione (VORGANGART) e gli indicatori di segno (VORZEICHEN) tramite value mapping AIF, mappa i codici imposta (MWSKZ) per stabilimento/societa, gestisce gli aggiustamenti dei valori condizione (differenze KONDVALUE) e ricalcola le aliquote IVA dagli importi base. Fornisce metodi getter per estrarre i segmenti E1WPB02 per posizione, numero di riferimento esterno (XBLNR) e testo testata documento (BKTXT).

- **Tipo:** Class (pattern singleton)
- **Tabelle/CDS utilizzate:** /AIF/T_FFIX, /AIF/T_TFIX, EDIDS, T001K (tramite FM T001K_READ)

### ZCL_FI_WPUTAB_IDOC_HANDLER (Class)

Classe handler singleton per l'elaborazione IDoc di tipo WPUTAB (dati POS retail tabulari). Mappa i tipi di pagamento (ZAHLART) tramite value mapping AIF dal namespace CEGI_I. Fornisce metodi per estrarre i segmenti E1WPZ02 corrispondenti per tipo pagamento (KSCHL), rilevare transazioni di reso e modificare i dati IDoc. Complementa ZCL_FI_WPUBON_IDOC_HANDLER per un diverso tipo messaggio IDoc.

- **Tipo:** Class (pattern singleton)
- **Tabelle/CDS utilizzate:** /AIF/T_FFIX, /AIF/T_TFIX

### ZFI_R1_COST_STORE (Function Module)

Function module per l'elaborazione IDoc per la memorizzazione dei dati di costo standard ricevuti da un sistema esterno (R1/PLM). Effettua il parsing dei segmenti IDoc ZTFI_COST_SGM (testata: area di valutazione, versione, tipo costo, model/part/color/size), ZTFI_COST_ITM1 e ZTFI_COST_ITM2 (voci componenti di costo), e scrive sulla tabella personalizzata ZTFI_R1STDCOST. Applica logica di esclusione componenti di costo tramite ZTFI_R1INDVOC, supporta la conversione UdM tramite ZTMD_BADI13, e gestisce il versionamento dei record basato sulla data (chiusura record precedente, creazione nuovo). Gestione speciale per record ZCTYP=099: per bwkey=99 sostituisce con un singolo record 099; per bwkey=01 duplica un record 099 aggiuntivo accanto a quello standard. Il costo e normalizzato per peinh=1000.

- **Tipo:** Function Module (inbound IDoc)
- **Tabelle/CDS utilizzate:** ZTFI_R1STDCOST, ZTFI_COST_SGM, ZTFI_COST_ITM1, ZTFI_COST_ITM2, ZTFI_R1INDVOC, ZTMD_BADI13

### ZCO_UPDATE_STANDARD_COSTM_F01 (Include)

Include forms per il report ZCO_UPDATE_STANDARD_COST_MASS. Implementa il flusso di aggiornamento del costo standard: legge i materiali da MBEW/MARA, li confronta con i record di costo standard R1 in ZTFI_R1STDCOST utilizzando una gerarchia di fallback a piu livelli (da model+part+color+size fino a solo model, con combinazioni stagione/anno), e aggiorna la valutazione materiale SAP tramite BAPI_MATVAL_PRICE_CHANGE (per versione 90 -- variazione prezzo standard) o BAPI_MATERIAL_MAINTAINDATA_RT (per versione 91 -- prezzo commerciale). Supporta elaborazione parallela tramite RFC, output su file CSV, schedulazione job in background per gruppo materiale, notifica email tramite lista di distribuzione, visualizzazione ALV, e quattro modalita di selezione: Full, Delta (per intervallo date), No-SKU (prezzo standard zero) e Rielaborazione (dalla tabella log errori ZLE_FIN002_LOG). Utilizza ZTCO_STDCST_BWK per la mappatura stabilimento-area di valutazione.

- **Tipo:** Include (F01 forms)
- **Tabelle/CDS utilizzate:** MBEW, MARA, ZTFI_R1STDCOST, ZTFI_FIN002ZCTYP, ZTCO_STDCST_BWK, ZLE_FIN002_LOG, TVARVC, FSH_SEASONS_MAT
- **BAPI principali:** BAPI_MATVAL_PRICE_CHANGE, BAPI_MATERIAL_MAINTAINDATA_RT

### ZCL_IM_FI_ACDOCUMENT (Class -- BAdI Implementation)

Implementazione BAdI per IF_EX_AC_DOCUMENT (enhancement ZFI_ACDOCUMENT). Funzionalmente simile a ZCL_IM_AC_DOCUMENT ma distribuita in un enhancement spot separato. Intercetta tutte le voci del documento contabile (non filtrate per ktosl), legge i range di esclusione basati su set per societa, stabilimenti e tipi OdA, e deriva le dimensioni del coding block (brand, stagione, mercato, tipo vendita, linea, canale) tramite ZCL_CO_CODBLOCK_DERIV. Esclude i documenti corrispondenti al set BSART ensemble.

- **Tipo:** Class (implementazione BAdI)
- **BAdI:** AC_DOCUMENT (IF_EX_AC_DOCUMENT~CHANGE_INITIAL)
- **Tabelle/CDS utilizzate:** ZCO_CDS_READ_SET, EKKO, ZCL_CO_CODBLOCK_DERIV

### U929 -- YGGBS000 (Substitution Form)

Form di sostituzione per la derivazione del centro di costo sui conti economici negli stabilimenti Ensemble. Attivata durante la registrazione del documento FI (framework di sostituzione YGGBS000). Per gli stabilimenti Ensemble (validati tramite ZCO_MTRMST), e solo per i conti economici (escludendo i conti patrimoniali tramite controllo SKA1.xbilk), deriva il centro di costo da ZCO_REVCDC_PR basandosi su stabilimento e canale di distribuzione. Per i clienti e-commerce (KUNNR che inizia con 'ECOM'), tenta prima il canale 'DE', poi ricade sul canale di distribuzione predefinito dello stabilimento da T001W. I risultati vengono memorizzati in cache in una tabella statica per le prestazioni.

- **Tipo:** Form routine (sostituzione FI, YGGBS000)
- **Tabelle/CDS utilizzate:** ZCO_MTRMST, SKA1, T001W, ZCO_REVCDC_PR

### U932 -- YGGBS000 (Substitution Form)

Form di sostituzione segnaposto vuota. Riservata per utilizzo futuro all'interno del framework di sostituzione YGGBS000.

- **Tipo:** Form routine (sostituzione FI, YGGBS000)
- **Tabelle/CDS utilizzate:** (nessuna -- vuota)

### U933 -- YGGBS000 (Substitution Form)

Form di sostituzione segnaposto vuota. Riservata per utilizzo futuro all'interno del framework di sostituzione YGGBS000.

- **Tipo:** Form routine (sostituzione FI, YGGBS000)
- **Tabelle/CDS utilizzate:** (nessuna -- vuota)

### ZCL_CO_CODBLOCK_DERIV (Class)

Classe di servizio singleton per la derivazione delle dimensioni del coding block. Richiamata da molteplici implementazioni BAdI (ZCL_IM_AC_DOCUMENT, ZCL_IM_FI_ACDOCUMENT) e dall'enhancement ZXVVFU04. Accetta gli attributi della voce documento (stabilimento, conto, tipo documento, societa, tipo origine, centro di costo, partner commerciale, materiale) e delega al function module ZFMCO_MAP_COBL per la logica di derivazione effettiva. Restituisce i campi personalizzati del coding block: brand (zzbrand), stagione (zzseason), mercato (zzmarket), tipo vendita (zzsalestyp), linea (zzline) e canale (zzchannel). Utilizza una tabella cache hashed indicizzata su tutti i parametri di input per evitare chiamate FM ridondanti.

- **Tipo:** Class (singleton, servizio)
- **Tabelle/CDS utilizzate:** (delega a ZFMCO_MAP_COBL; memorizza i risultati in cache internamente)

### U943 -- YGGBR000 (Validation Form)

Form di validazione per il controllo delle date attraverso diversi fusi orari durante la registrazione del documento di fatturazione (VBRK). Per le spedizioni non intercompany (canale di distribuzione diverso da 'IC'), converte data/ora di sistema nel fuso orario locale della societa (tramite ADRC/T001 indirizzo) e valida che ne la data di registrazione (BUDAT) ne la data documento (BLDAT) superino la data corrente locale. Restituisce b_result = false (validazione fallita) se una delle date e nel futuro rispetto al fuso orario della societa.

- **Tipo:** Form routine (validazione FI, YGGBR000)
- **Tabelle/CDS utilizzate:** LIKP, ADRC, T001
