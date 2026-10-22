# Crea Report ABAP

Crea un nuovo report/programma ABAP nel sistema SAP usando il plugin Eclipse ADT MCP.

## Workflow

1. Chiedi all'utente (se non specificato):
   - Nome del report (formato: Z[MODULO]_[NOME])
   - Descrizione breve
   - Package ($TMP per test, oppure package reale)
   - Cosa deve fare il report (logica business)

2. Usa `abap_creation-get_all_creatable_objects` per trovare il tipo PROG (programma eseguibile)

3. Usa `abap_creation-get_object_type_details` con objectType per programmi

4. Usa `abap_creation-run_validation` per validare i dati

5. Se package != $TMP:
   - Usa `abap_transport-get` con objectName=packageName, objectType='DEVC/K'
   - Mostra i TR disponibili e chiedi quale usare
   - Se nessuna TR va bene, chiedi se crearne una nuova con `abap_transport-create`

6. **CHIEDI CONFERMA** prima di creare: mostra nome, package, TR

7. Usa `abap_creation-create_object` per creare il report

8. Usa `abap_activate_objects` per attivare

9. Mostra all'utente il pattern di codice consigliato per il report:
   - Selection screen con PARAMETERS e SELECT-OPTIONS
   - Logica in classe locale (lcl_main con metodi: select_data, process_data, display_alv)
   - START-OF-SELECTION → NEW lcl_main( )->execute( )
   - CL_SALV_TABLE per output ALV
   - Inline declarations, FIELD-SYMBOL, no SELECT *

10. Informa l'utente: "Il report è stato creato e attivato. Apri in Eclipse per scrivere il codice sorgente."

## Regole
- Mai creare senza conferma esplicita
- Naming: Z + modulo + _ + nome descrittivo
- Se l'utente fornisce la logica dettagliata, genera il codice completo e mostralo (l'utente lo copierà in Eclipse)
