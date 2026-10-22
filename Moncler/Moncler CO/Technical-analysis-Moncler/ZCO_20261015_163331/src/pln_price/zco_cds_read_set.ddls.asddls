@AbapCatalog.sqlViewName: 'ZCO_DDLS_SET'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ztmd_cond_vend for Planned Price'
@Metadata.ignorePropagatedAnnotations: true
define view ZCO_CDS_read_Set
  with parameters
    p_setname : setnamenew
  as select from setleaf
{
  key setclass  as Setclass,
  key subclass  as Subclass,
  key setname   as Setname,
  key lineid    as Lineid,
      valsign   as Valsign,
      valoption as Valoption,
      valfrom   as Valfrom,
      valto     as Valto,
      seqnr     as Seqnr
}
where
  setname = $parameters.p_setname
