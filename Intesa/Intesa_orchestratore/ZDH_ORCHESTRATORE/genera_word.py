from docx import Document

doc = Document()

doc.add_heading('Analisi della classe zcl_afc_step_executor', level=1)

doc.add_paragraph(
    'Questa classe ABAP \u00e8 l\'esecutore degli step all\'interno del framework '
    'di orchestrazione (AFC). Il suo compito principale \u00e8 prendere la configurazione '
    'di uno step (un\'unit\u00e0 di lavoro) e avviarlo nel modo corretto \u2014 localmente o '
    'su un sistema remoto via RFC.'
)

doc.add_heading('Struttura principale', level=2)

p = doc.add_paragraph()
run = p.add_run('Tipi definiti:')
run.bold = True

doc.add_paragraph(
    '\u2022 ts_step_config: configurazione dello step contenente sistema target, '
    'tipo (PRG/FM/CHAIN), nome programma/FM/chain, variante, destinazione RFC, entit\u00e0, task, ecc.'
)
doc.add_paragraph(
    '\u2022 ts_result: risultato dell\'esecuzione contenente successo/fallimento, messaggio, '
    'nome/count del job, log ID della chain, timestamp, return code.'
)

doc.add_heading('Metodi pubblici', level=2)

methods_public = [
    ('execute', 'Entry point: riceve la configurazione di uno step e decide se eseguirlo localmente (nessuna RFC destination) o in remoto (con RFC destination).'),
    ('can_start_batch', 'Controlla se ci sono work process batch liberi. Default: se meno dell\'80% dei WP batch sono occupati, si pu\u00f2 partire. Legge la lista dei work process con TH_WPINFO e conta i job in esecuzione dalla tabella TBTCO.'),
    ('send_mail', 'Invia una notifica email con i dettagli del task (ID transazione, ID task, periodo contabile, stato logico) ai destinatari configurati tramite il gestore delle comunicazioni (zcl_email_manager).'),
    ('get_rfc_destination', 'Cerca la destinazione RFC nella tabella ZAFC_CONN dato l\'identificativo del sistema. Se non trovata, solleva l\'eccezione EX_DESTINATION_NOT_FOUND.'),
]

for name, desc in methods_public:
    p = doc.add_paragraph()
    run = p.add_run(name)
    run.bold = True
    doc.add_paragraph(desc)

doc.add_heading('Metodi privati (logica di esecuzione)', level=2)

methods_private = [
    ('execute_local', 'Smista l\'esecuzione in base al tipo di step: PRG \u2192 execute_prg, FM \u2192 execute_fm, CHAIN \u2192 execute_chain.'),
    ('execute_remote', 'Per step di tipo PRG chiama la function module Z_AFC_SUBMIT_JOB via RFC sul sistema remoto. Per le CHAIN usa execute_chain con destinazione RFC. Tipologie non supportate vengono segnalate come errore.'),
    ('execute_prg', 'Schedula un programma ABAP come job batch (JOB_OPEN \u2192 SUBMIT \u2192 JOB_CLOSE con avvio immediato). Il nome del job segue il pattern ZAFC_{entity}_{task}_{step}. Se \u00e8 configurata una variante, il programma viene eseguito con quella variante.'),
    ('execute_fm', 'Chiama direttamente una function module per nome (call dinamica tramite CALL FUNCTION con nome variabile).'),
    ('execute_chain', 'Avvia una process chain SAP BW tramite la function module RSPC_API_CHAIN_START, localmente o via RFC a seconda della configurazione. Restituisce il log ID della chain.'),
    ('add_email_body_line', 'Costruisce una riga del corpo email con: ID transazione, ID task, periodo contabile e stato logico del task. Lo stato viene tradotto in testo leggibile (New, WIP, Completed, Completed with warnings, Completed with error, On-hold).'),
]

for name, desc in methods_private:
    p = doc.add_paragraph()
    run = p.add_run(name)
    run.bold = True
    doc.add_paragraph(desc)

doc.add_heading('Sintesi', level=2)
doc.add_paragraph(
    'La classe \u00e8 il motore di esecuzione di un orchestratore batch: dato uno step da eseguire '
    '(programma, function module o process chain), lo pianifica come job SAP sul sistema locale '
    'o lo invia a un sistema remoto via RFC. Include anche il controllo di capacit\u00e0 (non saturare '
    'i work process batch) e la notifica email in caso di necessit\u00e0.'
)

output_path = r'C:\Users\zhossain012\Desktop\zcl_afc_step_executor_analisi.docx'
doc.save(output_path)
print(f"FATTO! File Word salvato in: {output_path}")
