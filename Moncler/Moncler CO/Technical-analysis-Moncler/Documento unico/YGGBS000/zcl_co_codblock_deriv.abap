class ZCL_CO_CODBLOCK_DERIV definition
  public
  final
  create public .

public section.

  types:
    BEGIN OF ty_acdoca,
        matnr      TYPE matnr,
        werks      TYPE werks_d,
        racct      TYPE racct,
        blart      TYPE blart,
        rbukrs     TYPE bukrs,
        zzchannel  TYPE zchannel,
        zzline     TYPE zline,
        awtyp      TYPE awtyp,
        rcntr      TYPE kostl,
        rassc      TYPE rassc,
        zzbrand    TYPE zbrand,
        zzseason   TYPE zseason,
        zzmarket   TYPE zmarket,
        zzsalestyp TYPE zsalestype,
      END OF ty_acdoca .

  class-methods GET_ISTANCE
    returning
      value(RO_ISTANCE) type ref to ZCL_CO_CODBLOCK_DERIV .
  methods GET_VALUES
    importing
      !IV_WERKS type WERKS_D
      !IV_RACCT type RACCT
      !IV_BLART type BLART
      !IV_RBUKRS type BUKRS
      !IV_AWTYP type AWTYP
      !IV_RCNTR type KOSTL
      !IV_RASSC type RASSC
      !IV_MATNR type MATNR
    returning
      value(RV_ACDOCA) type TY_ACDOCA .
  methods RESET_CACHE .
protected section.
PRIVATE SECTION.

  CLASS-DATA go_istance TYPE REF TO zcl_co_codblock_deriv.
  DATA: mt_cache TYPE HASHED TABLE OF ty_acdoca WITH UNIQUE KEY werks racct blart rbukrs
                                                                awtyp rcntr rassc matnr.
ENDCLASS.



CLASS ZCL_CO_CODBLOCK_DERIV IMPLEMENTATION.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Static Public Method ZCL_CO_CODBLOCK_DERIV=>GET_ISTANCE
* +-------------------------------------------------------------------------------------------------+
* | [<-()] RO_ISTANCE                     TYPE REF TO ZCL_CO_CODBLOCK_DERIV
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD get_istance.

    IF go_istance IS INITIAL.
      CREATE OBJECT go_istance.
    ENDIF.
    ro_istance = go_istance.

  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_CO_CODBLOCK_DERIV->GET_VALUES
* +-------------------------------------------------------------------------------------------------+
* | [--->] IV_WERKS                       TYPE        WERKS_D
* | [--->] IV_RACCT                       TYPE        RACCT
* | [--->] IV_BLART                       TYPE        BLART
* | [--->] IV_RBUKRS                      TYPE        BUKRS
* | [--->] IV_AWTYP                       TYPE        AWTYP
* | [--->] IV_RCNTR                       TYPE        KOSTL
* | [--->] IV_RASSC                       TYPE        RASSC
* | [--->] IV_MATNR                       TYPE        MATNR
* | [<-()] RV_ACDOCA                      TYPE        TY_ACDOCA
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD get_values.

    READ TABLE mt_cache ASSIGNING FIELD-SYMBOL(<fs_cache>) WITH KEY werks     = iv_werks
                                                                    racct     = iv_racct
                                                                    blart     = iv_blart
                                                                    rbukrs    = iv_rbukrs
                                                                    awtyp     = iv_awtyp
                                                                    rcntr     = iv_rcntr
                                                                    rassc     = iv_rassc
                                                                    matnr     = iv_matnr.

    IF sy-subrc EQ 0.
      MOVE-CORRESPONDING <fs_cache> TO rv_acdoca.
      RETURN.
    ENDIF.

    DATA: ls_acdoca TYPE acdoca.

    ls_acdoca-matnr  = iv_matnr.
    ls_acdoca-werks  = iv_werks.
    ls_acdoca-racct  = iv_racct.
    ls_acdoca-blart  = iv_blart.
    ls_acdoca-rbukrs = iv_rbukrs.
    ls_acdoca-awtyp  = iv_awtyp.
    ls_acdoca-rcntr  = iv_rcntr.
    ls_acdoca-rassc  = iv_rassc.

    CALL FUNCTION 'ZFMCO_MAP_COBL'
      CHANGING
        cs_acdoca = ls_acdoca.

    INSERT VALUE #( werks      = iv_werks
                    racct      = iv_racct
                    blart      = iv_blart
                    matnr      = iv_matnr
                    rbukrs     = iv_rbukrs
                    zzchannel  = ls_acdoca-zzchannel
                    zzline     = ls_acdoca-zzline
                    awtyp      = iv_awtyp
                    rcntr      = iv_rcntr
                    rassc      = iv_rassc
                    zzbrand    = ls_acdoca-zzbrand
                    zzseason   = ls_acdoca-zzseason
                    zzmarket   = ls_acdoca-zzmarket
                    zzsalestyp = ls_acdoca-zzsalestyp
                    )
                    INTO TABLE mt_cache.

    MOVE-CORRESPONDING ls_acdoca TO rv_acdoca.

  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_CO_CODBLOCK_DERIV->RESET_CACHE
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD reset_cache.

    CLEAR mt_cache.

  ENDMETHOD.
ENDCLASS.