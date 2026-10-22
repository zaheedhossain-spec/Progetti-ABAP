from docx import Document
from docx.shared import Pt, Cm, RGBColor, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
import copy

doc = Document()

# Page margins
section = doc.sections[0]
section.page_width  = Cm(21)
section.page_height = Cm(29.7)
section.left_margin   = Cm(2.5)
section.right_margin  = Cm(2.5)
section.top_margin    = Cm(2)
section.bottom_margin = Cm(2)

def set_font(run, size=10, bold=False, italic=False, color=None):
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.italic = italic
    run.font.name = 'Arial'
    if color:
        run.font.color.rgb = RGBColor(*color)

def add_paragraph(doc, text='', size=10, bold=False, align=WD_ALIGN_PARAGRAPH.LEFT, space_before=0, space_after=4):
    p = doc.add_paragraph()
    p.alignment = align
    p.paragraph_format.space_before = Pt(space_before)
    p.paragraph_format.space_after  = Pt(space_after)
    if text:
        run = p.add_run(text)
        set_font(run, size, bold)
    return p

def add_field_line(doc, label, value, size=10):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(1)
    p.paragraph_format.space_after  = Pt(1)
    r1 = p.add_run(label)
    set_font(r1, size, bold=True)
    r2 = p.add_run(value)
    set_font(r2, size, bold=False)
    return p

def set_cell_border(cell, **kwargs):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    tcBorders = OxmlElement('w:tcBorders')
    for edge in ('top','left','bottom','right','insideH','insideV'):
        if edge in kwargs:
            tag = OxmlElement(f'w:{edge}')
            tag.set(qn('w:val'), kwargs[edge].get('val','single'))
            tag.set(qn('w:sz'), str(kwargs[edge].get('sz', 4)))
            tag.set(qn('w:space'), '0')
            tag.set(qn('w:color'), kwargs[edge].get('color','000000'))
            tcBorders.append(tag)
    tcPr.append(tcBorders)

def shade_cell(cell, fill):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), fill)
    tcPr.append(shd)

# ─────────────────────────────────────────────
# INTESTAZIONE
# ─────────────────────────────────────────────
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run('Università Ca\' Foscari Venezia')
set_font(r, 11, bold=True)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run('Dorsoduro 3246, 30123 Venezia  |  P.IVA 00816350276 - CF 80007720271  |  www.unive.it')
set_font(r, 8)

doc.add_paragraph()

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run('SCHEMA TIPO MODULO PER RICONOSCIMENTO ATTIVITÀ SOSTITUTIVE DI TIROCINIO')
set_font(r, 10, bold=True)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run('ATTIVITÀ SOSTITUTIVA DI TIROCINIO')
set_font(r, 14, bold=True)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run('(art. 46 del D.P.R. 28 dicembre 2000, n. 445)')
set_font(r, 10)

doc.add_paragraph()

# ─────────────────────────────────────────────
# DATI PERSONALI
# ─────────────────────────────────────────────
add_field_line(doc, 'Il/La sottoscritto/a (cognome/nome): ', 'HOSSAIN ZAHEED')
add_field_line(doc, 'Matricola: ', '882175')
add_field_line(doc, 'Corso di Laurea / Laurea Magistrale in: ', 'TECNOLOGIE E SCIENZE DELL\'INFORMAZIONE')
add_field_line(doc, 'Nato/a a: ', 'DHAKA (Bangladesh)  (Prov./Stato: —)  il 14/03/2000')
add_field_line(doc, 'Residente nel Comune di: ', 'TREVISO  (Prov. TV)')
add_field_line(doc, 'In via: ', 'Via Pomponio Amalteo, 3     tel. 3516220507')
add_field_line(doc, 'e-mail: ', 'zaheedhoss@gmail.com     codice fiscale: HSSZHD00C14Z249H')

doc.add_paragraph()

# ─────────────────────────────────────────────
# DICHIARA
# ─────────────────────────────────────────────
p = add_paragraph(doc, 'DICHIARA', size=11, bold=True, align=WD_ALIGN_PARAGRAPH.CENTER)

add_paragraph(doc, 'di svolgere/aver svolto/di aver partecipato alla seguente')

add_field_line(doc, 'Iniziativa/Evento/Attività: ', 'Attività lavorativa — consulenza SAP ABAP presso PwC Italy')
add_field_line(doc, 'Sede/i: ', 'PwC Italy, Viale G.G. Felissent, 90 — Treviso')

p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(1)
p.paragraph_format.space_after  = Pt(1)
r = p.add_run('Data: dal ')
set_font(r, 10, bold=True)
r2 = p.add_run('01/07/2026')
set_font(r2, 10)
r3 = p.add_run('  al  ')
set_font(r3, 10, bold=True)
r4 = p.add_run('31/07/2026')
set_font(r4, 10)

p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(1)
p.paragraph_format.space_after  = Pt(6)
r = p.add_run('Dalle ore ')
set_font(r, 10, bold=True)
r2 = p.add_run('09:00')
set_font(r2, 10)
r3 = p.add_run('   alle ore ')
set_font(r3, 10, bold=True)
r4 = p.add_run('18:00')
set_font(r4, 10)

# ─────────────────────────────────────────────
# BOX APPROVAZIONE PREVENTIVA — VUOTO
# ─────────────────────────────────────────────
p = doc.add_paragraph()
r = p.add_run('Box approvazione preventiva')
set_font(r, 10, bold=True)
r2 = p.add_run(' (da compilare solo se l\'esperienza proposta non è stata già validata dal Collegio o da altri organi di Ateneo)')
set_font(r2, 9, italic=True)

tbl = doc.add_table(rows=7, cols=1)
tbl.style = 'Table Grid'
tbl.alignment = WD_TABLE_ALIGNMENT.LEFT
w = tbl.columns[0].width
for i, row in enumerate(tbl.rows):
    cell = row.cells[0]
    cell.width = Cm(16)
    if i == 0:
        cell.paragraphs[0].text = 'Breve descrizione dell\'attività che si intende svolgere'
        cell.paragraphs[0].runs[0].bold = True
    else:
        p2 = cell.paragraphs[0]
        p2.clear()
        run = p2.add_run(' ')
        run.font.size = Pt(12)

doc.add_paragraph()

# ─────────────────────────────────────────────
# PAGE BREAK → PAGINA 2
# ─────────────────────────────────────────────
p = doc.add_paragraph()
run = p.add_run()
br = OxmlElement('w:br')
br.set(qn('w:type'), 'page')
run._r.append(br)

# ─────────────────────────────────────────────
# BOX VALUTAZIONE E RICONOSCIMENTO CREDITI
# ─────────────────────────────────────────────
p = add_paragraph(doc, 'Box Valutazione e riconoscimento crediti', size=10, bold=True)

tbl2 = doc.add_table(rows=1, cols=1)
tbl2.style = 'Table Grid'
cell = tbl2.cell(0,0)
cell.width = Cm(16)

p_in = cell.add_paragraph()
r = p_in.add_run('• Relatore\n• Referente stage\n• Collegio didattico')
set_font(r, 10, bold=True)

p_in2 = cell.add_paragraph()
r2 = p_in2.add_run('vista la documentazione prodotta:')
set_font(r2, 10)

p_in3 = cell.add_paragraph()
r3 = p_in3.add_run('riconosce ')
set_font(r3, 10, bold=True)
r4 = p_in3.add_run('6')
set_font(r4, 11, bold=True)
r5 = p_in3.add_run(' CFU come attività sostitutiva di tirocinio.')
set_font(r5, 10, bold=True)

p_in4 = cell.add_paragraph()
r6 = p_in4.add_run('data ________________________     firma ________________________')
set_font(r6, 10)

p_in5 = cell.add_paragraph()
r7 = p_in5.add_run('(Prof. Agostino Cortesi — Relatore)')
set_font(r7, 9, italic=True)

doc.add_paragraph()

# ─────────────────────────────────────────────
# REPORTING DELLE ATTIVITÀ
# ─────────────────────────────────────────────
p = add_paragraph(doc, 'REPORTING DELLE ATTIVITÀ', size=12, bold=True, align=WD_ALIGN_PARAGRAPH.CENTER)

activities = [
    'Collaborazione con il team funzionale di Intesa Sanpaolo per la raccolta e '
    'l\'analisi dei requisiti dell\'Orchestratore SAP: piattaforma enterprise per '
    'l\'orchestrazione di processi batch su SAP BW/4HANA con integrazione '
    'SAP Advanced Financial Closing (AFC), con contributo alla definizione '
    'delle specifiche tecniche e funzionali condivise.',

    'Contributo al disegno dell\'architettura tecnica dell\'Orchestratore SAP '
    '(Event Source, Orchestrator Engine, Target Systems) e alla suddivisione '
    'dei moduli di sviluppo all\'interno di un team di 4 sviluppatori: '
    'Event Manager, Daemon REST, Task Runner, Task Checker, Log Manager, Administration Dashboard.',

    'Collaborazione nello sviluppo e nel testing di classi ABAP OO '
    '(ZCL_AFC_STEP, ZCL_AFC_STEP_EXECUTOR, ZCL_AFC_DB) per la gestione '
    'del ciclo di vita degli step e il supporto ai tipi di esecuzione '
    '(Report ABAP, Function Module, DTP BW, Process Chain, PAPM).',

    'Supporto all\'implementazione del layer REST HTTP (ZCL_AFC_REST_API_HANDLER '
    'via ICF) per l\'integrazione con SAP Advanced Financial Closing: '
    'endpoint di creazione task (POST /Job) e consultazione stato, '
    'con partecipazione alle attività di testing e verifica dell\'integrazione.',

    'Partecipazione alla progettazione e alla manutenzione del modello dati custom '
    '(ZAFC_TASK, ZAFC_STEP, ZAFC_STEP_CUST, ZAFC_PREDECESSOR, ZAFC_LOG, ZAFC_QUERY_DEF), '
    'con verifica della consistenza dei dati di configurazione e runtime tramite SM30/SM31.',

    'Collaborazione nell\'implementazione della logica di gestione dipendenze tra step, '
    'parallelismo configurabile (intra-task e cross-task), retry automatico e timeout, '
    'con attività di debugging e syntax check delle soluzioni sviluppate.',

    'Contributo allo sviluppo e al collaudo della Administration Dashboard ALV '
    '(ZAFC_DASHBOARD) per il monitoraggio operativo dei task: visualizzazione stati, '
    'modifica inline e consultazione del log storico delle transizioni.',

    'Partecipazione alla redazione della documentazione tecnica dell\'Orchestratore SAP '
    '(architettura, modello dati, workflow di esecuzione, inventario oggetti ABAP) '
    'e ai meeting periodici di avanzamento progetto con il team e i referenti cliente.',

    '', '', '', '', '', '', '',
]

tbl3 = doc.add_table(rows=len(activities), cols=2)
tbl3.style = 'Table Grid'
tbl3.alignment = WD_TABLE_ALIGNMENT.LEFT

header_written = False
for i, act in enumerate(activities):
    row = tbl3.rows[i]
    c0 = row.cells[0]
    c1 = row.cells[1]
    c0.width = Cm(5)
    c1.width = Cm(11)
    if i == 0:
        p0 = c0.paragraphs[0]
        r0 = p0.add_run('Elencare le attività svolte')
        set_font(r0, 9, bold=True)
    else:
        c0.paragraphs[0].clear()
    p1 = c1.paragraphs[0]
    if act:
        r1 = p1.add_run(act)
        set_font(r1, 9)

doc.add_paragraph()

# ─────────────────────────────────────────────
# PAGE BREAK → PAGINA 3
# ─────────────────────────────────────────────
p = doc.add_paragraph()
run = p.add_run()
br2 = OxmlElement('w:br')
br2.set(qn('w:type'), 'page')
run._r.append(br2)

# ─────────────────────────────────────────────
# TIPO DI COINVOLGIMENTO
# ─────────────────────────────────────────────
tbl4 = doc.add_table(rows=3, cols=3)
tbl4.style = 'Table Grid'

labels = ['Osservo', 'Opero in\ncollaborazione', 'Opero in autonomia']
checks  = ['', 'X', 'X']

header_row = tbl4.rows[0]
header_row.cells[0].paragraphs[0].add_run('Tipo di coinvolgimento:').bold = True
header_row.cells[0].width = Cm(5)
header_row.cells[1].paragraphs[0].add_run('Opzione').bold = True
header_row.cells[2].paragraphs[0].add_run('Selezionato').bold = True

involvement_rows = [
    ('Tipo di coinvolgimento:', 'Osservo', ''),
    ('', 'Opero in collaborazione', 'X'),
    ('', 'Opero in autonomia', 'X'),
]

tbl4b = doc.add_table(rows=3, cols=3)
tbl4b.style = 'Table Grid'
for i, (col0, col1, col2) in enumerate(involvement_rows):
    row = tbl4b.rows[i]
    row.cells[0].width = Cm(5)
    row.cells[1].width = Cm(8)
    row.cells[2].width = Cm(3)
    if col0:
        r0 = row.cells[0].paragraphs[0].add_run(col0)
        set_font(r0, 10, bold=True)
    r1 = row.cells[1].paragraphs[0].add_run(col1)
    set_font(r1, 10, bold=True if col0 else False)
    r2 = row.cells[2].paragraphs[0].add_run(col2)
    set_font(r2, 10, bold=True)

# Remove the wrong table
tbl4._element.getparent().remove(tbl4._element)

doc.add_paragraph()

# ─────────────────────────────────────────────
# STRUMENTI UTILIZZATI
# ─────────────────────────────────────────────
tools = [
    'SAP S/4HANA',
    'SAP GUI',
    'SAP ADT (ABAP Development Tools for Eclipse)',
    'Microsoft Teams / Office 365',
    '', '', '', '', '',
]

tbl5 = doc.add_table(rows=len(tools), cols=2)
tbl5.style = 'Table Grid'
for i, tool in enumerate(tools):
    row = tbl5.rows[i]
    row.cells[0].width = Cm(5)
    row.cells[1].width = Cm(11)
    if i == 0:
        r0 = row.cells[0].paragraphs[0].add_run('Strumenti utilizzati')
        set_font(r0, 9, bold=True)
    if tool:
        r1 = row.cells[1].paragraphs[0].add_run(tool)
        set_font(r1, 9)

doc.add_paragraph()

# ─────────────────────────────────────────────
# LEGENDA
# ─────────────────────────────────────────────
legenda = ('LEGENDA TIPO DI COINVOLGIMENTO\n'
           'Osservo = mi limito ad osservare e capire il lavoro che viene fatto da altri, anche grazie all\'intervento del tutor\n'
           'Opero in collaborazione = collaboro più o meno attivamente\n'
           'Opero in autonomia = eseguo alcuni compiti specifici con crescente autonomia sotto la supervisione del tutor')
p = doc.add_paragraph()
r = p.add_run(legenda)
set_font(r, 8)

doc.add_paragraph()

p = doc.add_paragraph()
r = p.add_run('Data ________________________                    Firma ________________________')
set_font(r, 10)

doc.add_paragraph()

# ─────────────────────────────────────────────
# NOTA LEGALE + PRIVACY
# ─────────────────────────────────────────────
nota = ('La presente dichiarazione è rilasciata sotto la propria personale responsabilità e nella piena conoscenza '
        'della responsabilità penale prevista per le dichiarazioni false dall\'art.76 del D.P.R. 445/2000 e dalle '
        'disposizioni del Codice Penale e dalle leggi speciali in materia.')
p = doc.add_paragraph()
p.paragraph_format.space_after = Pt(6)
r = p.add_run(nota)
set_font(r, 8)

privacy = ('L\'Università Ca\' Foscari Venezia (Dorsoduro 3246, Venezia, protocollo@pec.unive.it) tratterà i dati personali '
           'conferiti nella presente dichiarazione per la gestione della stessa, per le attività istituzionali connesse, nonché '
           'per verificare quanto dichiarato. La base giuridica del trattamento è rappresentata dall\'esecuzione di un compito di '
           'interesse pubblico (art. 6.1.e) GDPR). I dati saranno conservati per il tempo necessario alla gestione della presente '
           'dichiarazione e all\'esecuzione delle attività connesse. Per ottenere informazioni ulteriori sul trattamento dei suoi '
           'dati personali e/o per esercitare i diritti riconosciuti dalla normativa, può scrivere al Responsabile della Protezione '
           'dei Dati all\'indirizzo email: dpo@unive.it.')
p2 = doc.add_paragraph()
r2 = p2.add_run(privacy)
set_font(r2, 8)

# ─────────────────────────────────────────────
# SALVA
# ─────────────────────────────────────────────
out = r'C:\Users\zhossain012\Desktop\Progetti\Academy\Integrazioni\IDOC\Modulo_Tirocinio_Hossain.docx'
doc.save(out)
print(f'Salvato: {out}')
