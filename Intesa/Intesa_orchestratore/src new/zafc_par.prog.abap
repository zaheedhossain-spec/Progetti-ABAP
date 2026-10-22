*&---------------------------------------------------------------------*
*& Report ZAFC_PAR
*&---------------------------------------------------------------------*
*&  SIMGH : Customizing Orchestratore
*&---------------------------------------------------------------------*
REPORT zafc_par.

CONSTANTS: c_id   TYPE ttree-id VALUE '005056A396191FD1AE849EFED336C91D'.

CALL FUNCTION 'STREE_EXTERNAL_EDIT'
  EXPORTING
    structure_id = c_id
*   LANGUAGE     = SY-LANGU
*   EDIT_STRUCTURE              = 'X'
*   NO_COMMIT_WORK              = 'X'
*   USE_REMOTE_CONNECTION       = ' '
*   RFC_DESTINATION             = 'NONE'
*   ACTIVITY     = 'E'
*   POSITION_ON_NODE            =
*   ID_FOR_USE_AS_FILTER        =
*   NO_TRANSPORT_CHECK          = ' '
* IMPORTING
*   MESSAGE      =
* TABLES
*   USER_PARAMETERS             =
  .
