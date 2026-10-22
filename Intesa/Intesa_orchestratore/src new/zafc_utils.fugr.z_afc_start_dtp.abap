FUNCTION z_afc_start_dtp.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(IV_DTP) TYPE  RSBKDTPNM
*"  EXPORTING
*"     VALUE(EV_LOGID) TYPE  RSPC_LOGID
*"----------------------------------------------------------------------

  DATA: r_dtp  TYPE REF TO cl_rsbk_dtp.

  CLEAR ev_logid.

  CALL METHOD cl_rsbk_dtp=>factory
    EXPORTING
      " here you have to place the technical name of your dtp
      i_dtp   = iv_dtp      "'DTP_00O2TMFJZKTEKR4OTK4GMPNC8'
    RECEIVING
      r_r_dtp = r_dtp.

  DATA l_r_request TYPE REF TO cl_rsbk_request.

  TRY.
      l_r_request = r_dtp->create_request( ).
    CATCH cx_rs_failed.
**  ZAFC_MSG  014	Errore avvio DTP
      MESSAGE e014(zafc_msg).
      RETURN.
  ENDTRY.


  DATA(lv_reqnr) = l_r_request->get_requid( ).

  " we have to run it in sync-mode (not in Batch)

  l_r_request->set_ctype( rsbc_c_ctype-sync ).

  l_r_request->doit( ).

** Salviamo il numero della request in tabella nel capo ID catena
** Valutare se gestire campo ad hoc
  ev_logid = lv_reqnr.

ENDFUNCTION.
