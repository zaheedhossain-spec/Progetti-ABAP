@AbapCatalog.sqlViewName: 'ZCO_DDLS_PLNKEY'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Custom Planning Price Definition'
@Metadata.ignorePropagatedAnnotations: true
define view zco_cds_plant_key
with parameters
  sbukrs     : bukrs,
  sseason    : fsh_saiso,
  syear      : fsh_saisj
  as select distinct from t001k
    inner join            t001                        on t001.bukrs = t001k.bukrs
                                                     and t001.bukrs = $parameters.sbukrs
    inner join            Mbv_Mbew        as mbew            on  mbew.bwkey = t001k.bwkey
                                                             and mbew.bklas = 'ZFNG'
    inner join            mara                        on mara.matnr = mbew.matnr
    inner join            fsh_seasons_mat as seas_mat on seas_mat.matnr = mara.satnr
                                                     and seas_mat.fsh_season = $parameters.sseason
                                                     and seas_mat.fsh_season_year = $parameters.syear
{
  key t001k.bukrs,
  key t001k.bwkey,
  key seas_mat.fsh_season      as season,
  key seas_mat.fsh_season_year as gjahr,
  key mbew.matnr,
  mara.zzmodel,
  mara.zzparte,
  mara.zzcodcolor
}
