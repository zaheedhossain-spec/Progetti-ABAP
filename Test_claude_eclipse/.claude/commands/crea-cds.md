# Crea CDS View Entity

Crea una nuova CDS View Entity nel sistema SAP usando il plugin Eclipse ADT MCP.

## Workflow

1. Chiedi all'utente (se non specificato):
   - Nome della CDS (formato: ZI_[NOME] per interface view, ZC_[NOME] per consumption)
   - Tabelle sorgente (base + join)
   - Campi da esporre
   - Condizioni di join
   - Associazioni
   - Filtri (WHERE)
   - Package e scopo (analitico, transazionale, Fiori)

2. Usa `abap_creation-get_all_creatable_objects` per trovare il tipo DDLS (Data Definition Language Source)

3. Usa `abap_creation-get_object_type_details` per DDLS

4. Usa `abap_creation-run_validation`

5. Se package != $TMP:
   - `abap_transport-get` → mostra TR, chiedi scelta
   - Se serve: `abap_transport-create`

6. **CHIEDI CONFERMA**

7. `abap_creation-create_object`

8. `abap_activate_objects`

9. Genera il codice CDS completo con:
   - Annotations standard (@AbapCatalog, @AccessControl, @EndUserText, @Metadata)
   - JOIN/Association corretti
   - @Semantics per importi/quantità/date
   - Campi calcolati se richiesti
   - Parametri se richiesti

10. Mostra il codice e informa l'utente di copiarlo in Eclipse

## Pattern CDS View Entity — Interface (ZI_)
```sql
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Descrizione vista'
@Metadata.allowExtensions: true
define view entity ZI_NOME
  as select from tabella_base as Base
  left outer join tabella_join as Join
    on Join.campo = Base.campo
  association [0..1] to ZI_ALTRA as _Assoc
    on _Assoc.key_field = Base.key_field
{
  key Base.campo_chiave,
      Base.campo1,
      Join.campo2,
      @Semantics.amount.currencyCode: 'valuta'
      Base.importo,
      Base.valuta,
      @Semantics.user.createdBy: true
      Base.ernam,
      @Semantics.systemDateTime.createdAt: true
      Base.erdat,
      /* Associations */
      _Assoc
}
where Base.campo_filtro <> ''
```

## Pattern CDS — Consumption (ZC_) con Metadata Extension
```sql
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Projection per UI'
@Metadata.allowExtensions: true
define view entity ZC_NOME
  as projection on ZI_NOME
{
  key campo_chiave,
      campo1,
      campo2,
      importo,
      valuta,
      _Assoc : redirected to composition child ZC_CHILD
}
```

## Annotations comuni per Fiori Elements
- `@UI.lineItem` — colonne in lista
- `@UI.identification` — campi in object page
- `@UI.selectionField` — filtri nella search bar
- `@UI.headerInfo` — titolo object page
- `@UI.facet` — sezioni object page
- `@Search.searchable` — ricerca full text
- `@Consumption.valueHelpDefinition` — F4 help

## Regole
- ZI_ per vista base (interface) — logica dati pura
- ZC_ per vista consumption — projection con UI annotations
- Sempre @AccessControl.authorizationCheck: #CHECK
- Sempre @Metadata.allowExtensions: true (permette metadata extension separate)
- Mai SELECT * — campi espliciti
- Associazioni esposte nell'ultima sezione del SELECT
