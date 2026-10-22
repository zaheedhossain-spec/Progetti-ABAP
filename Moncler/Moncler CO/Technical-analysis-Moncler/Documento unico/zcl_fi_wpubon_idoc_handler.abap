class ZCL_FI_WPUBON_IDOC_HANDLER definition
  public
  final
  create public .

public section.

  methods CONSTRUCTOR
    importing
      !I_INTERFACE type WPUPL_WPUBON01_IDOC .
  methods CHANGE_IDOC_DATA
    changing
      !C_INTERFACE type WPUPL_WPUBON01_IDOC
    returning
      value(R_MESSAGES) type WPUPL_ERROR_MESSAGES .
  class-methods GET_INSTANCE
    returning
      value(R_INSTANCE) type ref to ZCL_FI_WPUBON_IDOC_HANDLER .
  methods FREE .
  methods GET_NEXT_E1WPB02
    importing
      !I_POSNR type POSNR
    returning
      value(R_E1WPB02) type E1WPB02 .
  methods SET_XBLNR
    importing
      !I_XBLNR type XBLNR1 .
  methods GET_XBLNR
    returning
      value(R_XBLNR) type XBLNR1 .
  methods GET_BKTXK
    returning
      value(R_BKTXT) type BKTXT .
protected section.
private section.

  types:
    lt_poskondart type table of poskondart with default key .
  types:
    begin of ty_cond_sum .
  types: fixvaluename   type /aif/fixvaluename,
         kondition      type poskondart,
         kondition_diff type lt_poskondart.
  types end of ty_cond_sum .
  types:
    tt_cond_sum type standard table of ty_cond_sum .

  class-data MO_INSTANCE type ref to ZCL_FI_WPUBON_IDOC_HANDLER .
  data ME_INTERFACE type WPUPL_WPUBON01_IDOC .
  data ME_EDIDD type IDOC_DATA .
  constants C_SEGNAM_E1WPB01 type EDI_SEGNAM value 'E1WPB01' ##NO_TEXT.
  constants C_SEGNAM_E1WPB02 type EDI_SEGNAM value 'E1WPB02' ##NO_TEXT.
  constants C_NAMESPACE type /AIF/NS value 'CEGI_I' ##NO_TEXT.
  constants C_FIXVALUENAME_MWSKI type /AIF/FIXVALUENAME value 'FLDVAL_MWSKI' ##NO_TEXT.
  data LS_MWSKI type POSFLDVAL .
  constants C_FIXVALUENAME_KONDVALUE type /AIF/FIXVALUENAME value 'KONDVALUE%' ##NO_TEXT.
  data LT_COND_DIFF type TT_COND_SUM .
  constants C_FIXVALUENAME_VAT_BASE type /AIF/FIXVALUENAME value 'VAT_COND_BASE' ##NO_TEXT.
  constants C_FIXVALUENAME_VAT_COND type /AIF/FIXVALUENAME value 'VAT_COND' ##NO_TEXT.
  data LS_VAT_COND type POSKONDVAL .
  data LS_VAT_COND_BASE type POSKONDVAL .
  data ME_XBLNR type XBLNR1 .
ENDCLASS.



CLASS ZCL_FI_WPUBON_IDOC_HANDLER IMPLEMENTATION.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUBON_IDOC_HANDLER->CHANGE_IDOC_DATA
* +-------------------------------------------------------------------------------------------------+
* | [<-->] C_INTERFACE                    TYPE        WPUPL_WPUBON01_IDOC
* | [<-()] R_MESSAGES                     TYPE        WPUPL_ERROR_MESSAGES
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method change_idoc_data.
    data(ls_e1wpb02) = value e1wpb02( ).
    data(ls_e1wxx01) = value e1wxx01( ).
    data(ls_e1wpb03) = value e1wpb03( ).
    data(ls_val) = value /aif/param_val( ).
    data(ls_subrc) = value sysubrc( ).
*input_idoc_control
    select edids~* into table @data(lt_edids) from edids as edids
      where edids~docnum eq @c_interface-input_idoc_control-docnum
        and edids~status eq '69'.
    loop at c_interface-input_idoc_segments into data(ls_edidd_chg) where segnam eq 'E1WPB02'.
      check not line_exists( lt_edids[ segnum = ls_edidd_chg-segnum ] ).
      ls_e1wpb02 = ls_edidd_chg-sdata.
*      clear ls_e1wpb02-refbonnr.
      clear ls_val.
      call method /aif/cl_custom_function=>get_vmap_value
        exporting
          iv_str1               = conv string( c_interface-input_idoc_control-sndprn )
          iv_str2               = conv string( ls_e1wpb02-vorgangart )
          iv_str3               = conv string( ls_e1wpb02-vorzeichen )
*         iv_str4               =
*         iv_str5               =
          iv_vmapns             = 'CEGI_I'
          iv_vmapname           = 'VORGANGART'
        importing
          ev_subrc              = ls_subrc
          ev_str                = ls_val
        exceptions
          max_errors_reached    = 1
          cancel                = 2
          no_vmap_authorization = 3
          others                = 4.
      if ls_subrc ne 0.
      else.
        ls_e1wpb02-vorgangart = ls_val.
      endif.
      clear ls_val.
      call method /aif/cl_custom_function=>get_vmap_value
        exporting
          iv_str1               = conv string( c_interface-input_idoc_control-sndprn )
          iv_str2               = conv string( ls_e1wpb02-vorzeichen )
*         iv_str3               =
*         iv_str4               =
*         iv_str5               =
          iv_vmapns             = 'CEGI_I'
          iv_vmapname           = 'VORZEICHEN'
        importing
          ev_subrc              = ls_subrc
          ev_str                = ls_val
        exceptions
          max_errors_reached    = 1
          cancel                = 2
          no_vmap_authorization = 3
          others                = 4.
      if ls_subrc ne 0.
      else.
        ls_e1wpb02-vorzeichen = ls_val.
      endif.
      ls_edidd_chg-sdata = ls_e1wpb02.
      append ls_edidd_chg to c_interface-output_changed_idoc_segments.
      read table me_edidd assigning field-symbol(<fs_edidd>) with key segnum = ls_edidd_chg-segnum.
      check sy-subrc eq 0.
      <fs_edidd>-sdata = ls_edidd_chg-sdata.
    endloop.
    loop at c_interface-input_idoc_segments into data(ls_edidd) where segnam eq 'E1WXX01'.
      ls_e1wxx01 = ls_edidd-sdata.
      clear ls_val.
      call method /aif/cl_custom_function=>get_vmap_value
        exporting
          iv_str1               = conv string( c_interface-input_idoc_control-sndprn )
          iv_str2               = conv string( ls_e1wxx01-fldval )
*         iv_str3               =
*         iv_str4               =
*         iv_str5               =
          iv_vmapns             = 'CEGI_I'
          iv_vmapname           = conv /aif/vmapname( ls_e1wxx01-fldname )
        importing
          ev_subrc              = ls_subrc
          ev_str                = ls_val
        exceptions
          max_errors_reached    = 1
          cancel                = 2
          no_vmap_authorization = 3
          others                = 4.
      check sy-subrc eq 0.
      loop at c_interface-input_idoc_segments into ls_edidd_chg where segnam eq 'E1WPB03'.
        check not line_exists( lt_edids[ segnum = ls_edidd_chg-segnum ] ).
        ls_e1wpb03 = ls_edidd_chg-sdata.
        check ls_e1wpb03-bbynr eq ls_e1wxx01-fldgrp.
        assign component ls_e1wxx01-fldname of structure ls_e1wpb03 to field-symbol(<new_val>).
        check sy-subrc eq 0.
        <new_val> = ls_val.
        ls_edidd_chg-sdata = ls_e1wpb03.
        append ls_edidd_chg to c_interface-output_changed_idoc_segments.
        read table me_edidd assigning <fs_edidd> with key segnum = ls_edidd_chg-segnum.
        check sy-subrc eq 0.
        <fs_edidd>-sdata = ls_edidd_chg-sdata.
      endloop.
    endloop.
    if not ls_mwski is initial.
      loop at c_interface-input_idoc_segments into data(ls_edidd_e1wpb04) where segnam eq 'E1WPB04'.
        data(ls_e1wpb04) = value e1wpb04( ).
        ls_e1wpb04 = ls_edidd_e1wpb04-sdata.
        data(ls_werks) = value werks_d( ).
        data(ls_t001k) = value t001k( ).
        ls_werks = c_interface-input_idoc_control-sndprn.
        call function 'T001K_READ'
          exporting
            bwkey    = conv bwkey( ls_werks )
          importing
            struct   = ls_t001k
          exceptions
            no_entry = 1
            others   = 2.
        check sy-subrc eq 0.
        clear: ls_subrc, ls_val.
        call method /aif/cl_custom_function=>get_vmap_value
          exporting
            iv_str1               = conv string( c_interface-input_idoc_control-sndprn )
            iv_str2               = conv string( ls_t001k-bukrs )
            iv_str3               = conv string( ls_werks )
            iv_str4               = conv string( ls_e1wpb04-mwskz )
*           iv_str5               =
            iv_vmapns             = 'CEGI_I'
            iv_vmapname           = 'MWSKZ'
          importing
            ev_subrc              = ls_subrc
            ev_str                = ls_val
          exceptions
            max_errors_reached    = 1
            cancel                = 2
            no_vmap_authorization = 3
            others                = 4.
        if ls_subrc <> 0.
        else.
          loop at c_interface-input_idoc_segments into ls_edidd where segnam eq 'E1WXX01' and psgnum eq ls_edidd_e1wpb04-psgnum.
            check not line_exists( lt_edids[ segnum = ls_edidd-segnum ] ).
            ls_e1wxx01 = ls_edidd-sdata.
            check ls_e1wxx01-fldname eq ls_mwski.
            ls_e1wxx01-fldval = ls_val.
            ls_edidd-sdata = ls_e1wxx01.
            append ls_edidd to c_interface-output_changed_idoc_segments.
            read table me_edidd assigning <fs_edidd> with key segnum = ls_edidd-segnum.
            check sy-subrc eq 0.
            <fs_edidd>-sdata = ls_edidd-sdata.
          endloop.
        endif.
      endloop.
    endif.
    loop at c_interface-input_idoc_segments into data(ls_edidd_e1wpb03) where segnam eq 'E1WPB03'.
      check not line_exists( lt_edids[ segnum = ls_edidd_e1wpb03-segnum ] ).
      ls_e1wpb03 = ls_edidd_e1wpb03-sdata.
*      if ls_e1wpb03-kondition eq ls_vat_cond_base.
*        data(ls_base_amount) = value poskondval( ).
*        ls_base_amount = ls_e1wpb03-kondvalue.
*      endif.
      read table lt_cond_diff into data(ls_cond_diff) with key kondition = ls_e1wpb03-kondition.
      check sy-subrc eq 0 and not ls_cond_diff-kondition_diff is initial.
      data(ls_poskondval) = value poskondval( ).
      loop at c_interface-input_idoc_segments into data(ls_edidd_e1wpb03_diff) where segnam eq 'E1WPB03'
                                                                                 and psgnum eq ls_edidd_e1wpb03-psgnum
                                                                                 and segnum ne ls_edidd_e1wpb03-segnum.
        data(ls_e1wpb03_diff) = value e1wpb03( ).
        ls_e1wpb03_diff = ls_edidd_e1wpb03_diff-sdata.
        check line_exists( ls_cond_diff-kondition_diff[ table_line = ls_e1wpb03_diff-kondition ] ).
        ls_poskondval = ls_poskondval + ls_e1wpb03_diff-kondvalue.
      endloop.
      if not ls_poskondval is initial.
        ls_e1wpb03-kondvalue = ls_e1wpb03-kondvalue - ls_poskondval.
        ls_edidd_e1wpb03-sdata = ls_e1wpb03.
        append ls_edidd_e1wpb03 to c_interface-output_changed_idoc_segments.
        read table me_edidd assigning <fs_edidd> with key segnum = ls_edidd_e1wpb03-segnum.
        check sy-subrc eq 0.
        <fs_edidd>-sdata = ls_edidd_e1wpb03-sdata.
      endif.
*      append ls_edidd_chg to c_interface-output_changed_idoc_segments.
    endloop.
    loop at c_interface-input_idoc_segments into ls_edidd_e1wpb03 where segnam eq 'E1WPB03'.
*      check not line_exists( lt_edids[ segnum = ls_edidd_e1wpb03-segnum ] ).
      ls_e1wpb03 = ls_edidd_e1wpb03-sdata.
      check ls_e1wpb03-kondition eq ls_vat_cond.
      data(ls_poskondval_base) = value poskondval( ).
      data(ls_poskondval_val) = value poskondval( ).
      loop at c_interface-input_idoc_segments into data(ls_edidd_e1wxx01_vat) where segnam eq 'E1WXX01'
                                                                                and psgnum eq ls_edidd_e1wpb03-psgnum.
        data(ls_e1wxx01_vat) = value e1wxx01( ).
        ls_e1wxx01_vat = ls_edidd_e1wxx01_vat-sdata.
        if ls_e1wxx01_vat-fldname eq 'KAWRT'.
          ls_poskondval_base = ls_e1wxx01_vat-fldval.
        elseif ls_e1wxx01_vat-fldname eq 'KWERT'.
          ls_poskondval_val = ls_e1wxx01_vat-fldval.
        endif.
        if not ls_poskondval_val is initial and not ls_poskondval_base is initial.
          exit.
        endif.
      endloop.
      check not ls_poskondval_base is initial.
      read table c_interface-input_idoc_segments into data(ls_edidd_e1wpb02) with key segnam = 'E1WPB02'
                                                                                      segnum = ls_edidd_e1wpb03-psgnum.
      check sy-subrc eq 0.
      read table c_interface-input_idoc_segments into data(ls_edidd_e1wpb01) with key segnam = 'E1WPB01'
                                                                                      segnum = ls_edidd_e1wpb02-psgnum.
      check sy-subrc eq 0.
      data(ls_e1wpb01) = value e1wpb01( ).
      data(ls_factor) = value isoc_factor( ).
      ls_e1wpb01 = ls_edidd_e1wpb01-sdata.
      call function 'CURRENCY_CONVERTING_FACTOR'
        exporting
          currency          = conv tcurr_curr( ls_e1wpb01-belegwaers )
        importing
          factor            = ls_factor
        exceptions
          too_many_decimals = 1
          others            = 2.
      check sy-subrc eq 0.
      data(ls_poskondval_new) = value poskondval( ).
      ls_poskondval_new = ( ( ls_poskondval_val * 100 ) / ls_poskondval_base ) * 10.
      ls_poskondval_new = ls_poskondval_new * ls_factor.
      ls_e1wpb03-kondvalue = ls_poskondval_new.
      ls_edidd_e1wpb03-sdata = ls_e1wpb03.
      append ls_edidd_e1wpb03 to c_interface-output_changed_idoc_segments.
      read table me_edidd assigning <fs_edidd> with key segnum = ls_edidd_e1wpb03-segnum.
      check sy-subrc eq 0.
      <fs_edidd>-sdata = ls_edidd_e1wpb03-sdata.
    endloop.
*LS_VAT_COND
*LS_VAT_COND_BASE
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUBON_IDOC_HANDLER->CONSTRUCTOR
* +-------------------------------------------------------------------------------------------------+
* | [--->] I_INTERFACE                    TYPE        WPUPL_WPUBON01_IDOC
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method constructor.
    me_interface = i_interface.
    me_edidd = i_interface-input_idoc_segments[].
    mo_instance = me.
    select single /aif/t_ffix~fieldvalue into @ls_mwski from /aif/t_ffix as /aif/t_ffix
      where /aif/t_ffix~ns eq @zcl_fi_wpubon_idoc_handler=>c_namespace
        and /aif/t_ffix~fixvaluename eq @zcl_fi_wpubon_idoc_handler=>c_fixvaluename_mwski.
    select  /aif/t_ffix~fixvaluename as fixvaluename , /aif/t_ffix~fieldvalue as kondition into corresponding fields of table @lt_cond_diff from /aif/t_ffix as /aif/t_ffix
      where /aif/t_ffix~ns eq @zcl_fi_wpubon_idoc_handler=>c_namespace
         and /aif/t_ffix~fixvaluename like @zcl_fi_wpubon_idoc_handler=>c_fixvaluename_kondvalue.
    loop at lt_cond_diff assigning field-symbol(<fs_cond_diff>).
      select /aif/t_tfix~fieldvalue into table @<fs_cond_diff>-kondition_diff from /aif/t_tfix as /aif/t_tfix
        where /aif/t_tfix~ns eq @zcl_fi_wpubon_idoc_handler=>c_namespace
          and /aif/t_tfix~fixvaluename eq @<fs_cond_diff>-fixvaluename.
    endloop.
    select single /aif/t_ffix~fieldvalue into @ls_vat_cond from /aif/t_ffix as /aif/t_ffix
    where /aif/t_ffix~ns eq @zcl_fi_wpubon_idoc_handler=>c_namespace
    and /aif/t_ffix~fixvaluename eq @zcl_fi_wpubon_idoc_handler=>c_fixvaluename_vat_cond.
    select single /aif/t_ffix~fieldvalue into @ls_vat_cond_base from /aif/t_ffix as /aif/t_ffix
    where /aif/t_ffix~ns eq @zcl_fi_wpubon_idoc_handler=>c_namespace
    and /aif/t_ffix~fixvaluename eq @zcl_fi_wpubon_idoc_handler=>c_fixvaluename_vat_base.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUBON_IDOC_HANDLER->FREE
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method free.
    free: mo_instance, me_interface, me_edidd.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUBON_IDOC_HANDLER->GET_BKTXK
* +-------------------------------------------------------------------------------------------------+
* | [<-()] R_BKTXT                        TYPE        BKTXT
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method get_bktxk.
    data ls_e1wxx01 type e1wxx01.
    loop at me_edidd into data(ls_edidd) where segnam eq 'E1WXX01'.
      ls_e1wxx01 = ls_edidd-sdata.
      check ls_e1wxx01-fldgrp eq 'AIRPT' and ls_e1wxx01-fldname eq 'RECEIPT'.
      r_bktxt = ls_e1wxx01-fldval.
      exit.
    endloop.
*ZZ1_CUSTOM_DECL_MMI
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Static Public Method ZCL_FI_WPUBON_IDOC_HANDLER=>GET_INSTANCE
* +-------------------------------------------------------------------------------------------------+
* | [<-()] R_INSTANCE                     TYPE REF TO ZCL_FI_WPUBON_IDOC_HANDLER
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method get_instance.
    if mo_instance is bound.
      r_instance = mo_instance.
    endif.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUBON_IDOC_HANDLER->GET_NEXT_E1WPB02
* +-------------------------------------------------------------------------------------------------+
* | [--->] I_POSNR                        TYPE        POSNR
* | [<-()] R_E1WPB02                      TYPE        E1WPB02
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method get_next_e1wpb02.
    data ls_tabix type sy-tabix.
    data ls_counter type sy-tabix.
    ls_tabix = i_posnr.
    loop at me_edidd into data(ls_edidd_e1wpb02) where segnam = c_segnam_e1wpb02.
*    check sy-subrc eq 0.
      ls_counter = ls_counter + 1.
      check ls_counter = ls_tabix.
      r_e1wpb02 = ls_edidd_e1wpb02-sdata.
      exit.
    endloop.
*    data(ls_tabix) = sy-tabix.
*   delete me_edidd index ls_tabix.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUBON_IDOC_HANDLER->GET_XBLNR
* +-------------------------------------------------------------------------------------------------+
* | [<-()] R_XBLNR                        TYPE        XBLNR1
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method get_xblnr.
    r_xblnr = me_xblnr.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUBON_IDOC_HANDLER->SET_XBLNR
* +-------------------------------------------------------------------------------------------------+
* | [--->] I_XBLNR                        TYPE        XBLNR1
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method set_xblnr.
    me_xblnr = i_xblnr.
  endmethod.
ENDCLASS.