class ZCL_AFC_TASK definition
  public
  final
  create public .

public section.

  types:
    BEGIN OF ty_predecessor_state,
             zid_step       TYPE zafc_de_stepid,
             zstato_tecnico TYPE zafc_de_stato_tec,
             zstato_logico  TYPE zafc_de_stato_log,
             Z_STEP_ER_TYPE TYPE zAFC_DE_STEP_ER_TYPE,
           END OF ty_predecessor_state .
  types:
    tt_predecessor_state TYPE STANDARD TABLE OF ty_predecessor_state WITH EMPTY KEY .
  types:
    tyr_stato TYPE RANGE OF zafc_de_stato_tec .

  constants CV_TEC_ONHOLD type ZAFC_DE_STATO_TEC value '5' ##NO_TEXT.
  constants CV_TEC_KO type ZAFC_DE_STATO_TEC value '4' ##NO_TEXT.
  constants CV_TEC_OK type ZAFC_DE_STATO_TEC value '3' ##NO_TEXT.
  constants CV_TEC_IP type ZAFC_DE_STATO_TEC value '2' ##NO_TEXT.
  constants CV_TEC_READY type ZAFC_DE_STATO_TEC value '1' ##NO_TEXT.
  constants CV_TEC_NEW type ZAFC_DE_STATO_TEC value '0' ##NO_TEXT.
  constants CV_LOG_ONHOLD type ZAFC_DE_STATO_LOG value '5' ##NO_TEXT.
  constants CV_LOG_COMP_ERR type ZAFC_DE_STATO_LOG value '4' ##NO_TEXT.
  constants CV_LOG_COMP_WRG type ZAFC_DE_STATO_LOG value '3' ##NO_TEXT.
  constants CV_LOG_COMPLETED type ZAFC_DE_STATO_LOG value '2' ##NO_TEXT.
  constants CV_LOG_WIP type ZAFC_DE_STATO_LOG value '1' ##NO_TEXT.
  constants CV_LOG_NEW type ZAFC_DE_STATO_LOG value '0' ##NO_TEXT.
protected section.
private section.
ENDCLASS.



CLASS ZCL_AFC_TASK IMPLEMENTATION.
ENDCLASS.
