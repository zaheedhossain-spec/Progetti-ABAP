*&---------------------------------------------------------------------*
*& Report ZAFC_DASHBOARD
*&---------------------------------------------------------------------*
*& Visualizza e monitora gli step.
*&
*& Il report recupera i dati tramite FETCH_DATA una Join con la tabella dei task, degli step e della cust e
*& avvia la schermata principale dell'ALV e consente di modificare manualmente gli stati logici
*& e tecnici degli step tramite il bottone cambia stato.
*&---------------------------------------------------------------------*
REPORT zafc_dashboard.

INCLUDE zafc_dashboard_top.
INCLUDE zafc_dashboard_sel.
INCLUDE zafc_dashboard_class.
INCLUDE zafc_dashboard_form.

START-OF-SELECTION.

  PERFORM fetch_data.

  CALL SCREEN 100.

END-OF-SELECTION.
