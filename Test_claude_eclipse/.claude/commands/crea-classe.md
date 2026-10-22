# Crea Classe ABAP

Crea una nuova classe ABAP nel sistema SAP usando il plugin Eclipse ADT MCP.

## Workflow

1. Chiedi all'utente (se non specificato):
   - Nome della classe (formato: ZCL_[MODULO]_[NOME])
   - Descrizione
   - Package ($TMP per test, oppure package reale)
   - Scopo della classe (cosa deve fare)
   - Superclass (opzionale)
   - Interfacce da implementare (opzionale)

2. Usa `abap_creation-get_all_creatable_objects` per trovare il tipo CLAS

3. Usa `abap_creation-get_object_type_details` con objectType per classi

4. Usa `abap_creation-run_validation` per validare

5. Se package != $TMP:
   - Usa `abap_transport-get` con objectType='CLAS/OC'
   - Mostra TR disponibili, chiedi quale usare
   - Se serve nuova TR: `abap_transport-create`

6. **CHIEDI CONFERMA** prima di creare

7. Usa `abap_creation-create_object`

8. Usa `abap_activate_objects`

9. Genera il codice sorgente suggerito:
   - DEFINITION con PUBLIC/PRIVATE SECTION
   - Metodi con IMPORTING/RETURNING/RAISING
   - IMPLEMENTATION con logica
   - Pattern: inline DATA(), FIELD-SYMBOL, no FORM, NEW/VALUE/CORRESPONDING

10. Mostra il codice e informa: "Classe creata e attivata. Copia il codice in Eclipse per implementare i metodi."

## Dopo la creazione (opzionale)
- `abap_run_unit_tests` → verifica test se presenti
- `abap_atc_run` → quality check

## Pattern classe standard
```abap
CLASS zcl_[modulo]_[nome] DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS execute
      IMPORTING iv_param TYPE tipo
      RETURNING VALUE(rt_result) TYPE tipo_tabella
      RAISING   zcx_errore.
  PRIVATE SECTION.
    DATA mt_data TYPE STANDARD TABLE OF tipo.
    METHODS:
      select_data,
      process_data,
      build_output.
ENDCLASS.
```

## Regole
- Mai creare senza conferma esplicita
- Naming: ZCL_ + modulo + _ + nome
- CREATE PUBLIC di default (salvo diversa indicazione)
- FINAL di default (salvo che serva ereditarietà)
- Se l'utente fornisce logica dettagliata, genera implementazione completa
