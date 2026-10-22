FUNCTION z_afc_check_dtp_stat.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(I_LOGID) TYPE  RSPC_LOGID
*"  EXPORTING
*"     VALUE(E_STATUS) TYPE  ZAFC_DE_STATO_TEC
*"----------------------------------------------------------------------

*--------------------------------------------------------------------*
* Verifica lo stato di esecuzione di una process DTP
*
* Il modulo recupera lo stato della DTP tramite la classe
* standard CL_RSBK_REQUEST, utilizzando l'ID della request.
*
* Lo stato restituito da BW viene convertito nello stato tecnico
* previsto dall'Orchestratore. Gli stati corrispondenti a un errore,
* a un'interruzione o a un errore del job vengono mappati sullo stato
* tecnico KO.
*--------------------------------------------------------------------*

  DATA: lo_request TYPE REF TO cl_rsbk_request,
        lv_tsn     TYPE rspm_tsn,
        lv_ustate  TYPE rsbkustate.

  CLEAR: e_status, lv_tsn.

  lv_tsn = i_logid.    "appoggiato nel campo del chain ID

  TRY.
      " 1. Il metodo di istanziazione corretto per riprendere una richiesta esistente dal DB
      CALL METHOD cl_rsbk_request=>create_from_db
        EXPORTING
          i_requid    = lv_tsn
        RECEIVING
          r_r_request = lo_request.

      " 2. Lettura dello stato di aggiornamento (USTATE) tramite l'interfaccia corretta
      IF lo_request IS BOUND.
        lv_ustate = lo_request->get_ustate(
*                      i_bypass_buffer = rs_c_false
                    ).

        " Valori di lv_ustate:
        CASE lv_ustate.
            " '0' = Nuova / Non elaborata
          WHEN '0'.
            " '1' = Attiva / In esecuzione
          WHEN '1'.
            " '2' = Terminata con successo (Verde)
            e_status = '3'.
          WHEN '2'.
            " '3' = Terminata con errori (Rosso)
            e_status = '4'.
          WHEN '3'.
            " '4' = Abortita / Cancellata
          WHEN '4'.
            e_status = '4'.

        ENDCASE.

      ENDIF.

    CATCH cx_rs_not_found.
      " Gestione nel caso in cui il Request ID non esista a sistema
  ENDTRY.

ENDFUNCTION.
