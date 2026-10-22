CLASS zcl_afc_notification DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    CLASS-METHODS send_mail
      IMPORTING
        !iv_id_transazione TYPE zafc_de_id_transazione OPTIONAL
        !iv_id_task        TYPE zafc_de_taskid OPTIONAL .
  PROTECTED SECTION.
  PRIVATE SECTION.

    CLASS-METHODS add_email_body_line
      IMPORTING
        !iv_id_transazione TYPE zafc_de_id_transazione OPTIONAL
        !iv_id_task        TYPE zafc_de_taskid OPTIONAL
        !iv_messaggio      TYPE char255 OPTIONAL
      CHANGING
        !ct_body           TYPE bcsy_text OPTIONAL .
ENDCLASS.



CLASS ZCL_AFC_NOTIFICATION IMPLEMENTATION.


  METHOD add_email_body_line.
  ENDMETHOD.


  METHOD send_mail.
  ENDMETHOD.
ENDCLASS.
