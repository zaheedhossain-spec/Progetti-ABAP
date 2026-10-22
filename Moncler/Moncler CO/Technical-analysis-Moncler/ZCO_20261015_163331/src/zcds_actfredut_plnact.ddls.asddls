@AbapCatalog.sqlViewName: 'ZV_ACTFREDUT_PL'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for extraction of material/plant combination'
define view ZCDS_ACTFREDUT_PLNACT
  with parameters
    p_poper : poper,
    p_ryear : gjahr
  as select distinct from    t001k as k
    left outer join marc  as m on m.werks = k.bwkey
{
  key right($parameters.p_poper, 2 ) as Poper,
  key $parameters.p_ryear as Ryear,
  key k.bukrs             as Rbukrs,
  key k.bwkey             as Werks,
  key m.matnr             as Matnr
}
