class ZCL_FI_WPUTAB_IDOC_HANDLER definition
  public
  final
  create public .

public section.

  methods CONSTRUCTOR
    importing
      !I_INTERFACE type WPUPL_WPUBON01_IDOC .
  class-methods GET_INSTANCE
    returning
      value(R_INSTANCE) type ref to ZCL_FI_WPUTAB_IDOC_HANDLER .
  methods GET_NEXT_E1WPZ02
    importing
      !I_DELETE type XFELD
      !I_KSCHL type KSCHL
    exporting
      !E_E1WPZ01 type E1WPZ01
    returning
      value(R_E1WPZ02) type E1WPZ02 .
  methods FREE .
  methods CHANGE_IDOC_DATA
    changing
      !C_INTERFACE type WPUPL_WPUBON01_IDOC
    returning
      value(R_MESSAGES) type WPUPL_ERROR_MESSAGES .
  methods IS_RETURN
    returning
      value(RETURN) type XFELD .
protected section.
private section.

  types:
    TY_TABIX_RANGE TYPE RANGE OF sytabix .

  constants C_FIXVALUENAME_RETURN type /AIF/FIXVALUENAME value 'RETURN' ##NO_TEXT.
  constants C_RETURN_FIELDNAME type POSFLDNAM value 'RETURN' ##NO_TEXT.
  class-data MO_INSTANCE type ref to ZCL_FI_WPUTAB_IDOC_HANDLER .
  data ME_INTERFACE type WPUPL_WPUBON01_IDOC .
  data ME_EDIDD type IDOC_DATA .
  constants C_SEGNAM_E1WPZ02 type EDI_SEGNAM value 'E1WPZ02' ##NO_TEXT.
  constants C_SEGNAM_E1WPZ01 type EDI_SEGNAM value 'E1WPZ01' ##NO_TEXT.
  data ME_E1WPZ02_TABIX type TY_TABIX_RANGE .
  constants C_SEGNAM_E1WXX01 type EDI_SEGNAM value 'E1WXX01' ##NO_TEXT.
  constants C_NAMESPACE type /AIF/NS value 'CEGI_I' ##NO_TEXT.
ENDCLASS.



CLASS ZCL_FI_WPUTAB_IDOC_HANDLER IMPLEMENTATION.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUTAB_IDOC_HANDLER->CHANGE_IDOC_DATA
* +-------------------------------------------------------------------------------------------------+
* | [<-->] C_INTERFACE                    TYPE        WPUPL_WPUBON01_IDOC
* | [<-()] R_MESSAGES                     TYPE        WPUPL_ERROR_MESSAGES
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method change_idoc_data.
    data(ls_e1wpz02) = value e1wpz02( ).
    data(ls_val) = value /aif/param_val( ).
    data(ls_subrc) = value sysubrc( ).
    loop at c_interface-input_idoc_segments into data(ls_edidd) where segnam eq 'E1WPZ02'.
      ls_e1wpz02 = ls_edidd-sdata.
      clear ls_val.
      call method /aif/cl_custom_function=>get_vmap_value
        exporting
          iv_str1               = conv string( c_interface-input_idoc_control-sndprn )
          iv_str2               = conv string( ls_e1wpz02-zahlart )
*         iv_str3               =)
*         iv_str4               =
*         iv_str5               =
          iv_vmapns             = 'CEGI_I'
          iv_vmapname           = 'ZAHLART'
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
        ls_e1wpz02-zahlart = ls_val.
      endif.
      clear ls_val.
      ls_edidd-sdata = ls_e1wpz02.
      append ls_edidd to c_interface-output_changed_idoc_segments.
      read table me_edidd assigning field-symbol(<fs_edidd>) with key segnum = ls_edidd-segnum.
      check sy-subrc eq 0.
      <fs_edidd>-sdata = ls_edidd-sdata.
    endloop.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUTAB_IDOC_HANDLER->CONSTRUCTOR
* +-------------------------------------------------------------------------------------------------+
* | [--->] I_INTERFACE                    TYPE        WPUPL_WPUBON01_IDOC
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method constructor.
    me_interface = i_interface.
    me_edidd = i_interface-input_idoc_segments[].
    mo_instance = me.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUTAB_IDOC_HANDLER->FREE
* +-------------------------------------------------------------------------------------------------+
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method free.
    free: mo_instance, me_interface, me_edidd, me_e1wpz02_tabix.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Static Public Method ZCL_FI_WPUTAB_IDOC_HANDLER=>GET_INSTANCE
* +-------------------------------------------------------------------------------------------------+
* | [<-()] R_INSTANCE                     TYPE REF TO ZCL_FI_WPUTAB_IDOC_HANDLER
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method get_instance.
    if mo_instance is bound.
      r_instance = mo_instance.
    endif.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUTAB_IDOC_HANDLER->GET_NEXT_E1WPZ02
* +-------------------------------------------------------------------------------------------------+
* | [--->] I_DELETE                       TYPE        XFELD
* | [--->] I_KSCHL                        TYPE        KSCHL
* | [<---] E_E1WPZ01                      TYPE        E1WPZ01
* | [<-()] R_E1WPZ02                      TYPE        E1WPZ02
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method get_next_e1wpz02.
    read table me_edidd into data(ls_edidd_e1wpz01) with key segnam = c_segnam_e1wpz01.
    check sy-subrc eq 0.
    data(ls_tabix) = sy-tabix.

*    loop at me_edidd from ls_tabix into data(ls_edidd_e1wpz02) where segnam eq c_segnam_e1wpz02.
    loop at me_edidd into data(ls_edidd_e1wpz02) where segnam eq c_segnam_e1wpz02
                                                   and psgnum eq ls_edidd_e1wpz01-segnum.
      if i_delete is initial and me_e1wpz02_tabix is not initial.
        check not sy-tabix in me_e1wpz02_tabix.
      endif.
      data(ls_e1wpz02) = value e1wpz02( ).
      ls_e1wpz02 = ls_edidd_e1wpz02-sdata.
      if not i_kschl is initial.
        check ls_e1wpz02-zahlart eq i_kschl.
      endif.
      append value #( low = sy-tabix option = 'EQ' sign = 'I' ) to me_e1wpz02_tabix.
*      me_e1wpz02_tabix = sy-tabix.
      r_e1wpz02 = ls_edidd_e1wpz02-sdata.
      e_e1wpz01 = ls_edidd_e1wpz01-sdata.
      exit.
    endloop.
    if not i_delete is initial.
      delete me_edidd index ls_tabix.
      clear me_e1wpz02_tabix.
    endif.
  endmethod.


* <SIGNATURE>---------------------------------------------------------------------------------------+
* | Instance Public Method ZCL_FI_WPUTAB_IDOC_HANDLER->IS_RETURN
* +-------------------------------------------------------------------------------------------------+
* | [<-()] RETURN                         TYPE        XFELD
* +--------------------------------------------------------------------------------------</SIGNATURE>
  method is_return.
    data(ls_e1wxx01) = value e1wxx01( ).
    return = abap_false.
    loop at me_edidd into data(ls_edidd) where segnam eq c_segnam_e1wxx01.
      ls_e1wxx01 = ls_edidd-sdata.
      check ls_e1wxx01-fldgrp eq '00000' and ls_e1wxx01-fldname = c_return_fieldname.
*       and ls_e1wxx01-fldval = 'R'.
      select single @abap_true into @data(ls_exists) from /aif/t_tfix as /aif/t_tfix
        where /aif/t_tfix~ns eq @c_namespace
          and /aif/t_tfix~fixvaluename eq @c_fixvaluename_return.
      if not ls_exists is initial.
        return = abap_true.
        exit.
      endif.
    endloop.
  endmethod.
ENDCLASS.