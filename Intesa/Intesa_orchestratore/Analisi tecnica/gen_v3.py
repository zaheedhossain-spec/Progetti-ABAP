# -*- coding: utf-8 -*-
"""
Genera Orchestratore_SAP_V3.docx partendo dal template V1.
Migliora: Daemon unificato, no tag V_2.00, encoding corretto,
inventario completo, contenuto approfondito.
"""
from docx import Document
from docx.oxml.ns import qn
from copy import deepcopy
from docx.shared import Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH

# ---------- CONFIG ----------
TEMPLATE = r"C:\Users\zhossain012\Desktop\Progetti\Intesa\Intesa_orchestratore\Analisi tecnica\Orchestratore_SAP.docx"
OUTPUT   = r"C:\Users\zhossain012\Desktop\Progetti\Intesa\Intesa_orchestratore\Analisi tecnica\Orchestratore_SAP_V3.docx"

# ---------- HELPERS ----------
def find_body_content_start(doc):
    """Trova dove inizia il contenuto dopo copertina+TOC."""
    body = doc.element.body
    children = list(body)
    for ci, child in enumerate(children):
        if child.tag == qn('w:p'):
            pPr = child.find(qn('w:pPr'))
            if pPr is not None:
                pStyle = pPr.find(qn('w:pStyle'))
                if pStyle is not None and pStyle.get(qn('w:val')) in ('Titolo1', 'Heading1', 'Heading 1'):
                    return ci
    return 45  # fallback

def clear_body_from(doc, start_ci):
    """Rimuove tutto il body dal child index in poi, tranne sectPr."""
    body = doc.element.body
    children = list(body)
    for ci in range(len(children) - 1, start_ci - 1, -1):
        child = children[ci]
        if child.tag == qn('w:sectPr'):
            continue
        body.remove(child)

def add_heading(doc, text, level=1):
    style_map = {1: 'Titolo1', 2: 'Titolo2', 3: 'Titolo3'}
    style_name = style_map.get(level, 'Titolo1')
    p = doc.add_paragraph(text)
    try:
        p.style = doc.styles[style_name]
    except KeyError:
        p.style = doc.styles[f'Heading {level}']
    return p

def add_para(doc, text, bold_prefix=None):
    p = doc.add_paragraph()
    if bold_prefix:
        run = p.add_run(bold_prefix)
        run.bold = True
    if text:
        p.add_run(text)
    return p

def add_bullet(doc, text):
    p = doc.add_paragraph()
    p.add_run('\u2022 ' + text)
    return p

def add_table(doc, headers, rows):
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    try:
        table.style = 'Table Grid'
    except Exception:
        pass
    # Header
    for j, h in enumerate(headers):
        cell = table.rows[0].cells[j]
        cell.text = ''
        run = cell.paragraphs[0].add_run(h)
        run.bold = True
    # Data
    for i, row in enumerate(rows):
        for j, val in enumerate(row):
            table.rows[i + 1].cells[j].text = str(val)
    doc.add_paragraph()  # spacer
    return table

# ---------- MAIN ----------
def main():
    doc = Document(TEMPLATE)

    # Aggiorna versione nella tabella metadata (tabella 1)
    for row in doc.tables[1].rows:
        cells = [c.text.strip() for c in row.cells]
        if 'V_1' in cells[0] or '1.00' in cells[0]:
            row.cells[0].text = 'V_2.00'
            row.cells[1].text = 'Ottobre 2026'
            row.cells[2].text = 'Integrazione REST API per SAP AFC, query ADBC, esecuzione DTP, pre/post check configurabili'
            break
    else:
        # Aggiungi riga
        tbl = doc.tables[1]
        new_row = tbl.add_row()
        new_row.cells[0].text = 'V_2.00'
        new_row.cells[1].text = 'Ottobre 2026'
        new_row.cells[2].text = 'Integrazione REST API per SAP AFC, query ADBC, esecuzione DTP, pre/post check configurabili'

    # Trova e pulisci body
    start_ci = find_body_content_start(doc)
    clear_body_from(doc, start_ci)

    # ============================================================
    # 1. INTRODUZIONE
    # ============================================================
    add_heading(doc, 'Introduzione', 1)
    add_para(doc, "Il presente documento descrive l\u2019architettura tecnica e il disegno di dettaglio dell\u2019Orchestratore SAP, una piattaforma enterprise sviluppata in ambiente SAP BW/4HANA per l\u2019orchestrazione di processi batch, la schedulazione di programmi ABAP, l\u2019esecuzione di Function Module, Process Chain e DTP BW, la gestione delle dipendenze tra task, il monitoraggio delle esecuzioni e la gestione degli errori.")
    add_para(doc, "L\u2019Orchestratore rappresenta una soluzione riutilizzabile e configurabile, progettata per coordinare l\u2019esecuzione sequenziale e parallela di step tecnici su sistemi SAP locali e remoti (via RFC), garantendo affidabilit\u00e0, tracciabilit\u00e0 e possibilit\u00e0 di intervento operativo. La soluzione supporta il protocollo REST richiesto da SAP Advanced Financial Closing (AFC), esponendo un set di API HTTP che permettono ad AFC di creare task, consultare lo stato dei job e leggere le definizioni dei processi orchestrabili.")
    add_para(doc, "Nei capitoli successivi vengono descritti in dettaglio:")
    add_bullet(doc, "l\u2019architettura applicativa e tecnica logica della soluzione;")
    add_bullet(doc, "il modello di configurazione (processi, step, dipendenze, parallelismo);")
    add_bullet(doc, "il workflow di esecuzione con stati tecnici e logici;")
    add_bullet(doc, "la progettazione ABAP (report, classi, function module, job scheduler);")
    add_bullet(doc, "il modello dati (tabelle customizing, runtime, logging, query);")
    add_bullet(doc, "l\u2019inventario completo degli oggetti tecnici;")
    add_bullet(doc, "il framework di logging e audit trail;")
    add_bullet(doc, "le assunzioni architetturali.")

    # ============================================================
    # 2. SCOPO DELLA SOLUZIONE
    # ============================================================
    add_heading(doc, 'Scopo della Soluzione', 1)
    add_para(doc, "L\u2019Architettura Orchestratore nasce con la finalit\u00e0 di fornire un framework tecnico centralizzato per:")
    add_bullet(doc, "Sequenzializzare il lancio di procedure tecniche su pi\u00f9 sistemi SAP;")
    add_bullet(doc, "Garantire l\u2019affidabilit\u00e0 dell\u2019esecuzione attraverso gestione asincrona e disaccoppiata;")
    add_bullet(doc, "Assicurare il monitoraggio in tempo reale dello stato di avanzamento;")
    add_bullet(doc, "Centralizzare la tracciabilit\u00e0 ai fini di auditing, troubleshooting e analisi storica;")
    add_bullet(doc, "Abilitare l\u2019intervento operativo con possibilit\u00e0 di restart e recovery;")
    add_bullet(doc, "Gestire il parallelismo configurabile tra step;")
    add_bullet(doc, "Implementare meccanismi di retry automatico e timeout configurabili;")
    add_bullet(doc, "Supportare l\u2019esecuzione di Report ABAP, Function Module, Process Chain, DTP BW e job PAPM;")
    add_bullet(doc, "Esporre API REST per integrazione con SAP Advanced Financial Closing (AFC).")
    add_para(doc, "La soluzione \u00e8 interamente configurabile tramite tabelle di customizing e non richiede modifiche al codice per l\u2019aggiunta di nuovi processi orchestrabili.")

    # ============================================================
    # 3. ARCHITETTURA APPLICATIVA LOGICA
    # ============================================================
    add_heading(doc, 'Architettura Applicativa Logica', 1)
    add_para(doc, "L\u2019architettura applicativa si articola su tre livelli logici:")
    add_para(doc, "Sistema esterno che genera gli eventi di avvio tramite chiamata REST (SAP AFC) o RFC asincrona. L\u2019Event Source comunica con l\u2019Orchestratore attraverso il Daemon, che funge da punto di ingresso unificato.", bold_prefix="Livello 1 \u2014 Event Source: ")
    add_para(doc, "Risiede nel Data Hub (SAP BW/4HANA). Comprende tutti i moduli dell\u2019Orchestratore: Event Manager, Daemon, Task Runner, Task Checker, Log Manager, Administration Dashboard. Ogni modulo ha responsabilit\u00e0 specifiche e comunica con gli altri tramite le tabelle di stato e il DB layer centralizzato (ZCL_AFC_DB).", bold_prefix="Livello 2 \u2014 Orchestrator Engine: ")
    add_para(doc, "Sistemi di esecuzione raggiunti via RFC o localmente. Includono il Data Hub stesso, sistemi FPSL e S/4HANA. L\u2019esecuzione pu\u00f2 avvenire in modalit\u00e0 locale (sul Data Hub) o remota (via RFC verso sistemi satellite). La verifica di raggiungibilit\u00e0 avviene tramite RFC_VERIFY_DESTINATION + RFCPING.", bold_prefix="Livello 3 \u2014 Target Systems: ")

    # ============================================================
    # 4. ARCHITETTURA TECNICA LOGICA
    # ============================================================
    add_heading(doc, 'Architettura Tecnica Logica', 1)
    add_para(doc, "L\u2019Orchestratore \u00e8 composto da sette moduli tecnici che concorrono all\u2019organizzazione e all\u2019esecuzione dei processi. Ogni modulo ha responsabilit\u00e0 specifiche e interagisce con gli altri attraverso il DB layer centralizzato (ZCL_AFC_DB) e le tabelle di stato.")

    # 4.1 Event Manager
    add_heading(doc, 'Event Manager', 2)
    add_para(doc, None, bold_prefix="Responsabilit\u00e0:")
    add_para(doc, "L\u2019Event Manager \u00e8 il punto di ingresso dell\u2019Orchestratore. Riceve gli eventi di esecuzione tramite chiamata RFC asincrona o tramite il layer REST AFC, li valida e li trasforma in task persistenti.")
    add_para(doc, None, bold_prefix="Funzionamento:")
    add_bullet(doc, "Ricezione eventi: chiamata RFC asincrona con parametri (ID transazione, ID task, Legal Entity, Periodo) oppure POST /Job dal Daemon REST;")
    add_bullet(doc, "Validazione: verifica completezza parametri e assenza duplicati;")
    add_bullet(doc, "Persistenza: invoca ZCL_AFC_DB=>CREATE_TASK per creare il task in ZAFC_TASK \u2014 genera automaticamente ZID_TRANSAZIONE tramite number range ZID_TRANS;")
    add_bullet(doc, "Creazione step: CREATE_TASK_STEP legge il customizing (ZAFC_STEP_CUST) e genera tutti gli step associati in ZAFC_STEP;")
    add_bullet(doc, "Logging iniziale: ogni step creato viene registrato in ZAFC_LOG;")
    add_bullet(doc, "Gestione errori: in caso di fallimento INSERT, viene sollevata l\u2019eccezione EX_INSERT_TASK/EX_INSERT_STEP.")
    add_para(doc, None, bold_prefix="Input:")
    add_bullet(doc, "IV_ID_TRANSAZIONE (generato automaticamente da number range ZID_TRANS)")
    add_bullet(doc, "IV_ID_TASK (identificativo task)")
    add_bullet(doc, "IV_LENTITY (legal entity / societ\u00e0)")
    add_bullet(doc, "IV_PERIODO (periodo di elaborazione)")
    add_bullet(doc, "IV_REFERENCEID (opzionale \u2014 ID di riferimento AFC)")
    add_bullet(doc, "IV_USER (opzionale \u2014 utente AFC)")
    add_bullet(doc, "IV_JOBNAME (opzionale \u2014 nome job definition AFC)")

    # 4.2 Daemon (UNIFICATO con AFC Integration)
    add_heading(doc, 'Daemon', 2)
    add_para(doc, "Il Daemon \u00e8 il componente che gestisce la comunicazione tra SAP Advanced Financial Closing e i moduli interni dell\u2019Orchestratore. \u00c8 implementato come servizio REST tramite la classe ZCL_AFC_REST_API_HANDLER, esposta via ICF (Internet Communication Framework). Risiede nel Data Hub e rappresenta il punto di ingresso unificato per la creazione e il monitoraggio dei task.", bold_prefix="Responsabilit\u00e0: ")
    add_para(doc, None, bold_prefix="Implementazione:")
    add_bullet(doc, "Classe: ZCL_AFC_REST_API_HANDLER \u2014 implementa IF_HTTP_EXTENSION")
    add_bullet(doc, "Entry point: IF_HTTP_EXTENSION~HANDLE_REQUEST \u2192 ROUTE_REQUEST")
    add_bullet(doc, "Serializzazione/deserializzazione JSON tramite /UI2/CL_JSON")
    add_para(doc, None, bold_prefix="Funzionamento:")
    add_bullet(doc, "Riceve le richieste HTTP da AFC e le instrada verso i metodi handler appropriati;")
    add_bullet(doc, "Crea nuovi task tramite ZCL_AFC_DB=>CREATE_TASK con number range ZID_TRANS;")
    add_bullet(doc, "Comunica gli aggiornamenti di stato al sistema esterno in formato JSON;")
    add_bullet(doc, "Gestione asincrona: garantisce che nessun evento venga perso;")
    add_bullet(doc, "In caso di indisponibilit\u00e0, l\u2019evento resta nel sistema sorgente e viene ritentato.")

    add_para(doc, None, bold_prefix="Endpoint esposti:")
    add_table(doc,
        ['Metodo HTTP', 'Path', 'Handler', 'Descrizione'],
        [
            ['GET', '/capabilities', 'HANDLE_GET_CAPABILITIES', 'Capabilities (supportsNotification, applicationUrl)'],
            ['GET', '/JobDefinition', 'HANDLE_GET_JOBDEFINITIONS', 'Lista job definitions da ZAFC_SRV_JOBDEF'],
            ['GET', '/JobDefinition/{name}', 'HANDLE_GET_JOBDEFINITION', 'Singola job definition'],
            ['GET', '/JobDefinition/{name}/parameters', 'HANDLE_GET_JOB_PARAMETERS', 'Parametri job da ZAFC_SRV_PARAM'],
            ['GET', '/Job/{id}', 'HANDLE_GET_JOB', 'Stato task per ID transazione'],
            ['POST', '/Job', 'HANDLE_POST_JOB', 'Crea nuovo task \u2192 ZCL_AFC_DB=>CREATE_TASK'],
        ])

    add_para(doc, None, bold_prefix="POST /Job \u2014 corpo JSON atteso:")
    add_para(doc, '{"name":"TASK_ID","referenceID":"...","parameters":[{"name":"CompanyCode","value":"1000"},{"name":"FiscalYearPeriod","value":"202601"},{"name":"CustomField3","value":"TASK_ID"},{"name":"UserResponsible","value":"user@pwc.com"}]}')

    add_para(doc, None, bold_prefix="Mapping parametri JSON \u2192 campi ABAP:")
    add_bullet(doc, "CompanyCode \u2192 lookup in ZAFC_LENTITY \u2192 ZLENTITY")
    add_bullet(doc, "FiscalYearPeriod \u2192 ZPERIODO")
    add_bullet(doc, "CustomField3 \u2192 ZID_TASK")
    add_bullet(doc, "UserResponsible \u2192 ZUSER")

    add_para(doc, None, bold_prefix="Mapping stato logico \u2192 stato AFC:")
    add_table(doc,
        ['Stato Logico', 'Valore', 'Stringa AFC'],
        [
            ['New', '0', 'requested'],
            ['WIP', '1', 'running'],
            ['Completed', '2', 'completed'],
            ['Comp. Warnings', '3', 'completedWithWarning'],
            ['Comp. Error', '4', 'completedWithError'],
            ['On Hold', '5', 'failed'],
        ])

    add_para(doc, None, bold_prefix="Tabelle di supporto:")
    add_table(doc,
        ['Tabella', 'Contenuto'],
        [
            ['ZAFC_SRV_JOBDEF', 'Definizioni job AFC (name, description, version, vendorname)'],
            ['ZAFC_SRV_PARAM', 'Parametri per job definition (name, jobname, type, datatype, required)'],
            ['ZAFC_LENTITY', 'Mapping CompanyCode \u2192 ZLENTITY'],
            ['ZAFC_TASK', 'Lettura stato task dopo creazione'],
        ])

    # 4.3 Task Runner
    add_heading(doc, 'Task Runner', 2)
    add_para(doc, "Classe: ZCL_AFC_TASK_RUNNER. Pattern Singleton (class_constructor carica dati una volta).", bold_prefix="Responsabilit\u00e0: ")
    add_para(doc, "Seleziona tutti i task in stato NEW o WIP, per ciascuno determina lo step successivo da avviare e lo esegue tramite ZCL_AFC_STEP.")
    add_para(doc, None, bold_prefix="Flusso:")
    add_bullet(doc, "GET_TASK_LIST con filtri su ZLENTITY, ZPERIODO, ZID_TASK;")
    add_bullet(doc, "Per ogni task: GET_NEXT_STEP determina lo step eseguibile (predecessori soddisfatti, parallelismo libero);")
    add_bullet(doc, "Validazione: VALIDATE_EXECUTION_MONTH, VALIDATE_PARALLELISM, VALIDATE_PREDECESSOR;")
    add_bullet(doc, "SPECIAL_FUNCTION: verifica codici funzione speciali (es. 01:LENTITY-TASKID per check task gemelli);")
    add_bullet(doc, "PRE_ACTIVITIES: esegue FM pre-check (es. Z_FM_CHECK_TIME);")
    add_bullet(doc, "Submit tramite ZCL_AFC_STEP_EXECUTOR;")
    add_bullet(doc, "CHECK_ON_HOLD_TASK: se tutti gli step sono ON_HOLD, il task viene posto ON_HOLD.")

    # 4.4 Task Checker
    add_heading(doc, 'Task Checker', 2)
    add_para(doc, "Classe: ZCL_AFC_TASK_CHECKER. Pattern Strategy (dispatch per tipo step).", bold_prefix="Responsabilit\u00e0: ")
    add_para(doc, "Monitora lo stato tecnico degli step in esecuzione (IN_PROGRESS). Per ogni step verifica se il job/chain/DTP \u00e8 terminato e ne determina l\u2019esito.")
    add_para(doc, None, bold_prefix="Tipi di check:")
    add_table(doc,
        ['Z_STEP_TYPE', 'Metodo di Check', 'Descrizione'],
        [
            ['JOB / PRG / PAPM', 'CHECK_JOB_STATUS', 'Verifica stato job batch (TBTCO)'],
            ['CHAIN', 'CHECK_CHAIN_STATUS', 'Verifica stato process chain (RSPC_API_CHAIN_GET_STATUS)'],
            ['DTP', 'Z_AFC_CHECK_DTP_STAT', 'Verifica stato DTP (CL_RSBK_REQUEST=>GET_USTATE)'],
            ['FM', 'Immediato', 'FM sincrona \u2014 esito disponibile subito'],
        ])
    add_para(doc, None, bold_prefix="Dopo il check tecnico:")
    add_bullet(doc, "TEC_OK \u2192 POST_ACTIVITIES (FM o Query di controllo);")
    add_bullet(doc, "TEC_KO \u2192 ON_HOLD, registrazione errore in ZAFC_LOG;")
    add_bullet(doc, "Ancora in corso \u2192 nessuna azione, check al prossimo ciclo;")
    add_bullet(doc, "UPDATE_EXEC_ENDTIME: salva data/ora fine esecuzione in ZAFC_STEP.")

    # 4.5 Log Manager
    add_heading(doc, 'Log Manager', 2)
    add_para(doc, "Fornisce servizi trasversali di logging. Ogni transizione di stato genera un record in ZAFC_LOG con timestamp, stato tecnico/logico, messaggio e dati di esecuzione (jobname, jobcount, chain_logid).", bold_prefix="Responsabilit\u00e0: ")
    add_para(doc, None, bold_prefix="Principi:")
    add_bullet(doc, "Il log \u00e8 immutabile (solo INSERT, mai UPDATE/DELETE);")
    add_bullet(doc, "L\u2019ID \u00e8 auto-incrementale (SELECT MAX(ZID_LOG) + 1);")
    add_bullet(doc, "Timestamp preciso: data (sy-datum) + ora (sy-uzeit);")
    add_bullet(doc, "Messaggio: testo libero con dettaglio errore o operazione.")

    # 4.6 Administration Dashboard
    add_heading(doc, 'Administration Dashboard', 2)
    add_para(doc, "Report: ZAFC_DASHBOARD.", bold_prefix="Responsabilit\u00e0: ")
    add_para(doc, "Dashboard ALV editabile per il monitoraggio e la gestione operativa dei task. Visualizza tutti gli step con stati, timestamp, messaggi e permette la modifica manuale degli stati.")
    add_para(doc, None, bold_prefix="Funzionalit\u00e0:")
    add_bullet(doc, "Visualizzazione ALV Grid con filtri per transazione, legal entity, periodo, task, stato, data creazione;")
    add_bullet(doc, "Modifica inline stati tecnico e logico con dropdown (F4);")
    add_bullet(doc, "Bottoni azione: Modifica stato, Refresh, Init. on Hold, Init. Error, Comp. on Hold, Comp. Error;")
    add_bullet(doc, "Hotspot su colonna LOG: popup con storico completo transizioni di stato;")
    add_bullet(doc, "Hotspot su JOBCOUNT: visualizzazione job log SAP;")
    add_bullet(doc, "Evidenziazione visiva delle righe modificate;")
    add_bullet(doc, "Varianti di layout salvabili (i_save = \u2018A\u2019).")

    # ============================================================
    # 5. MODELLO DI CONFIGURAZIONE
    # ============================================================
    add_heading(doc, 'Modello di Configurazione', 1)
    add_para(doc, "L\u2019Orchestratore \u00e8 interamente guidato dalla configurazione. L\u2019aggiunta di nuovi processi orchestrabili non richiede sviluppo ABAP ma solo la manutenzione delle tabelle di customizing.")

    add_heading(doc, 'Definizione Processi', 2)
    add_para(doc, "Un processo orchestrabile \u00e8 definito dalla combinazione:")
    add_bullet(doc, "Transazione (ZID_TRANSAZIONE): generato automaticamente tramite number range ZID_TRANS (object ZID_TRANS, nr_range 01)")
    add_bullet(doc, "Task (ZID_TASK): raggruppamento logico di step")
    add_bullet(doc, "Legal Entity (ZLENTITY): societ\u00e0/entit\u00e0 per cui il processo \u00e8 configurato")
    add_bullet(doc, "Periodo (ZPERIODO): periodo di riferimento dell\u2019esecuzione")
    add_para(doc, "La relazione \u00e8: 1 Transazione \u2192 N Task \u2192 M Step per Task.")

    add_heading(doc, 'Definizione Step', 2)
    add_para(doc, "Ogni step \u00e8 configurato nella tabella ZAFC_STEP_CUST con i seguenti parametri:")
    add_table(doc,
        ['Campo', 'Descrizione'],
        [
            ['ZLENTITY', 'Legal Entity'],
            ['ZID_TASK', 'Task di appartenenza'],
            ['ZID_STEP', 'Identificativo step (es. 4.1.6.1 o XX-1-1)'],
            ['Z_STEP_NAME', 'Nome programma/chain/FM da eseguire'],
            ['Z_STEP_TYPE', 'Tipo: JOB, FM, CHAIN, DTP, PAPM, RFC'],
            ['Z_STEP_DESCR', 'Descrizione leggibile'],
            ['ZID_SYSTEM', 'Sistema target (S4, FPSL, DH)'],
            ['Z_STEP_VARIANT', 'Variante del programma'],
            ['Z_STEP_PRE_CHECK', 'FM di pre-check'],
            ['Z_STEP_POST_CHECK', 'FM/Query di post-check'],
            ['Z_STEP_STATUS_MODE', 'Modalit\u00e0 post-check: FM, QRY o vuoto'],
            ['Z_STEP_TIMEOUT', 'Timeout in ore'],
            ['Z_F_STEP_RECYC', 'Flag retry automatico'],
            ['Z_F_ERROR_TYPE', 'Tipo errore: T (tecnico), B (bloccante)'],
            ['Z_STEP_1_M', 'Flag: esecuzione ogni mese'],
            ['Z_ADDITIONAL_PARAM', 'Parametri speciali (es. 01:LENTITY-TASKID)'],
            ['ZID_PRECGRP', 'Step predecessore (alternativo a ZAFC_PREDECESSOR)'],
        ])

    add_heading(doc, 'Gestione Dipendenze', 2)
    add_para(doc, "Le dipendenze tra step all\u2019interno dello stesso task sono gestite tramite la tabella ZAFC_PREDECESSOR.")
    add_para(doc, None, bold_prefix="Logica di validazione (ZCL_AFC_STEP\u21d2VALIDATE_PREDECESSOR):")
    add_bullet(doc, "Recupera gli step predecessori dalla tabella ZAFC_PREDECESSOR per lo step corrente;")
    add_bullet(doc, "Se non presenti record in ZAFC_PREDECESSOR, usa il campo ZID_PRECGRP del customizing come singolo predecessore;")
    add_bullet(doc, "Per ogni predecessore verifica lo stato logico:")
    add_para(doc, "  \u2013 COMPLETED (2) o COMP_WRG (3) \u2192 predecessore soddisfatto")
    add_para(doc, "  \u2013 NEW (0), WIP (1), ON_HOLD (5), COMP_ERR (4) \u2192 predecessore NON soddisfatto \u2192 step bloccato")
    add_bullet(doc, "Se almeno un predecessore non \u00e8 soddisfatto: lo step resta nel suo stato corrente e viene registrato un messaggio di log.")

    add_heading(doc, 'Gestione Parallelismo', 2)
    add_para(doc, "Il parallelismo \u00e8 controllato a due livelli (ZCL_AFC_STEP\u21d2VALIDATE_PARALLELISM):")
    add_para(doc, "Se c\u2019\u00e8 almeno un altro step IN PROGRESS nello stesso task, lo step corrente non viene avviato. Logica semplificata con LINE_EXISTS.", bold_prefix="Livello 1 \u2014 Parallelismo intra-task: ")
    add_para(doc, "Verifica se lo stesso programma (z_step_name) \u00e8 gi\u00e0 in esecuzione in qualsiasi altro step/task (ZCL_AFC_DB\u21d2GET_RUNNING_PARALLEL_STEP con filtro IV_LENTITY). Se trovato, lo step non viene avviato per evitare conflitti di esecuzione.", bold_prefix="Livello 2 \u2014 Parallelismo cross-task: ")

    add_heading(doc, 'Timeout e Retry', 2)
    add_para(doc, None, bold_prefix="Timeout (ZCL_AFC_STEP\u21d2CHECK_TIME_OUT):")
    add_bullet(doc, "Applicabile a step di tipo PRG e PAPM;")
    add_bullet(doc, "Calcola le ore trascorse dall\u2019avvio (SALP_SM_CALC_TIME_DIFFERENCE);")
    add_bullet(doc, "Se ore_trascorse > z_step_timeout: stato_tecnico/logico = ON_HOLD, messaggio e026(ZAFC_MSG);")
    add_bullet(doc, "Se non superato e retry attivo: reset a NEW/NEW per riesecuzione.")
    add_para(doc, None, bold_prefix="Retry automatico (ZCL_AFC_STEP\u21d2RETRY_ON_FAILURE):")
    add_bullet(doc, "Attivato solo se flag z_f_step_recyc = TRUE;")
    add_bullet(doc, "Condizione: stato_logico = COMP_ERR dopo FINAL_CHECK;")
    add_bullet(doc, "Azione: invoca CHECK_TIME_OUT che decide se ritentare (reset a NEW) o porre ON_HOLD.")

    add_heading(doc, 'Definizione Query di Controllo', 2)
    add_para(doc, "Le query SQL di post-check sono configurate nella tabella ZAFC_QUERY_DEF. Vengono invocate da ZCL_AFC_STEP\u21d2POST_ACTIVITIES quando Z_STEP_STATUS_MODE = \u2018QRY\u2019.")
    add_table(doc,
        ['Campo', 'Descrizione'],
        [
            ['ZQUERY_ID', 'Identificativo query'],
            ['ZSQL_SCRIPT', 'Script SQL (o riferimento SO10)'],
            ['ZPROVIDER', 'TABLE (inline) o SO10 (testo standard)'],
            ['ZFUNC_MAP', 'FM mapper per risoluzione parametri (es. Z_AFC_QRY_CALLMONTH)'],
        ])
    add_para(doc, "Le FM mapper hanno interfaccia standard: IS_STEP, IS_TASK, IS_CUST in import; TT_PARAMS (tabella nome/valore) in export. Il flusso completo: legge SQL \u2192 risolve parametri via FM (ZFUNC_MAP) \u2192 sostituisce placeholder %%NOME%% \u2192 esegue via ADBC \u2192 scrive esito in ZAFC_QUERYRESULT + ZAFC_QUERY_ESITI.")
    add_para(doc, "Multi-query: se il provider \u00e8 SO10, il testo pu\u00f2 contenere pi\u00f9 query separate da $ENDOFQUERY$. ZCL_AFC_QUERY le esegue in sequenza, fermandosi al primo KO. Esito: 0 righe = OK, >0 righe = KO, eccezione = ERROR.")

    # ============================================================
    # 6. WORKFLOW DI ESECUZIONE
    # ============================================================
    add_heading(doc, 'Workflow di Esecuzione', 1)

    add_heading(doc, 'Stato Tecnico', 2)
    add_para(doc, "Lo stato tecnico rappresenta l\u2019esito dell\u2019esecuzione tecnica dello step (job completato, fallito, in attesa).")
    add_table(doc,
        ['Valore', 'Costante', 'Descrizione'],
        [
            ['0', 'CV_TEC_NEW', 'Nuovo \u2014 non ancora eseguito'],
            ['1', 'CV_TEC_IP', 'In Progress \u2014 esecuzione in corso'],
            ['2', 'CV_TEC_WAIT', 'Wait \u2014 in attesa'],
            ['3', 'CV_TEC_OK', 'Technical OK \u2014 esecuzione completata con successo'],
            ['4', 'CV_TEC_KO', 'Technical KO \u2014 esecuzione fallita'],
            ['5', 'CV_TEC_SKIP', 'Skip \u2014 step saltato (mese non valido)'],
        ])

    add_heading(doc, 'Stato Logico', 2)
    add_para(doc, "Lo stato logico rappresenta il raggiungimento dell\u2019obiettivo funzionale dello step (dato elaborato correttamente, controllo superato).")
    add_table(doc,
        ['Valore', 'Costante', 'Descrizione'],
        [
            ['0', 'CV_LOG_NEW', 'New'],
            ['1', 'CV_LOG_WIP', 'Work in Progress'],
            ['2', 'CV_LOG_COMPLETED', 'Completed'],
            ['3', 'CV_LOG_COMP_WRG', 'Completed with Warnings'],
            ['4', 'CV_LOG_COMP_ERR', 'Completed with Error'],
            ['5', 'CV_LOG_ONHOLD', 'On Hold / Failed'],
        ])

    add_heading(doc, 'Workflow Operativo', 2)
    add_heading(doc, 'Esecuzione con Successo', 3)
    add_para(doc, "Tutti gli step completano con esito positivo:")
    add_bullet(doc, "Stato tecnico: Technical OK (3)")
    add_bullet(doc, "Stato logico: Completed (2)")
    add_bullet(doc, "Il Task Runner aggiorna lo stato del task a Completed (2)")
    add_bullet(doc, "Se presenti step con Comp. Warnings: task \u2192 Completed with Warnings (3)")

    add_heading(doc, 'Gestione Errori Tecnici', 3)
    add_para(doc, "Lo step fallisce tecnicamente (job abort, RFC error, pre-check KO):")
    add_bullet(doc, "Stato tecnico: Technical KO (4) o On Hold (5)")
    add_bullet(doc, "Stato logico: On Hold (5)")
    add_bullet(doc, "Se z_f_error_type = \u2018T\u2019: solo il team operativo interviene")
    add_bullet(doc, "Il task rimane in stato WIP")
    add_bullet(doc, "Dopo la remediation: l\u2019operatore dalla Dashboard riporta lo stato a New (0) \u2192 il Task Runner riesegue lo step")

    add_heading(doc, 'Gestione Errori Funzionali', 3)
    add_para(doc, "Lo step completa tecnicamente ma il post-check rileva un\u2019anomalia funzionale:")
    add_bullet(doc, "Stato tecnico: Technical OK (3) \u2014 il job \u00e8 terminato correttamente")
    add_bullet(doc, "Stato logico: Completed with Error (4)")
    add_bullet(doc, "Se z_f_error_type = \u2018B\u2019: errore bloccante, il task viene posto ON_HOLD")
    add_bullet(doc, "Se z_f_step_recyc = TRUE: retry automatico tramite CHECK_TIME_OUT")
    add_bullet(doc, "Se timeout non superato: reset a New/New per riesecuzione")
    add_bullet(doc, "Se timeout superato: On Hold definitivo, richiede intervento manuale")

    # ============================================================
    # 7. PROGETTAZIONE TECNICA ABAP
    # ============================================================
    add_heading(doc, 'Progettazione Tecnica ABAP', 1)

    add_heading(doc, 'Report', 2)
    add_table(doc,
        ['Report', 'Descrizione', 'Schedulazione'],
        [
            ['ZAFC_TASK_RUNNER', 'Avvia il Task Runner', 'Job periodico (ogni N minuti)'],
            ['ZAFC_TASK_CHECKER', 'Avvia il Task Checker', 'Job periodico (ogni N minuti)'],
            ['ZAFC_INSERT_TASK', 'Entry point per creazione task (RFC)', 'On demand'],
            ['ZAFC_DASHBOARD', 'Dashboard di monitoraggio ALV', 'Interattivo (SE38/SA38)'],
            ['ZAFC_PAR', 'Entry point SIMGH per customizing', 'Interattivo (SE38)'],
        ])

    add_heading(doc, 'Classi', 2)
    add_table(doc,
        ['Classe', 'Responsabilit\u00e0', 'Pattern'],
        [
            ['ZCL_AFC_TASK_RUNNER', 'Orchestrazione esecuzione task', 'Singleton'],
            ['ZCL_AFC_TASK_CHECKER', 'Monitoraggio stato step in esecuzione', 'Strategy'],
            ['ZCL_AFC_STEP', 'Ciclo di vita singolo step', 'Factory + State'],
            ['ZCL_AFC_STEP_EXECUTOR', 'Esecuzione effettiva step (job/chain/FM/DTP)', 'Strategy'],
            ['ZCL_AFC_DB', 'Data Access Layer centralizzato', 'Repository / DAO'],
            ['ZCL_AFC_QUERY', 'Esecuzione query SQL di post-check via ADBC', 'Command'],
            ['ZCL_AFC_REST_API_HANDLER', 'Servizio REST per integrazione AFC (Daemon)', 'ICF Handler'],
            ['ZCL_AFC_NOTIFICATION', 'Invio notifiche email (non ancora implementato)', '\u2014'],
        ])

    # Dettaglio classi
    add_para(doc, None, bold_prefix="ZCL_AFC_STEP \u2014 Ciclo di vita step:")
    add_table(doc,
        ['Metodo', 'Descrizione'],
        [
            ['PRE_ACTIVITIES', 'Esegue FM pre-check; verifica RFC destination prima della chiamata'],
            ['POST_ACTIVITIES', 'CASE su Z_STEP_STATUS_MODE: FM = chiama FM, QRY = esegue ZCL_AFC_QUERY'],
            ['VALIDATE_EXECUTION_MONTH', 'Verifica mese: Z_STEP_1_M = true \u2192 sempre valido, altrimenti CASE su mese'],
            ['VALIDATE_PARALLELISM', 'LINE_EXISTS su step IP nello stesso task'],
            ['VALIDATE_PREDECESSOR', 'Verifica stati predecessori (ZAFC_PREDECESSOR o ZID_PRECGRP)'],
            ['SPECIAL_FUNCTION', 'Gestisce codici funzione da Z_ADDITIONAL_PARAM (es. 01:LENTITY-TASKID)'],
            ['CHECK_TIME_OUT', 'Verifica timeout e retry automatico'],
            ['UPDATE_EXEC_ENDTIME', 'Scrive data/ora fine in ZAFC_STEP (ZDATA_F, ZORA_F)'],
            ['RESET_STEP', 'Resetta step a stato iniziale'],
        ])

    add_para(doc, None, bold_prefix="ZCL_AFC_STEP_EXECUTOR \u2014 Tipi step supportati:")
    add_table(doc,
        ['Z_STEP_TYPE', 'Metodo', 'Descrizione'],
        [
            ['JOB', 'EXECUTE_JOB', 'Job batch locale via JOB_OPEN/CLOSE'],
            ['FM', 'EXECUTE_FM', 'Function module locale (CALL FUNCTION dinamico)'],
            ['CHAIN', 'EXECUTE_CHAIN', 'BW Process Chain via RSPC_API_CHAIN_START'],
            ['DTP', 'EXECUTE_DTP', 'DTP BW via Z_AFC_START_DTP (CL_RSBK_DTP)'],
            ['PAPM', 'EXECUTE_PRG', 'Report ABAP (SUBMIT VIA JOB)'],
            ['RFC', 'CAN_START_BATCH_REMOTE + remote', 'Esecuzione remota con guard batch'],
        ])

    add_para(doc, None, bold_prefix="ZCL_AFC_DB \u2014 Metodi principali:")
    add_table(doc,
        ['Metodo', 'Descrizione'],
        [
            ['CREATE_TASK', 'Crea task con number range ZID_TRANS; campi: REFERENCEID, ERDAT, ERZET, ZUSER, JOBNAME'],
            ['CREATE_TASK_STEP', 'Genera step da customizing ZAFC_STEP_CUST'],
            ['GET_TASK / GET_TASK_LIST', 'Lettura task con filtri opzionali (transazione, lentity, periodo, task)'],
            ['UPDATE_STATO_STEP', 'Aggiorna stato tecnico/logico + log in ZAFC_LOG'],
            ['UPDATE_STATO_TASK', 'Aggiorna stato logico task + messaggio'],
            ['UPDATE_STATO_TASK_FROM_STEP', 'Ricalcola stato task dagli step (LINE_EXISTS)'],
            ['GET_RUNNING_PARALLEL_STEP', 'Cerca step in IP con filtro LENTITY'],
            ['GET_STEP_PRED_STATUS', 'Legge stati predecessori con filtro LENTITY'],
            ['GET_RFC_DESTINATION', 'Verifica RFC con RFC_VERIFY_DESTINATION + RFCPING'],
            ['RESET_STEP / RESET_TASK', 'Resetta a stato iniziale'],
        ])

    add_heading(doc, 'Function Module', 2)
    add_para(doc, None, bold_prefix="Pre-check FM:")
    add_table(doc,
        ['Function Module', 'Scopo'],
        [
            ['Z_FM_CHECK_TIME', 'Verifica/aggiorna variabili periodo (TVARVC, ZTB_TIME_CFG, ZTB_FILTER_EXPRT, ecc.)'],
            ['Z_FM_UPDATE_ZTB_FILE_ELAB', 'Chiama CHECK_TIME poi aggiorna ZTB_FILE_ELAB (flag elaborazione)'],
            ['Z_FM_CHECK_TIME_RFC', 'Variante RFC di CHECK_TIME per chiamata da sistema remoto'],
            ['Z_FM_CHECK_FPSL_PERIOD', 'Verifica periodo FPSL'],
            ['Z_FM_FI_CHECK_PERIOD', 'Verifica periodo FI'],
        ])
    add_para(doc, None, bold_prefix="Post-check FM:")
    add_table(doc,
        ['Function Module', 'Scopo'],
        [
            ['Z_FM_CHECK_QRY_L3', 'Legge ID_RUN dal job log, verifica esiti in ZTB_QRY_OVERVIEW'],
            ['Z_FM_CHECK_FILE_COTEC', 'Confronta file presenti in ADSO vs AL11 (EPS2_GET_DIRECTORY_LISTING)'],
        ])
    add_para(doc, None, bold_prefix="DTP FM (ZAFC_UTILS):")
    add_table(doc,
        ['Function Module', 'Scopo'],
        [
            ['Z_AFC_START_DTP', 'Avvia DTP via CL_RSBK_DTP (factory \u2192 create_request \u2192 doit)'],
            ['Z_AFC_CHECK_DTP_STAT', 'Verifica stato DTP (CL_RSBK_REQUEST\u21d2GET_USTATE: 2=OK, 3/4=KO)'],
        ])
    add_para(doc, None, bold_prefix="Task/Query FM:")
    add_table(doc,
        ['Function Module', 'Scopo'],
        [
            ['Z_AFC_CREATE_TASK', 'Wrapper RFC per creare task dall\u2019esterno'],
            ['Z_AFC_GET_TASK', 'Wrapper RFC per leggere stato task'],
            ['Z_AFC_QRY_CALLMONTH', 'Mapper query: restituisce %%CALMONTH%% = ZAFC_TASK-ZPERIODO'],
            ['Z_AFC_QRY_VSP', 'Mapper query per verifica file VSP (%%CALMONTH%%, %%ZFLOW_ID%%, %%ADSO%%)'],
        ])

    add_heading(doc, 'Job Scheduler', 2)
    add_para(doc, None, bold_prefix="Pattern di schedulazione job batch:")
    add_bullet(doc, "Naming convention: ZAFC_{entity}_{task}_{step}")
    add_bullet(doc, "Apertura job: CALL FUNCTION \u2018JOB_OPEN\u2019 EXPORTING jobname IMPORTING jobcount")
    add_bullet(doc, "Sottomissione: SUBMIT (program) VIA JOB jobname NUMBER jobcount [USING SELECTION-SET variant] AND RETURN")
    add_bullet(doc, "Avvio immediato: CALL FUNCTION \u2018JOB_CLOSE\u2019 EXPORTING jobname, jobcount, strtimmed = abap_true")
    add_bullet(doc, "Verifica variante: RS_VARIANT_EXISTS prima di SUBMIT")
    add_bullet(doc, "Verifica disponibilit\u00e0 batch remoto: Z_AFC_CAN_START_BATCH (TH_WPINFO + count TBTCO status=\u2018R\u2019)")

    add_heading(doc, 'Gestione Eccezioni', 2)
    add_para(doc, "L\u2019Orchestratore gestisce le eccezioni a diversi livelli:")
    add_para(doc, "Prima dell\u2019esecuzione: RFC_VERIFY_DESTINATION + RFCPING verifica raggiungibilit\u00e0. Se non raggiungibile: stato ON_HOLD con messaggio.", bold_prefix="Errori RFC: ")
    add_para(doc, "JOB_OPEN fallisce: stato KO. Submit fallisce: stato ON_HOLD.", bold_prefix="Errori Job: ")
    add_para(doc, "FUNCTION_EXISTS verifica l\u2019esistenza del FM prima della chiamata (pre/post activities).", bold_prefix="Errori FM: ")
    add_para(doc, "CREATE_TASK: TRY/CATCH cx_root \u2192 RAISE EX_INSERT_TASK. CREATE_TASK_STEP: TRY/CATCH cx_root \u2192 RAISE EX_INSERT_STEP.", bold_prefix="Errori di Insert: ")
    add_para(doc, "CL_RSBK_DTP/CL_RSBK_REQUEST wrapped in TRY/CATCH \u2192 stato KO.", bold_prefix="Errori DTP: ")

    # ============================================================
    # 8. MODELLO DATI
    # ============================================================
    add_heading(doc, 'Modello Dati', 1)

    add_heading(doc, 'Tabelle di Customizing', 2)
    add_para(doc, "Manutenzione: table maintenance generator (SM30/SM31), punto di ingresso ZAFC_PAR (SIMGH).")
    add_table(doc,
        ['Tabella', 'Descrizione', 'Chiave'],
        [
            ['ZAFC_STEP_CUST', 'Customizing step (tipo, FM, pre/post check, flags)', 'ZLENTITY + ZID_TASK + ZID_STEP'],
            ['ZAFC_PREDECESSOR', 'Dipendenze tra step', 'ZLENTITY + ZID_TASK + ZID_STEP + ZID_PRED'],
            ['ZAFC_CONN', 'Mapping step \u2192 RFC destination', 'ZID_STEP + ZID_SYSTEM'],
            ['ZAFC_LENTITY', 'Mapping CompanyCode \u2192 ZLENTITY', 'ZLENTITY'],
            ['ZAFC_SRV_JOBDEF', 'Job definitions per API AFC', 'NAME'],
            ['ZAFC_SRV_PARAM', 'Parametri per job definitions', 'JOBNAME + NAME'],
            ['ZAFC_QUERY_DEF', 'Definizione query SQL di controllo', 'ZQUERY_ID'],
        ])

    add_heading(doc, 'Tabelle Runtime', 2)
    add_table(doc,
        ['Tabella', 'Descrizione', 'Chiave'],
        [
            ['ZAFC_TASK', 'Task in esecuzione (stato, periodo, lentity, user, message)', 'ZID_TRANSAZIONE + ZLENTITY + ZID_TASK'],
            ['ZAFC_STEP', 'Step in esecuzione (stato tecnico/logico, dati job, timestamp)', 'ZID_TRANSAZIONE + ZLENTITY + ZID_STEP'],
        ])
    add_para(doc, "Campi ZAFC_TASK: ZID_TRANSAZIONE, ZLENTITY, ZPERIODO, ZID_TASK, ZSTATO_LOGICO, REFERENCEID, ERDAT, ERZET, ZUSER, JOBNAME, MESSAGE, LOGHANDLE, TIMSTMP.")
    add_para(doc, "Campi ZAFC_STEP: ZID_TRANSAZIONE, ZLENTITY, ZID_TASK, ZID_STEP, ZSTATO_TECNICO, ZSTATO_LOGICO, ZJOBNAME, ZJOBCOUNT, ZCHAIN_LOGID, ZDATA, ZORA, ZDATA_F, ZORA_F.")

    add_heading(doc, 'Tabelle di Logging', 2)
    add_table(doc,
        ['Tabella', 'Descrizione', 'Chiave'],
        [
            ['ZAFC_LOG', 'Log completo transizioni di stato', 'ZID_LOG (auto-increment)'],
        ])
    add_para(doc, "Campi: ZID_LOG, ZID_TRANSAZIONE, ZLENTITY, ZID_TASK, ZID_STEP, ZSTATO_TECNICO, ZSTATO_LOGICO, MESSAGE, ZJOBNAME, ZCHAIN_LOGID, ZORA, ZDATA.")
    add_para(doc, "Relazione: ZAFC_STEP 1:N ZAFC_LOG. Scopo: storico completo di ogni transizione di stato con timestamp e messaggio.")

    add_heading(doc, 'Tabelle di Audit', 2)
    add_para(doc, "L\u2019audit trail \u00e8 implementato nella stessa tabella ZAFC_LOG. Ogni cambio di stato (automatico o manuale dalla Dashboard) genera un record di log con: timestamp, stati precedente/nuovo, messaggio operativo, riferimento job/chain.")

    add_heading(doc, 'Tabelle Query e Risultati', 2)
    add_table(doc,
        ['Tabella', 'Descrizione', 'Chiave'],
        [
            ['ZAFC_QUERY_DEF', 'Definizione query SQL (script, provider, func_map)', 'ZQUERY_ID'],
            ['ZAFC_QUERYRESULT', 'Esiti esecuzioni query (esito, messaggio)', 'ZID_RUN + ZQUERY_ID'],
            ['ZAFC_QUERY_ESITI', 'Dettaglio righe KO (fino a 10 colonne)', 'ZID_RUN + ZID_RECORD'],
        ])

    # ============================================================
    # 9. INVENTARIO OGGETTI TECNICI
    # ============================================================
    add_heading(doc, 'Inventario Oggetti Tecnici', 1)

    add_heading(doc, 'Report', 2)
    add_table(doc,
        ['Nome', 'Descrizione'],
        [
            ['ZAFC_TASK_RUNNER', 'Report di avvio Task Runner'],
            ['ZAFC_TASK_CHECKER', 'Report di avvio Task Checker'],
            ['ZAFC_INSERT_TASK', 'Entry point per creazione task (RFC)'],
            ['ZAFC_DASHBOARD', 'Dashboard ALV di monitoraggio'],
            ['ZAFC_PAR', 'Entry point SIMGH per customizing'],
        ])

    add_heading(doc, 'Classi', 2)
    add_table(doc,
        ['Nome', 'Descrizione'],
        [
            ['ZCL_AFC_TASK_RUNNER', 'Orchestrazione esecuzione task'],
            ['ZCL_AFC_TASK_CHECKER', 'Monitoraggio stato step in esecuzione'],
            ['ZCL_AFC_STEP', 'Ciclo di vita singolo step'],
            ['ZCL_AFC_STEP_EXECUTOR', 'Esecuzione effettiva step sul sistema target'],
            ['ZCL_AFC_DB', 'Data Access Layer centralizzato'],
            ['ZCL_AFC_QUERY', 'Esecuzione query SQL di post-check via ADBC'],
            ['ZCL_AFC_REST_API_HANDLER', 'Servizio REST per integrazione AFC (Daemon)'],
            ['ZCL_AFC_NOTIFICATION', 'Invio notifiche email (prevista, non implementata)'],
        ])

    add_heading(doc, 'Function Module', 2)
    add_table(doc,
        ['Nome', 'Gruppo Funzione', 'Descrizione'],
        [
            ['Z_AFC_CREATE_TASK', 'ZAFC_UTILS', 'Wrapper RFC creazione task'],
            ['Z_AFC_GET_TASK', 'ZAFC_UTILS', 'Wrapper RFC lettura stato task'],
            ['Z_AFC_START_DTP', 'ZAFC_UTILS', 'Avvio DTP via CL_RSBK_DTP'],
            ['Z_AFC_CHECK_DTP_STAT', 'ZAFC_UTILS', 'Verifica stato DTP'],
            ['Z_AFC_QRY_CALLMONTH', 'ZAFC_UTILS', 'Mapper query: %%CALMONTH%%'],
            ['Z_AFC_QRY_VSP', 'ZAFC_UTILS', 'Mapper query per file VSP'],
            ['Z_FM_CHECK_TIME', 'ZAFC_FM', 'Pre-check: aggiorna variabili periodo'],
            ['Z_FM_UPDATE_ZTB_FILE_ELAB', 'ZAFC_FM', 'Pre-check: aggiorna flag file elaborazione'],
            ['Z_FM_CHECK_TIME_RFC', 'ZAFC_FM', 'Variante RFC di CHECK_TIME'],
            ['Z_FM_CHECK_QRY_L3', 'ZAFC_FM', 'Post-check: verifica esiti query L3'],
            ['Z_FM_CHECK_FILE_COTEC', 'ZAFC_FM', 'Post-check: confronto file ADSO vs AL11'],
            ['Z_FM_CHECK_FPSL_PERIOD', 'ZAFC_FM', 'Pre-check: verifica periodo FPSL'],
            ['Z_FM_FI_CHECK_PERIOD', 'ZAFC_FM', 'Pre-check: verifica periodo FI'],
        ])

    add_heading(doc, 'Tabelle', 2)
    add_table(doc,
        ['Nome', 'Tipo', 'Descrizione'],
        [
            ['ZAFC_TASK', 'Runtime', 'Task in esecuzione'],
            ['ZAFC_STEP', 'Runtime', 'Step in esecuzione'],
            ['ZAFC_LOG', 'Logging', 'Log transizioni di stato'],
            ['ZAFC_STEP_CUST', 'Customizing', 'Configurazione step'],
            ['ZAFC_PREDECESSOR', 'Customizing', 'Dipendenze tra step'],
            ['ZAFC_CONN', 'Customizing', 'Mapping step \u2192 RFC destination'],
            ['ZAFC_LENTITY', 'Customizing', 'Mapping CompanyCode \u2192 ZLENTITY'],
            ['ZAFC_SRV_JOBDEF', 'Customizing', 'Job definitions API AFC'],
            ['ZAFC_SRV_PARAM', 'Customizing', 'Parametri job definitions'],
            ['ZAFC_QUERY_DEF', 'Customizing', 'Definizione query SQL'],
            ['ZAFC_QUERYRESULT', 'Runtime', 'Esiti esecuzioni query'],
            ['ZAFC_QUERY_ESITI', 'Runtime', 'Dettaglio righe KO'],
        ])

    add_heading(doc, 'Domini e Data Element', 2)
    add_table(doc,
        ['Dominio', 'Tipo', 'Descrizione'],
        [
            ['ZAFC_D_STATO_TEC', 'CHAR 1', 'Stato tecnico (0\u20135)'],
            ['ZAFC_D_STATO_LOG', 'CHAR 1', 'Stato logico (0\u20135)'],
            ['ZAFC_D_STEP_TYPE', 'CHAR 5', 'Tipo step (JOB, FM, CHAIN, DTP, PAPM, RFC)'],
        ])

    # ============================================================
    # 10. LOGGING
    # ============================================================
    add_heading(doc, 'Logging', 1)
    add_para(doc, "L\u2019Orchestratore implementa un sistema di logging completo basato sulla tabella ZAFC_LOG.")
    add_para(doc, None, bold_prefix="Principi:")
    add_bullet(doc, "Ogni transizione di stato genera un record di log;")
    add_bullet(doc, "Il log \u00e8 immutabile (solo INSERT, mai UPDATE/DELETE);")
    add_bullet(doc, "L\u2019ID \u00e8 auto-incrementale (SELECT MAX(ZID_LOG) + 1);")
    add_bullet(doc, "Timestamp preciso: data (sy-datum) + ora (sy-uzeit);")
    add_bullet(doc, "Messaggio: testo libero con dettaglio errore o operazione.")
    add_para(doc, None, bold_prefix="Punti di logging:")
    add_bullet(doc, "CREATE_TASK_STEP: log iniziale per ogni step creato;")
    add_bullet(doc, "UPDATE_STEP: ogni aggiornamento completo dello step;")
    add_bullet(doc, "UPDATE_STATO_STEP: ogni cambio di stato tecnico/logico;")
    add_bullet(doc, "Dashboard: modifica manuale degli stati.")
    add_para(doc, None, bold_prefix="Consultazione:")
    add_bullet(doc, "Dashboard: hotspot click sulla colonna LOG apre popup con tutti i log dello step;")
    add_bullet(doc, "Filtro: per transazione + task + step;")
    add_bullet(doc, "Ordinamento: cronologico (ZID_LOG crescente).")

    # ============================================================
    # 11. ASSUNZIONI ARCHITETTURALI
    # ============================================================
    add_heading(doc, 'Assunzioni Architetturali', 1)
    add_para(doc, "Le seguenti assunzioni architetturali sono state adottate nella progettazione della soluzione:")
    assumptions = [
        "Task Runner e Task Checker sono schedulati come job batch periodici. La frequenza di schedulazione determina la granularit\u00e0 temporale dell\u2019orchestrazione.",
        "Le RFC destination devono essere pre-configurate in SM59 e censite nella tabella ZAFC_CONN. La verifica di raggiungibilit\u00e0 avviene tramite RFC_VERIFY_DESTINATION + RFCPING.",
        "Il metodo CAN_START_BATCH verifica che i BTC work process attivi non superino l\u201980% del totale disponibile prima di sottomettere un job su un sistema remoto.",
        "Il Log ID (ZAFC_LOG-ZID_LOG) \u00e8 generato via SELECT MAX + 1. In ambienti ad alto concurrency potrebbe essere necessario un number range dedicato.",
        "La comunicazione con il sistema Event Source avviene via RFC asincrona o REST API. In caso di indisponibilit\u00e0, l\u2019evento resta nel sistema sorgente e viene ritentato.",
        "Le tabelle di customizing sono gestite tramite table maintenance generator (SM30/SM31), punto di ingresso ZAFC_PAR (SIMGH). Non \u00e8 necessario alcuno sviluppo per aggiungere nuovi processi.",
        "La classe ZCL_AFC_NOTIFICATION \u00e8 prevista per l\u2019invio di notifiche email ma non ancora implementata.",
        "Il servizio ICF per ZCL_AFC_REST_API_HANDLER deve essere attivato in SICF sul sistema BW/4HANA prima dell\u2019uso in produzione. Il path ICF deve corrispondere a quello configurato in AFC.",
        "Il number range ZID_TRANS (oggetto ZID_TRANS, intervallo 01) deve essere configurato tramite SNRO prima della prima esecuzione.",
        "CHECK_TWINS \u00e8 attualmente uno stub: la logica di blocco per task gemelli \u00e8 commentata e deve essere finalizzata prima dell\u2019uso in produzione.",
    ]
    for i, a in enumerate(assumptions, 1):
        add_para(doc, a, bold_prefix=f"Architectural Assumption {i}: ")

    # ============================================================
    # 12. ALLEGATI
    # ============================================================
    add_heading(doc, 'Allegati', 1)
    add_para(doc, "Di seguito i diagrammi tecnici dell\u2019Architettura Orchestratore.")
    add_para(doc, "Diagramma a 5 layer: Entry Points (RFC, REST/AFC), Business Logic, Data Access Layer, Database e Sistemi Remoti.", bold_prefix="Figura 1 \u2014 Architettura Tecnica Completa: ")
    add_para(doc, "Flusso completo dall\u2019evento ricevuto al completamento, con decisioni, percorsi errore e retry.", bold_prefix="Figura 2 \u2014 Flusso End-to-End: ")
    add_para(doc, "Macchina a stati tecnici e logici con transizioni, condizioni e percorsi di recovery.", bold_prefix="Figura 3 \u2014 Diagramma Stati: ")
    add_para(doc, "Sequenza POST /Job: AFC \u2192 ZCL_AFC_REST_API_HANDLER \u2192 /UI2/CL_JSON \u2192 ZCL_AFC_DB\u21d2CREATE_TASK \u2192 ZAFC_TASK.", bold_prefix="Figura 4 \u2014 AFC Integration: ")

    # ============================================================
    # 13. OPEN POINT
    # ============================================================
    add_heading(doc, 'Open Point', 1)

    # SAVE
    doc.save(OUTPUT)
    print(f"Documento generato: {OUTPUT}")

if __name__ == '__main__':
    main()
