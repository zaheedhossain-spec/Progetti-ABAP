*---------------------------------------------------------------------*
*       FORM U943                                                     *
*---------------------------------------------------------------------*
* Check date for different time zone                                  *
*---------------------------------------------------------------------*
FORM u943 USING b_result.

  DATA: lv_central_datum     TYPE sy-datum,
        lv_datum             TYPE sy-datum,
        lv_check_datum_budat TYPE sy-datum,
        lv_check_datum_bldat TYPE sy-datum,
        lv_central_uzeit     TYPE sy-uzeit,
        lv_uzeit             TYPE sy-uzeit,
        lv_check_uzeit_budat TYPE sy-uzeit,
        lv_check_uzeit_bldat TYPE sy-uzeit,
        lv_timezone          TYPE timezone,
        lv_central_timestamp TYPE tzntstmps,
        lv_timestamp_budat   TYPE tzntstmps,
        lv_timestamp_bldat   TYPE tzntstmps.

  b_result = b_true.

  IF bkpf-awtyp = 'VBRK'.

    SELECT SINGLE vtwiv
      FROM likp
        WHERE vbeln = @bkpf-xblnr(10)
          INTO @DATA(lv_vtwiv).

*  IF bkpf-bvorg IS INITIAL OR bkpf-xblnr.
    IF lv_vtwiv IS NOT INITIAL AND lv_vtwiv <> 'IC'.
* 1 - retrieve system date and time
      CALL FUNCTION '/BDL/_GET_CENTRAL_TIMESTAMP'
        IMPORTING
          tag     = lv_central_datum
          uhrzeit = lv_central_uzeit.

* 2 - retrieve system timezone
      CALL FUNCTION 'GET_SYSTEM_TIMEZONE'
        IMPORTING
          timezone            = lv_timezone
        EXCEPTIONS
          customizing_missing = 1
          OTHERS              = 2.

* 3 - convert into timestamp
      CALL FUNCTION 'CONVERT_INTO_TIMESTAMP'
        EXPORTING
          i_datlo     = lv_central_datum
          i_timlo     = lv_central_uzeit
          i_tzone     = lv_timezone
        IMPORTING
          e_timestamp = lv_central_timestamp.

      SELECT SINGLE a~time_zone
        FROM adrc AS a
          INNER JOIN t001 AS t ON t~adrnr = a~addrnumber
            INTO @DATA(lv_time_zone)
              WHERE t~bukrs = @bkpf-bukrs.

* 4 - retrieve date from timestamp
      CALL FUNCTION 'IB_CONVERT_FROM_TIMESTAMP'
        EXPORTING
          i_timestamp = lv_central_timestamp
          i_tzone     = lv_time_zone
        IMPORTING
          e_datlo     = lv_datum
          e_timlo     = lv_uzeit.

* 7 - Validation control: New posting date <= New system date
      IF bkpf-budat > lv_datum OR bkpf-bldat > lv_datum .
        b_result = b_false.
      ELSE.
        b_result = b_true.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFORM.                                                    "U943
