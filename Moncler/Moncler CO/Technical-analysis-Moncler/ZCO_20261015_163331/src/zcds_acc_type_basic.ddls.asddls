@AbapCatalog.sqlViewName: 'ZV_ACCTYP_B'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of Account type basic'
define view zcds_acc_type_basic
  with parameters
    p_racct : acdoca.racct
  as select from setleaf as s
{
  s.setname as Setname
}
where
  (
       s.setname =  'ZCO_DRREV_TAB'
    or s.setname =  'ZCO_COGS_TAB'
    or s.setname =  'ZCO_PURCH_TAB'
    or s.setname =  'ZCO_BANK_TAB'
  )
  and(
       s.valfrom <= :p_racct
   and s.valto   >= :p_racct
  )
