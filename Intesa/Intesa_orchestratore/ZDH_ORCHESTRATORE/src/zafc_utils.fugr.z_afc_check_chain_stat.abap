FUNCTION z_afc_check_chain_stat.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(I_CHAIN) TYPE  RSPC_CHAIN
*"     VALUE(I_LOGID) TYPE  RSPC_LOGID
*"  EXPORTING
*"     VALUE(E_STATUS) TYPE  ZAFC_DE_STATO_TEC
*"----------------------------------------------------------------------

*--------------------------------------------------------------------*
* Verifica lo stato di esecuzione di una process chain BW
*
* Il modulo recupera lo stato della process chain tramite la funzione
* standard RSPC_API_CHAIN_GET_STATUS, utilizzando il nome della chain
* e l'identificativo del relativo log.
*
* Lo stato restituito da BW viene convertito nello stato tecnico
* previsto dall'Orchestratore. Gli stati corrispondenti a un errore,
* a un'interruzione o a un errore del job vengono mappati sullo stato
* tecnico KO.
*--------------------------------------------------------------------*

** Check Stato esecuzione catena BW
  DATA: lv_status TYPE rspc_state.

  CLEAR lv_status.
  CALL FUNCTION 'RSPC_API_CHAIN_GET_STATUS'
    EXPORTING
      i_chain  = i_chain
      i_logid  = i_logid
*     I_DONT_UPDATE        =
*     I_DONT_POLL          =
    IMPORTING
      e_status = lv_status
*     E_MANUAL_ABORT       =
*     E_MESSAGE            =
*     E_S_MESSAGE          =
    .

  CASE lv_status.
    WHEN 'Y'.	"Pronto
    WHEN 'R'.	"Errore/i
      e_status = '4'.
    WHEN 'G'.	"OK
      e_status = '3'.
    WHEN 'F'.	"Termin.
      e_status = '4'.   "????
    WHEN 'A'.	"Attivo
    WHEN 'X'.	"Interrotto
      e_status = '4'.
    WHEN 'P'.	"Pianificato
    WHEN 'S'.	"Saltato
    WHEN 'Q'.	"Rilasciato
    WHEN ' '. "Non definito
    WHEN 'J'.	"Errore job
      e_status = '4'.
  ENDCASE.


ENDFUNCTION.
