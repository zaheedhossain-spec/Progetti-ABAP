FUNCTION zfmco_get_season.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  CHANGING
*"     REFERENCE(CS_ACDOCA) TYPE  ACDOCA
*"----------------------------------------------------------------------

  DATA: ls_sell_season TYPE ztco_sell_sea.

  " Materiali finanziari: non hanno '_' --> zzseason = '99999'
  FIND ALL OCCURRENCES OF '_' IN cs_acdoca-matnr RESULTS DATA(it_underscores).
  IF it_underscores IS INITIAL.
    cs_acdoca-zzseason = '99999'.

*  ELSEIF cs_acdoca-racct = 'Z7650701' AND cs_acdoca-rbukrs = 'C001'.
*    CLEAR cs_acdoca-zzseason.

  ELSE.

*    SELECT SINGLE matnr, zzmodel, zzparte, zzcodcolor
*      FROM mara
*      INTO @DATA(ls_mara)
*      WHERE mara~matnr = @cs_acdoca-matnr.

    DATA ls_mara TYPE mara.
    CALL FUNCTION 'MARA_SINGLE_READ'
      EXPORTING
        matnr             = cs_acdoca-matnr
      IMPORTING
        wmara             = ls_mara
      EXCEPTIONS
        lock_on_material  = 1
        lock_system_error = 2
        wrong_call        = 3
        not_found         = 4
        OTHERS            = 5.

*    CONCATENATE ls_mara-zzmodel ls_mara-zzparte ls_mara-zzcodcolor INTO DATA(lv_matnr) SEPARATED BY '_'.
    CONCATENATE ls_mara-zzmodel ls_mara-zzparte ls_mara-zzcodcolor INTO DATA(lv_matnr) SEPARATED BY '_'.

    IF ls_mara-zzmodel IS INITIAL OR ls_mara-zzparte IS INITIAL OR ls_mara-zzcodcolor IS INITIAL.
*    new derivation -> some material dosen t have color, part adn model valorization
     SELECT SINGLE fsh_seasons_mat~matnr, fsh_seasons_mat~fsh_season, fsh_seasons_mat~fsh_season_year
       FROM fsh_seasons_mat
        WHERE fsh_seasons_mat~matnr = @ls_mara-satnr
        INTO @DATA(ls_or_seas).
    ELSE.
*     old derivation
      SELECT SINGLE fsh_seasons_mat~matnr, fsh_seasons_mat~fsh_season, fsh_seasons_mat~fsh_season_year
        FROM fsh_seasons_mat
          WHERE fsh_seasons_mat~matnr = @lv_matnr
            INTO @ls_or_seas.
    ENDIF.


    IF sy-subrc = 0.
      CONCATENATE ls_or_seas-fsh_season_year ls_or_seas-fsh_season INTO cs_acdoca-zzseason.
    ENDIF.

  ENDIF.

ENDFUNCTION.
