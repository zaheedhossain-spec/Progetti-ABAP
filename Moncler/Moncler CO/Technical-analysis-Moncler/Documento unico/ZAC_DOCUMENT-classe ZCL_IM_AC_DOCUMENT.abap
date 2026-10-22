class ZCL_IM_AC_DOCUMENT definition
  public
  final
  create public .

public section.

  interfaces IF_EX_AC_DOCUMENT .
protected section.
private section.
ENDCLASS.



CLASS ZCL_IM_AC_DOCUMENT IMPLEMENTATION.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_IM_AC_DOCUMENT->IF_EX_AC_DOCUMENT~CHANGE_AFTER_CHECK
* +-------------------------------------------------------------------------------------------------+
* | [--->] IM_DOCUMENT                    TYPE        ACC_DOCUMENT
* | [<---] EX_DOCUMENT                    TYPE        ACC_DOCUMENT_SUBST
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method IF_EX_AC_DOCUMENT~CHANGE_AFTER_CHECK.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_IM_AC_DOCUMENT->IF_EX_AC_DOCUMENT~CHANGE_INITIAL
* +-------------------------------------------------------------------------------------------------+
* | [--->] IM_DOCUMENT                    TYPE        ACC_DOCUMENT
* | [<---] EX_DOCUMENT                    TYPE        ACC_DOCUMENT_SUBST
* +--------------------------------------------------------------------------------------</SIGNATURE>
  METHOD if_ex_ac_document~change_initial.


    DATA: lt_item_sub TYPE accit_sub_t,
          ls_item_sub TYPE accit_sub,
          ls_item     TYPE accit,
          ls_acdoca   TYPE acdoca.

    DATA: r_bukrs TYPE RANGE OF bukrs,
          r_werks TYPE RANGE OF werks_d,
          r_bsart TYPE RANGE OF bsart.

    SELECT valsign AS sign, valoption AS option, valfrom AS low
      FROM zco_cds_read_set( p_setname = 'ZCO_BSART_ENSEMBLE' )
        INTO CORRESPONDING FIELDS OF TABLE @r_bsart.

    SELECT valsign AS sign, valoption AS option, valfrom AS low
      FROM zco_cds_read_set( p_setname = 'ZCO_COCODE_ENSEMBLE' )
        INTO CORRESPONDING FIELDS OF TABLE @r_bukrs.

    SELECT valsign AS sign, valoption AS option, valfrom AS low
      FROM zco_cds_read_set( p_setname = 'ZCO_WERKS_R1' )
        INTO CORRESPONDING FIELDS OF TABLE @r_werks.

    SELECT DISTINCT ebeln, bsart
      FROM ekko
        FOR ALL ENTRIES IN @im_document-item
          WHERE ebeln = @im_document-item-ebeln
            INTO TABLE @DATA(lt_bsart).

    LOOP AT im_document-item INTO ls_item WHERE ktosl = 'EIN'
                                            AND ( werks <> '' AND
                                                  werks NOT IN r_werks )
                                            AND bukrs IN r_bukrs.

      READ TABLE lt_bsart ASSIGNING FIELD-SYMBOL(<fs_bsart>) WITH KEY ebeln = ls_item-ebeln.
      IF sy-subrc EQ 0.
        IF <fs_bsart> IN r_bsart.
          CONTINUE.
        ENDIF.
      ENDIF.

      MOVE-CORRESPONDING ls_item TO ls_item_sub.

      CLEAR ls_acdoca.

      MOVE-CORRESPONDING ls_item TO ls_acdoca.
      ls_acdoca-racct = ls_item-hkont.
      ls_acdoca-rbukrs = ls_item-bukrs.
      ls_acdoca-rcntr = ls_item-kostl.

      DATA ls_return TYPE zcl_co_codblock_deriv=>ty_acdoca.
      DATA(lo_service) = zcl_co_codblock_deriv=>get_istance( ).

      ls_return = lo_service->get_values( iv_werks  = ls_acdoca-werks
                                          iv_racct  = ls_acdoca-racct
                                          iv_blart  = ls_acdoca-blart
                                          iv_rbukrs = ls_acdoca-rbukrs
                                          iv_awtyp  = ls_acdoca-awtyp
                                          iv_rcntr  = ls_acdoca-rcntr
                                          iv_rassc  = ls_acdoca-rassc
                                          iv_matnr  = ls_acdoca-matnr ).

      MOVE ls_return-zzbrand TO ls_item_sub-zzbrand.
      MOVE ls_return-zzseason TO ls_item_sub-zzseason.
      MOVE ls_return-zzmarket TO ls_item_sub-zzmarket.
      MOVE ls_return-zzsalestyp TO ls_item_sub-zzsalestyp.
      MOVE ls_return-zzline TO ls_item_sub-zzline.
      MOVE ls_return-zzchannel TO ls_item_sub-zzchannel.

      APPEND ls_item_sub TO lt_item_sub.


    ENDLOOP.

    ex_document-item = lt_item_sub.

  ENDMETHOD.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_IM_AC_DOCUMENT->IF_EX_AC_DOCUMENT~IS_ACCTIT_RELEVANT
* +-------------------------------------------------------------------------------------------------+
* | [--->] T_ACCHD                        TYPE        ACCHD_T
* | [--->] T_ACCIT                        TYPE        ACCIT_T
* | [<-()] RESULT                         TYPE        BOOLE_D
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method IF_EX_AC_DOCUMENT~IS_ACCTIT_RELEVANT.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_IM_AC_DOCUMENT->IF_EX_AC_DOCUMENT~IS_COMPRESSION_REQUIRED
* +-------------------------------------------------------------------------------------------------+
* | [--->] I_AWTYP                        TYPE        AWTYP
* | [--->] I_ACCIT_COUNT                  TYPE        SYDBCNT
* | [--->] I_ACCCR_COUNT                  TYPE        SYDBCNT
* | [<-()] RESULT                         TYPE        BOOLE_D
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method IF_EX_AC_DOCUMENT~IS_COMPRESSION_REQUIRED.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_IM_AC_DOCUMENT->IF_EX_AC_DOCUMENT~IS_SUPPRESSED_ACCT
* +-------------------------------------------------------------------------------------------------+
* | [<-()] RESULT                         TYPE        BOOLE_D
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method IF_EX_AC_DOCUMENT~IS_SUPPRESSED_ACCT.
  endmethod.
ENDCLASS.