FUNCTION z_afc_check_papm_run_stat.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(I_JOBNAME) TYPE  BTCJOB
*"     VALUE(I_JOBCOUNT) TYPE  BTCJOBCNT
*"  EXPORTING
*"     VALUE(E_STATUS) TYPE  ZAFC_DE_STATO_TEC
*"----------------------------------------------------------------------

*--------------------------------------------------------------------*
* Verifica lo stato di esecuzione di un run PaPM
*
* Il modulo verifica inizialmente lo stato del job associato al run
* tramite Z_AFC_CHECK_JOB_STAT.
*
* Se il job è terminato correttamente, viene recuperato il run PaPM
* corrispondente dalla tabella ZAFC_PAPM_RUN. L'esito finale viene
* determinato in base allo stato del run:
*   - stato OK: stato tecnico AFC OK;
*   - stato diverso da OK o run non trovato: stato tecnico AFC KO.
*
* Se il job risulta terminato con errore, il relativo stato tecnico
* viene restituito direttamente.
*--------------------------------------------------------------------*

  DATA: lv_status TYPE zafc_de_stato_tec.

* Check esecuzione run PaPM
  CLEAR: lv_status,
         e_status.

  CALL FUNCTION 'Z_AFC_CHECK_JOB_STAT'
    EXPORTING
      i_jobname  = i_jobname
      i_jobcount = i_jobcount
    IMPORTING
      e_status   = lv_status.

  CASE lv_status.
    WHEN '3'.   "job OK
      SELECT SINGLE * INTO @DATA(ls_run)
        FROM zafc_papm_run
       WHERE jobcount = @i_jobcount
         AND jobname  = @i_jobname.
      IF sy-subrc EQ 0.
        IF ls_run-run_state = 'OK'.
          "esecuzione OK
          e_status = '3'.

        ELSE.
          "esecuzione KO
          e_status = '4'.
        ENDIF.
      ELSE.
        e_status = '4'.
      ENDIF.

    WHEN '4'.   "job KO
      e_status = lv_status.

    WHEN OTHERS.

  ENDCASE.



ENDFUNCTION.
