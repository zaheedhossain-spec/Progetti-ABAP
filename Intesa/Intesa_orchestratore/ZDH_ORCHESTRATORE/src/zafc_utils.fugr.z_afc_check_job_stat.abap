FUNCTION z_afc_check_job_stat.
*"----------------------------------------------------------------------
*"*"Interfaccia locale:
*"  IMPORTING
*"     VALUE(I_JOBNAME) TYPE  BTCJOB
*"     VALUE(I_JOBCOUNT) TYPE  BTCJOBCNT
*"  EXPORTING
*"     VALUE(E_STATUS) TYPE  ZAFC_DE_STATO_TEC
*"----------------------------------------------------------------------

*--------------------------------------------------------------------*
* Verifica lo stato di esecuzione di un job batch
*
* Il modulo recupera lo stato del job tramite la funzione standard
* BP_JOB_STATUS_GET, utilizzando il nome e il numero del job ricevuti
* in ingresso.
*
* Lo stato del job viene quindi convertito nello stato tecnico previsto
* dall'Orchestratore. Un job terminato correttamente viene mappato
* sullo stato tecnico OK, mentre un job interrotto o sospeso viene
* mappato sullo stato tecnico KO.
*--------------------------------------------------------------------*

** Check Esecuzione job in background

  DATA: lv_status   TYPE tbtcjob-status,
        lv_jobcount TYPE tbtcjob-jobcount,
        lv_jobname  TYPE tbtcjob-jobname.

  CLEAR: e_status,
         lv_jobcount,
         lv_jobname,
         lv_status .

  lv_jobcount = i_jobcount.
  lv_jobname  = i_jobname.
  CALL FUNCTION 'BP_JOB_STATUS_GET'
    EXPORTING
      jobcount                   = lv_jobcount
      jobname                    = lv_jobname
*     READ_ONLY_STATUS           =
    IMPORTING
      status                     = lv_status
*     HAS_CHILD                  =
    EXCEPTIONS
      job_doesnt_exist           = 1
      unknown_error              = 2
      parent_child_inconsistency = 3
      OTHERS                     = 4.
  IF sy-subrc <> 0.
* Implement suitable error handling here
  ENDIF.

  CASE lv_status.
*    WHEN 'P'.
*      preliminary = 'X'.
*    WHEN 'S'.
*      scheduled = 'X'.
*    WHEN 'Y'.
*      ready = 'X'.
*    WHEN 'R'.
*      running = 'X'.
    WHEN 'F'.
      "finished
      e_status = '3'.    "OK
    WHEN 'A'.
      "aborted
      e_status = '4'.    "KO
    WHEN 'Z'.
      "suspended
      e_status = '4'.    "KO
*    WHEN OTHERS.
*      other = 'X'.
      ENDCASE.






    ENDFUNCTION.
