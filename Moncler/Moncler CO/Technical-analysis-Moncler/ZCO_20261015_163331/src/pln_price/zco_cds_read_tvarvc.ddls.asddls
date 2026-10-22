@AbapCatalog.sqlViewName: 'ZCO_DDLS_TVARC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ztmd_cond_vend for Planned Price'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_read_tvarvc
  with parameters
    p_name : rvari_vnam,
    p_type : rsscr_kind
  as select from tvarvc
{
  key name,
  key type,
  numb,
  sign,
  opti,
  low,
  high
}
where name = :p_name
  and type = :p_type

