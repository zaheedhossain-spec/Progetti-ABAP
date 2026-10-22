from docx import Document
from docx.shared import Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT

doc = Document()

style = doc.styles['Normal']
font = style.font
font.name = 'Calibri'
font.size = Pt(11)

# ============================================================
# TITOLO
# ============================================================
doc.add_heading('Documento Tecnico di Architettura', level=0)
doc.add_heading('Orchestratore SAP AFC', level=1)

p = doc.add_paragraph()
p.add_run('Progetto: ').bold = True
p.add_run('Intesa Sanpaolo - Orchestratore Chiusure Contabili')
p = doc.add_paragraph()
p.add_run('Data: ').bold = True
p.add_run('Agosto 2026')
p = doc.add_paragraph()
p.add_run('Versione: ').bold = True
p.add_run('1.0')

doc.add_page_break()

# ============================================================
# 1. INTRODUZIONE
# ============================================================
doc.add_heading('1. Introduzione', level=1)

doc.add_paragraph(
    "Il presente documento descrive l'architettura tecnica dell'Orchestratore SAP, "
    "una soluzione custom sviluppata in ABAP all'interno del Data Hub SAP BW/4HANA "
    "per coordinare l'esecuzione delle procedure tecniche associate alle voci del "
    "calendario di chiusura contabile gestito da SAP AFC (Advanced Financial Closing)."
)
doc.add_paragraph(
    "L'orchestratore consente di automatizzare il lancio sequenziale di procedure "
    "(process chain, programmi ABAP, controlli) sulla filiera SAP (Data Hub, FPSL, S/4HANA) "
    "nel rispetto delle propedeuticita\u0300 definite nel calendario AFC."
)

# ============================================================
# 2. ARCHITETTURA LOGICA
# ============================================================
doc.add_heading('2. Architettura logica dei moduli', level=1)

doc.add_paragraph(
    "L'orchestratore e\u0300 composto dai seguenti moduli, ciascuno implementato come "
    "report ABAP e/o classe ABAP:"
)

table = doc.add_table(rows=6, cols=3)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Modulo'
hdr[1].text = 'Oggetto tecnico'
hdr[2].text = 'Descrizione'

data = [
    ('Daemon', 'ZCL_AFC_TASK (CREATE_TASK via API AFC)', 'Riceve da AFC gli eventi di avvio task e crea le istanze nel DB dell\'orchestratore'),
    ('Task Runner', 'ZAFC_TASK_RUNNER / ZCL_AFC_TASK_RUNNER', 'Esegue gli step tecnici associati ai task AFC, gestendo pre/post activities e aggiornamento stati'),
    ('Task Checker', 'ZAFC_TASK_CHECKER / ZCL_AFC_TASK_CHECKER', 'Monitora lo stato tecnico degli step in esecuzione (job, chain, PAPM)'),
    ('Log Manager', 'ZCL_AFC_DB (metodo LOG)', 'Persiste i log di ogni cambio stato nella tabella ZAFC_LOG'),
    ('Status Dashboard', 'ZAFC_DASHBOARD', 'ALV interattiva per monitoraggio e intervento operativo da parte del team AMS'),
]
for i, (mod, obj, desc) in enumerate(data, 1):
    row = table.rows[i].cells
    row[0].text = mod
    row[1].text = obj
    row[2].text = desc

# ============================================================
# 3. MODELLO DATI
# ============================================================
doc.add_heading('3. Modello dati', level=1)

doc.add_paragraph('Le tabelle custom principali sono:')

table = doc.add_table(rows=7, cols=3)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Tabella'
hdr[1].text = 'Tipo'
hdr[2].text = 'Descrizione'

tables_data = [
    ('ZAFC_TASK', 'Transazionale', 'Testata dei task AFC in esecuzione (ID transazione, task, entity, periodo, stati)'),
    ('ZAFC_STEP', 'Transazionale', 'Dettaglio step per task (stato tecnico/logico, jobname, jobcount, chain logid, timestamp)'),
    ('ZAFC_LOG', 'Log', 'Storico di ogni cambio stato con timestamp e messaggio'),
    ('ZAFC_STEP_CUST', 'Customizing', 'Configurazione step: tipo, nome, variante, sistema target, pre/post check, timeout, parallelismo, frequenza'),
    ('ZAFC_PREDECESSOR', 'Customizing', 'Definizione dei gruppi di step predecessori'),
    ('ZAFC_CONN', 'Customizing', 'Mapping sistema target -> destinazione RFC'),
]
for i, (tab, tipo, desc) in enumerate(tables_data, 1):
    row = table.rows[i].cells
    row[0].text = tab
    row[1].text = tipo
    row[2].text = desc

# ============================================================
# 4. STATI
# ============================================================
doc.add_heading('4. Gestione degli stati', level=1)

doc.add_heading('4.1 Stato Tecnico', level=2)
doc.add_paragraph(
    "Esprime il corretto completamento del job che esegue lo step tecnico, "
    "rappresentandone l'esito dal punto di vista esecutivo."
)
table = doc.add_table(rows=7, cols=3)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Valore'
hdr[1].text = 'Costante'
hdr[2].text = 'Significato'
stati_tec = [
    ('0', 'CV_TEC_NEW', 'New - step non ancora avviato'),
    ('1', 'CV_TEC_READY', 'Ready - pre-activities superate, pronto per submit'),
    ('2', 'CV_TEC_IP', 'In Progress - job/chain in esecuzione'),
    ('3', 'CV_TEC_OK', 'Technical OK - esecuzione completata correttamente'),
    ('4', 'CV_TEC_KO', 'Technical KO - esecuzione terminata con errore'),
    ('5', 'CV_TEC_ONHOLD', 'On Hold - sospeso in attesa di intervento'),
]
for i, (val, const, sig) in enumerate(stati_tec, 1):
    row = table.rows[i].cells
    row[0].text = val
    row[1].text = const
    row[2].text = sig

doc.add_heading('4.2 Stato Logico', level=2)
doc.add_paragraph(
    "Esprime il raggiungimento dell'obiettivo dello step tecnico, "
    "rappresentandone l'avanzamento e l'esito nel processo applicativo."
)
table = doc.add_table(rows=7, cols=3)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Valore'
hdr[1].text = 'Costante'
hdr[2].text = 'Significato'
stati_log = [
    ('0', 'CV_LOG_NEW', 'New - non elaborato'),
    ('1', 'CV_LOG_WIP', 'Work in Progress - in elaborazione'),
    ('2', 'CV_LOG_COMPLETED', 'Completed - completato con successo'),
    ('3', 'CV_LOG_COMP_WRG', 'Completed with Warnings'),
    ('4', 'CV_LOG_COMP_ERR', 'Completed with Error - errore di business'),
    ('5', 'CV_LOG_ONHOLD', 'On Hold - in attesa di intervento AMS'),
]
for i, (val, const, sig) in enumerate(stati_log, 1):
    row = table.rows[i].cells
    row[0].text = val
    row[1].text = const
    row[2].text = sig

# ============================================================
# 5. TASK RUNNER
# ============================================================
doc.add_heading('5. Task Runner - Dettaglio tecnico', level=1)

doc.add_heading('5.1 Report ZAFC_TASK_RUNNER', level=2)
doc.add_paragraph(
    "Il report ZAFC_TASK_RUNNER e\u0300 il punto di ingresso del modulo di esecuzione. "
    "Viene schedulato periodicamente come job batch e richiama il metodo statico "
    "ZCL_AFC_TASK_RUNNER=>EXECUTE( )."
)

doc.add_heading('5.2 Classe ZCL_AFC_TASK_RUNNER', level=2)

doc.add_paragraph('Metodi principali:')

table = doc.add_table(rows=5, cols=2)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Metodo'
hdr[1].text = 'Descrizione'
methods = [
    ('CLASS_CONSTRUCTOR', 'Carica i task aperti (stato logico NEW o WIP) con i relativi step ordinati per ID'),
    ('EXECUTE', 'Cicla sui task, esegue initial_check + submit per ogni step pronto, esegue final_check per quelli in stato tecnico OK, gestisce errori bloccanti e aggiorna stato task'),
    ('GET_NEXT_STEP', 'Restituisce il primo step non ancora avviato/completato, rispettando la sequenza'),
    ('CHECK_ON_HOLD_TASK', 'Verifica se uno step in errore di tipo B deve bloccare l\'intero task'),
]
for i, (m, d) in enumerate(methods, 1):
    row = table.rows[i].cells
    row[0].text = m
    row[1].text = d

doc.add_heading('5.3 Ciclo di vita dello step (ZCL_AFC_STEP)', level=2)

doc.add_paragraph('Il ciclo di elaborazione di ogni step segue questa sequenza:')

steps_list = [
    '1. VALIDATE_PREREQUISITES: verifica parallelismo, mese di esecuzione, predecessori',
    '2. PRE_ACTIVITIES: esecuzione della function module di pre-check configurata a customizing',
    '3. SUBMIT: avvio dello step tramite ZCL_AFC_STEP_EXECUTOR (job batch, FM o process chain)',
    '4. CHECK_JOB_LOG: verifica del log del job per individuare messaggi di errore',
    '5. POST_ACTIVITIES: esecuzione della function module di post-check configurata a customizing',
    '6. RETRY_ON_FAILURE: se configurato il flag z_f_step_recyc, gestisce il riciclo con timeout',
]
for s in steps_list:
    doc.add_paragraph(s, style='List Number')

doc.add_heading('5.4 Step Executor (ZCL_AFC_STEP_EXECUTOR)', level=2)
doc.add_paragraph(
    "La classe ZCL_AFC_STEP_EXECUTOR e\u0300 responsabile dell'avvio effettivo dello step "
    "sul sistema target. Supporta tre tipologie:"
)

table = doc.add_table(rows=4, cols=3)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Tipo'
hdr[1].text = 'Locale'
hdr[2].text = 'Remoto (RFC)'
tipo_data = [
    ('PRG', 'JOB_OPEN + SUBMIT + JOB_CLOSE (avvio immediato)', 'Z_AFC_SUBMIT_JOB via RFC'),
    ('FM', 'CALL FUNCTION dinamica', 'Non supportato'),
    ('CHAIN', 'RSPC_API_CHAIN_START', 'RSPC_API_CHAIN_START DESTINATION'),
]
for i, (t, loc, rem) in enumerate(tipo_data, 1):
    row = table.rows[i].cells
    row[0].text = t
    row[1].text = loc
    row[2].text = rem

doc.add_paragraph(
    "Il metodo CAN_START_BATCH verifica che i work process batch non siano saturi "
    "(soglia configurabile, default 80%) prima di avviare un nuovo job."
)

# ============================================================
# 6. TASK CHECKER
# ============================================================
doc.add_heading('6. Task Checker - Dettaglio tecnico', level=1)

doc.add_heading('6.1 Report ZAFC_TASK_CHECKER', level=2)
doc.add_paragraph(
    "Il report ZAFC_TASK_CHECKER viene schedulato periodicamente come job batch. "
    "Richiama il metodo statico ZCL_AFC_TASK_CHECKER=>EXECUTE( )."
)

doc.add_heading('6.2 Classe ZCL_AFC_TASK_CHECKER', level=2)
doc.add_paragraph('Metodi principali:')

table = doc.add_table(rows=7, cols=2)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Metodo'
hdr[1].text = 'Descrizione'
methods_checker = [
    ('CLASS_CONSTRUCTOR', 'Carica i task in stato logico WIP con i relativi step'),
    ('EXECUTE', 'Per ogni task individua lo step in esecuzione (stato tecnico IP) e ne verifica lo stato'),
    ('CHECK_STATUS', 'Recupera la destinazione RFC e smista il controllo per tipo step (PRG/CHAIN/PAPM)'),
    ('CHECK_JOB_STATUS', 'Verifica stato job batch via Z_AFC_CHECK_JOB_STAT (locale o RFC)'),
    ('CHECK_CHAIN_STATUS', 'Verifica stato process chain via Z_AFC_CHECK_CHAIN_STAT (locale o RFC)'),
    ('CHECK_PAPM_STATUS', 'Verifica stato job PAPM via Z_AFC_CHECK_PAPM_RUN_STAT'),
]
for i, (m, d) in enumerate(methods_checker, 1):
    row = table.rows[i].cells
    row[0].text = m
    row[1].text = d

# ============================================================
# 7. LOG MANAGER
# ============================================================
doc.add_heading('7. Log Manager', level=1)
doc.add_paragraph(
    "Il Log Manager e\u0300 implementato nel metodo ZCL_AFC_DB=>LOG. "
    "Ad ogni cambio di stato di uno step viene registrato un record nella tabella ZAFC_LOG "
    "contenente:"
)
items = [
    'ID transazione, ID task, ID step, legal entity',
    'Stato tecnico e stato logico al momento della registrazione',
    'Timestamp (data e ora)',
    'Messaggio di log (errore, warning o informativo)',
]
for item in items:
    doc.add_paragraph(item, style='List Bullet')

doc.add_paragraph(
    "I log sono finalizzati ad auditing, troubleshooting e analisi storica delle esecuzioni."
)

# ============================================================
# 8. DASHBOARD
# ============================================================
doc.add_heading('8. Status Dashboard', level=1)
doc.add_paragraph(
    "Il report ZAFC_DASHBOARD implementa un'interfaccia ALV che consente al team AMS di:"
)
items_dash = [
    'Visualizzare lo stato di avanzamento dei task e degli step',
    'Verificare il dettaglio degli errori (messaggio di log)',
    'Modificare manualmente stato tecnico e stato logico degli step in errore o on-hold',
    'Riattivare l\'esecuzione di step bloccati',
]
for item in items_dash:
    doc.add_paragraph(item, style='List Bullet')

doc.add_paragraph(
    "I dati vengono recuperati tramite una JOIN tra ZAFC_TASK e ZAFC_STEP "
    "e visualizzati in una griglia ALV con possibilita\u0300 di filtro e ordinamento."
)

# ============================================================
# 9. CUSTOMIZING
# ============================================================
doc.add_heading('9. Customizing', level=1)
doc.add_paragraph(
    "La configurazione dell'orchestratore e\u0300 centralizzata nella tabella ZAFC_STEP_CUST. "
    "I campi principali sono:"
)

table = doc.add_table(rows=14, cols=2)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Campo'
hdr[1].text = 'Descrizione'
cust_fields = [
    ('ZLENTITY', 'Legal entity (societa\u0300)'),
    ('ZID_TASK', 'ID del task AFC'),
    ('ZID_STEP', 'ID dello step tecnico'),
    ('ZID_SYSTEM', 'Sistema target (DH, FPSL, S4)'),
    ('Z_STEP_TYPE', 'Tipologia: PRG, CHAIN, PAPM'),
    ('Z_STEP_NAME', 'Nome del programma/chain/FM da eseguire'),
    ('Z_STEP_VARIANT', 'Variante di selezione'),
    ('Z_STEP_PRE_CHECK', 'FM di pre-activities'),
    ('Z_STEP_POST_CHECK', 'FM di post-activities'),
    ('Z_STEP_PARAL_LV', 'Livello massimo di parallelismo'),
    ('Z_STEP_TIMEOUT', 'Timeout in ore'),
    ('Z_F_STEP_RECYC', 'Flag riciclo in caso di errore logico'),
    ('Z_F_ERROR_TYPE', 'Tipo errore: T (tecnico) o B (business/bloccante)'),
]
for i, (campo, desc) in enumerate(cust_fields, 1):
    row = table.rows[i].cells
    row[0].text = campo
    row[1].text = desc

# ============================================================
# 10. FLUSSO COMUNICAZIONE RFC
# ============================================================
doc.add_heading('10. Comunicazione RFC con sistemi target', level=1)
doc.add_paragraph(
    "L'orchestratore comunica con i sistemi della filiera SAP tramite destinazioni RFC "
    "configurate nella tabella ZAFC_CONN. Prima di ogni chiamata RFC viene verificata "
    "la raggiungibilita\u0300 della destinazione tramite RFC_VERIFY_DESTINATION."
)
doc.add_paragraph('Function module remote utilizzate:')
table = doc.add_table(rows=5, cols=2)
table.style = 'Light Grid Accent 1'
hdr = table.rows[0].cells
hdr[0].text = 'Function Module'
hdr[1].text = 'Scopo'
fm_data = [
    ('Z_AFC_SUBMIT_JOB', 'Sottomissione job batch su sistema remoto'),
    ('Z_AFC_CHECK_JOB_STAT', 'Verifica stato job batch'),
    ('Z_AFC_CHECK_CHAIN_STAT', 'Verifica stato process chain'),
    ('Z_AFC_CHECK_PAPM_RUN_STAT', 'Verifica stato esecuzione PAPM'),
]
for i, (fm, scopo) in enumerate(fm_data, 1):
    row = table.rows[i].cells
    row[0].text = fm
    row[1].text = scopo

# ============================================================
# 11. DIAGRAMMA DI SEQUENZA
# ============================================================
doc.add_heading('11. Flusso di esecuzione principale', level=1)
doc.add_paragraph(
    "Di seguito il flusso logico di una singola iterazione del Task Runner:"
)

steps_flow = [
    '1. Il CLASS_CONSTRUCTOR carica tutti i task con stato logico NEW o WIP dalla tabella ZAFC_TASK',
    '2. Per ogni task, carica gli step dalla tabella ZAFC_STEP ordinati per ZID_STEP',
    '3. Per ogni step in stato tecnico NEW o READY:',
    '   a. VALIDATE_PREREQUISITES: verifica parallelismo, mese, predecessori',
    '   b. PRE_ACTIVITIES: esegue la FM di pre-check',
    '   c. SUBMIT: avvia lo step tramite Step Executor',
    '4. Per ogni step in stato tecnico OK (completato tecnicamente):',
    '   a. CHECK_JOB_LOG: verifica il log del job',
    '   b. POST_ACTIVITIES: esegue la FM di post-check',
    '   c. RETRY_ON_FAILURE: gestisce eventuale riciclo',
    '5. Se tutti gli step sono completati, aggiorna il task a COMPLETED',
    '6. Se presente un errore bloccante (tipo B), pone il task in ON HOLD',
]
for s in steps_flow:
    doc.add_paragraph(s)

# ============================================================
# SALVATAGGIO
# ============================================================
output_path = r'C:\Users\zhossain012\Desktop\Orchestratore_AFC_Documento_Tecnico.docx'
doc.save(output_path)
print(f"FATTO! Documento tecnico salvato in: {output_path}")
