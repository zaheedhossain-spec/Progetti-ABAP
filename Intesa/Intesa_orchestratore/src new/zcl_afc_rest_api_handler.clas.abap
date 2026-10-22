CLASS zcl_afc_rest_api_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_http_extension.
  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES ts_jobdefinition TYPE zafc_api_jobdefinition .
    TYPES:
      tt_jobdefinition TYPE STANDARD TABLE OF ts_jobdefinition WITH EMPTY KEY .
    TYPES ts_parameter TYPE zafc_api_jobparameterdefine .
    TYPES:
      tt_parameter     TYPE STANDARD TABLE OF ts_parameter WITH EMPTY KEY .
    TYPES ts_capabilities TYPE zafc_api_capabilities .
    TYPES ts_job TYPE zafc_api_job .
    TYPES ts_jobcreate TYPE zafc_api_jobcreate .

    CONSTANTS:
      BEGIN OF gc_entity,
        job_definition TYPE string VALUE 'JobDefinition',
        capabilities   TYPE string VALUE 'Capabilities',
        parameters     TYPE string VALUE 'parameters',
        job            TYPE string VALUE 'Job',
      END OF gc_entity .

    METHODS route_request
      IMPORTING
        !server TYPE REF TO if_http_server .
    METHODS handle_get_jobdefinitions
      IMPORTING
        !server TYPE REF TO if_http_server .
    METHODS handle_get_jobdefinition
      IMPORTING
        !iv_name TYPE string
        !server  TYPE REF TO if_http_server .
    METHODS handle_get_job_parameters
      IMPORTING
        !iv_name TYPE string
        !server  TYPE REF TO if_http_server .
    METHODS handle_get_capabilities
      IMPORTING
        !server TYPE REF TO if_http_server .
    METHODS handle_get_job
      IMPORTING
        !iv_name TYPE string
        !server  TYPE REF TO if_http_server .
    METHODS handle_post_job
      IMPORTING
        !server TYPE REF TO if_http_server .
    METHODS send_json_from_data
      IMPORTING
        !i_data      TYPE any
        !iv_mappings TYPE /ui2/cl_json=>name_mappings
        !iv_status   TYPE i
        !server      TYPE REF TO if_http_server .
    METHODS send_error
      IMPORTING
        !iv_status  TYPE i
        !iv_code    TYPE string
        !iv_message TYPE string
        !server     TYPE REF TO if_http_server .
    METHODS map_properties
      IMPORTING
        !iv_entity         TYPE string
      RETURNING
        VALUE(rt_mappings) TYPE /ui2/cl_json=>name_mappings .
    METHODS map_status
      IMPORTING
        !iv_st_log       TYPE zafc_de_stato_log
      RETURNING
        VALUE(rv_st_afc) TYPE string .
    METHODS to_tmstmp
      IMPORTING
        !iv_date         TYPE sy-datum
        !iv_time         TYPE sy-uzeit
      RETURNING
        VALUE(rv_tmstmp) TYPE string .
    METHODS get_version
      IMPORTING
        !iv_jobname       TYPE zafc_de_jobname
      RETURNING
        VALUE(ev_version) TYPE zafc_de_version .
ENDCLASS.



CLASS ZCL_AFC_REST_API_HANDLER IMPLEMENTATION.


  METHOD get_version.

    CLEAR ev_version.
    SELECT SINGLE version INTO ev_version
      FROM zafc_srv_jobdef
     WHERE name = iv_jobname.

  ENDMETHOD.


  METHOD handle_get_capabilities.
    DATA ls_capabilities TYPE ts_capabilities.
    DATA lt_mappings TYPE /ui2/cl_json=>name_mappings.

    ls_capabilities-supportsnotification = abap_true.
    ls_capabilities-applicationurl       = abap_true.

    lt_mappings = map_properties( iv_entity = gc_entity-capabilities ).

    send_json_from_data(
    i_data    = ls_capabilities
    iv_mappings = lt_mappings
    iv_status = 200
    server    = server ).
  ENDMETHOD.


  METHOD handle_get_job.

    DATA: ls_job      TYPE ts_job,
          lt_mappings TYPE /ui2/cl_json=>name_mappings,
          lt_task     TYPE zafc_task_t,
          lr_id       TYPE zcl_afc_db=>tyr_id_transazione.

** ricerca il task in oggetto
    CLEAR: lt_task, lt_task[],
           lr_id, lr_id[].
    lr_id = VALUE #( ( sign = 'I' option = 'EQ' low = iv_name ) ).

    CALL METHOD zcl_afc_db=>get_task_list
      EXPORTING
        ir_id_transazione = lr_id
*       ir_lentity        =
*       ir_stato_log      =
*       ir_periodo        =
*       ir_id_task        =
      RECEIVING
        rt_task           = lt_task.

    READ TABLE lt_task INTO DATA(ls_task) INDEX 1.
    IF sy-subrc NE 0.
**  ZAFC_MSG  036	Task & non trovato
      MESSAGE e036(zafc_msg) WITH iv_name INTO DATA(lv_mex).
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG036'
        iv_message = lv_mex "|Invalid JSON payload: { lx->get_text( ) }|
        server     = server ).
      RETURN.
    ENDIF.

    ls_job-id          = ls_task-zid_transazione.
    ls_job-name        = ls_task-jobname.
    ls_job-referenceid = ls_task-referenceid.
    ls_job-version     = get_version( iv_jobname = ls_task-jobname ).
    ls_job-status      = map_status( iv_st_log = ls_task-zstato_logico ).
    ls_job-createdat   = to_tmstmp( iv_date = ls_task-erdat iv_time = ls_task-erzet ).
    ls_job-createdby   = ls_task-zuser.
*      ls_job-modifiedat  =
*      ls_job-modifiedby  =
*      ls_job-link        =
*      ls_job-startdatetime =
*      ls_job-testrun     =
*      ls_job-erroronlyrun  =

    lt_mappings = map_properties( iv_entity = gc_entity-job ).

    send_json_from_data(
      i_data    = ls_job
      iv_mappings = lt_mappings
      iv_status = 200
      server    = server ).

  ENDMETHOD.


  METHOD handle_get_jobdefinition.
    DATA ls_jobdefinition TYPE ts_jobdefinition.
    DATA lt_mappings TYPE /ui2/cl_json=>name_mappings.

    " TODO: sostituire con la tua logica reale
    SELECT SINGLE * INTO @DATA(ls_jobdef)
      FROM zafc_srv_jobdef
     WHERE name = @iv_name.

    ls_jobdefinition = CORRESPONDING #( ls_jobdef ).

    lt_mappings = map_properties( iv_entity = gc_entity-job_definition ).

    send_json_from_data(
      i_data    = ls_jobdefinition
      iv_mappings = lt_mappings
      iv_status = 200
      server    = server ).
  ENDMETHOD.


  METHOD handle_get_jobdefinitions.
    DATA lt_jobdefinitions TYPE tt_jobdefinition.
    DATA lt_mappings TYPE /ui2/cl_json=>name_mappings.

    SELECT * INTO TABLE @DATA(lt_jobdef)
      FROM zafc_srv_jobdef.

    LOOP AT lt_jobdef INTO DATA(ls_jobdef).

      APPEND VALUE #( name                  = ls_jobdef-name
                      description           = ls_jobdef-description
                      longdescription       = ls_jobdef-longdescription
                      version               = ls_jobdef-version
                      vendorname            = ls_jobdef-vendorname
                      vendorsystem          = ls_jobdef-vendorsystem
                      supportsstartdatetime = ls_jobdef-supportsstartdatetime
                      supportstestrun       = ls_jobdef-supportstestrun
                      supportserroronlyrun  = ls_jobdef-supportserroronlyrun ) TO lt_jobdefinitions.

    ENDLOOP.

    lt_mappings = map_properties( iv_entity = gc_entity-job_definition ).

    send_json_from_data(
      i_data    = lt_jobdefinitions
      iv_mappings = lt_mappings
      iv_status = 200
      server    = server ).
  ENDMETHOD.


  METHOD handle_get_job_parameters.
    DATA lt_parameters TYPE tt_parameter.
    DATA lt_mappings TYPE /ui2/cl_json=>name_mappings.

    SELECT * INTO TABLE @DATA(lt_parm)
      FROM zafc_srv_param
     WHERE jobname = @iv_name.

    LOOP AT lt_parm INTO DATA(ls_parm).

      APPEND VALUE #( name = ls_parm-name
                      jobname = ls_parm-jobname
                      description = ls_parm-description
                      type = ls_parm-type
                      datatype = ls_parm-datatype
                      mappingtype = ls_parm-mappingtype
*                     value =
*                     enumValues =
                      required = ls_parm-required ) TO lt_parameters.

    ENDLOOP.

    lt_mappings = map_properties( iv_entity = gc_entity-parameters ).

    send_json_from_data(
      i_data    = lt_parameters
      iv_mappings = lt_mappings
      iv_status = 200
      server    = server ).
  ENDMETHOD.


  METHOD handle_post_job.

    DATA: lv_id_task       TYPE zafc_de_taskid,
          lv_idtransazione TYPE zafc_de_id_transazione,
          lv_lentity       TYPE bukrs,
          lv_periodo       TYPE zafc_de_periodo,
          lv_referenceid   TYPE zafc_de_referenceid,
          lv_user	         TYPE ad_smtpadr,
          lv_jobname       TYPE zafc_de_jobname,
          lv_body          TYPE string,
          ls_jobcreate     TYPE ts_jobcreate,
          ls_job           TYPE ts_job,
          lt_mappings      TYPE /ui2/cl_json=>name_mappings,
          lt_task          TYPE zafc_task_t,
          lr_id            TYPE zcl_afc_db=>tyr_id_transazione.

    lv_body = server->request->get_cdata( ).

    IF lv_body IS INITIAL.
      MESSAGE e029(zafc_msg) INTO DATA(lv_message).
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG029'
        iv_message = lv_message "'Request body is empty'
        server     = server ).
      RETURN.
    ENDIF.

    TRY.
        /ui2/cl_json=>deserialize(
          EXPORTING
            json = lv_body
          CHANGING
            data = ls_jobcreate ).

      CATCH cx_root INTO DATA(lx).
        MESSAGE e030(zafc_msg) WITH lx->get_text( ) INTO DATA(lv_mex).
        send_error(
          iv_status  = 400
          iv_code    = 'ZAFC_MSG030'
          iv_message = lv_mex "|Invalid JSON payload: { lx->get_text( ) }|
          server     = server ).
        RETURN.
    ENDTRY.

** Crea il task
** Legal Entity
    READ TABLE ls_jobcreate-parameters INTO DATA(ls_param) WITH KEY name = 'CompanyCode'.
    IF sy-subrc EQ 0.
*      lv_lentity = ls_param-value.
      SELECT SINGLE zlentity
        INTO lv_lentity
        FROM zafc_lentity
       WHERE bukrs = ls_param-value.
    ENDIF.
    IF ls_param-value IS INITIAL.
**  ZAFC_MSG  039	Il campo obbligatorio &1 non è stato alimentato
      MESSAGE e039(zafc_msg) WITH 'CompanyCode' INTO lv_message.
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG039'
        iv_message = lv_message
        server     = server ).
      RETURN.
    ENDIF.
    IF lv_lentity IS INITIAL.
**  ZAFC_MSG  041	Non è stato possibile determinare la legal entity per &
      MESSAGE e041(zafc_msg) WITH ls_param-value INTO lv_message.
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG041'
        iv_message = lv_message
        server     = server ).
      RETURN.
    ENDIF.

** Periodo
    READ TABLE ls_jobcreate-parameters INTO ls_param WITH KEY name = 'FiscalYearPeriod'.
    IF sy-subrc EQ 0.
      lv_periodo = ls_param-value.
    ENDIF.
    IF lv_periodo IS INITIAL.
**  ZAFC_MSG  039	Il campo obbligatorio &1 non è stato alimentato
      MESSAGE e039(zafc_msg) WITH 'FiscalYearPeriod' INTO lv_message.
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG039'
        iv_message = lv_message
        server     = server ).
      RETURN.
    ENDIF.

** Task ID
    READ TABLE ls_jobcreate-parameters INTO ls_param WITH KEY name = 'CustomField3'.
    IF sy-subrc EQ 0.
      lv_id_task = ls_param-value.
    ENDIF.
    IF lv_id_task IS INITIAL.
**  ZAFC_MSG  039	Il campo obbligatorio &1 non è stato alimentato
      MESSAGE e039(zafc_msg) WITH 'CustomField3' INTO lv_message.
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG039'
        iv_message = lv_message
        server     = server ).
      RETURN.
    ENDIF.

** User ID
    READ TABLE ls_jobcreate-parameters INTO ls_param WITH KEY name = 'UserResponsible'.
    IF sy-subrc EQ 0.
      lv_user = ls_param-value.
    ENDIF.
    IF lv_user IS INITIAL.
**  ZAFC_MSG  039	Il campo obbligatorio &1 non è stato alimentato
      MESSAGE e039(zafc_msg) WITH 'UserResponsible' INTO lv_message.
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG039'
        iv_message = lv_message
        server     = server ).
      RETURN.
    ENDIF.

    lv_referenceid = ls_jobcreate-referenceid.
    lv_jobname     = ls_jobcreate-name.

    CLEAR lv_idtransazione.
    CALL METHOD zcl_afc_db=>create_task
      EXPORTING
        iv_id_task        = lv_id_task                 " ID Task
        iv_lentity        = lv_lentity                 " Società
        iv_periodo        = lv_periodo                 " Periodo Contabile
        iv_referenceid    = lv_referenceid
        iv_user           = lv_user
        iv_jobname        = lv_jobname                 " Job Name
      IMPORTING
        ev_id_transazione = lv_idtransazione                 " ID transazione
      EXCEPTIONS
        ex_inert_task     = 1                " Errore inserimento nuovo task
        ex_insert_step    = 2                " Errore inserimento Step
        OTHERS            = 3.

    IF sy-subrc <> 0.
**  ZAFC_MSG  040	Non è stato possibile avviare il task
      MESSAGE e040(zafc_msg) INTO lv_message.
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG040'
        iv_message = lv_message
        server     = server ).
      RETURN.
    ENDIF.


** ricerca il task in oggetto
    CLEAR: lt_task, lt_task[],
           lr_id, lr_id[].
    lr_id = VALUE #( ( sign = 'I' option = 'EQ' low = lv_idtransazione ) ).

    CALL METHOD zcl_afc_db=>get_task_list
      EXPORTING
        ir_id_transazione = lr_id
*       ir_lentity        =
*       ir_stato_log      =
*       ir_periodo        =
*       ir_id_task        =
      RECEIVING
        rt_task           = lt_task.

    READ TABLE lt_task INTO DATA(ls_task) INDEX 1.
    IF sy-subrc NE 0.
**  ZAFC_MSG  036	Task & non trovato
      MESSAGE e036(zafc_msg) WITH lv_idtransazione INTO lv_mex.
      send_error(
        iv_status  = 400
        iv_code    = 'ZAFC_MSG036'
        iv_message = lv_mex
        server     = server ).
      RETURN.
    ENDIF.

*    me->handle_get_job(
*      EXPORTING
*        iv_name = ls_task-zid_transazione
*        server  = server
*    ).

** invia la response
    CLEAR ls_job.
    ls_job-id          = ls_task-zid_transazione.
    ls_job-name        = ls_task-jobname.
    ls_job-referenceid = ls_task-referenceid.
    ls_job-version     = get_version( iv_jobname = ls_task-jobname ).
    ls_job-status      = map_status( iv_st_log = ls_task-zstato_logico ).
    ls_job-createdat   = to_tmstmp( iv_date = ls_task-erdat iv_time = ls_task-erzet ).
    ls_job-createdby   = ls_task-zuser.
*      ls_job-modifiedat  =
*      ls_job-modifiedby  =
*      ls_job-link        =
*      ls_job-startdatetime =
*      ls_job-testrun     =
*      ls_job-erroronlyrun  =

    lt_mappings = map_properties( iv_entity = gc_entity-job ).

    send_json_from_data(
      i_data    = ls_job
      iv_mappings = lt_mappings
      iv_status = 201
      server    = server ).

  ENDMETHOD.


  METHOD if_http_extension~handle_request.
    route_request( server ).
  ENDMETHOD.


  METHOD map_properties.
    CASE iv_entity.

      WHEN gc_entity-job.
        rt_mappings = VALUE #(
            ( abap = 'ID'            json = 'ID' )
            ( abap = 'NAME'          json = 'name' )
            ( abap = 'REFERENCEID'   json = 'referenceID' )
            ( abap = 'VERSION'       json = 'version' )
            ( abap = 'STATUS'        json = 'status' )
            ( abap = 'CREATEDAT'     json = 'createdAt' )
            ( abap = 'CREATEDBY'     json = 'createdBy' )
            ( abap = 'MODIFIEDAT'    json = 'modifiedAt' )
            ( abap = 'MODIFIEDBY'    json = 'modifiedBy' )
            ( abap = 'LINK'          json = 'link' )
            ( abap = 'STARTDATETIME' json = 'startDateTime' )
            ( abap = 'TESTRUN'       json = 'testRun' )
            ( abap = 'ERRORONLYRUN'  json = 'errorOnlyRun' ) ).

      WHEN gc_entity-capabilities.
        rt_mappings = VALUE #(
            ( abap = 'SUPPORTSNOTIFICATION' json = 'supportsNotification' )
            ( abap = 'APPLICATIONURL' json = 'applicationUrl' ) ).

      WHEN gc_entity-job_definition.
        rt_mappings = VALUE #(
            ( abap = 'NAME' json = 'name' )
            ( abap = 'DESCRIPTION' json = 'description' )
            ( abap = 'LONGDESCRIPTION' json = 'longDescription' )
            ( abap = 'VERSION' json = 'version' )
            ( abap = 'VENDORNAME' json = 'vendorName' )
            ( abap = 'VENDORSYSTEM' json = 'vendorSystem' )
            ( abap = 'SUPPORTSSTARTDATETIME' json = 'supportsStartDateTime' )
            ( abap = 'SUPPORTSTESTRUN' json = 'supportsTestRun' )
            ( abap = 'SUPPORTSERRORONLYRUN' json = 'supportsErrorOnlyRun' ) ).

      WHEN gc_entity-parameters.
        rt_mappings = VALUE #(
            ( abap = 'NAME'         json = 'name' )
            ( abap = 'JOBNAME'      json = 'jobName' )
            ( abap = 'DESCRIPTION'  json = 'description' )
            ( abap = 'TYPE'         json = 'type' )
            ( abap = 'DATATYPE'     json = 'dataType' )
            ( abap = 'MAPPINGTYPE'  json = 'mappingType' )
            ( abap = 'VALUE'        json = 'value' )
            ( abap = 'ENUMVALUES'   json = 'enumValues' )
            ( abap = 'REQUIRED'     json = 'required' ) ).

      WHEN OTHERS.
    ENDCASE.

  ENDMETHOD.


  METHOD map_status.

    CASE iv_st_log.
      WHEN '0'. "New
        rv_st_afc      = 'requested'.
      WHEN '1'.	"Work in Progress - WIP
        rv_st_afc      = 'running'.
      WHEN '2'.	"Completed
        rv_st_afc      = 'completed'.
      WHEN '3'.	"Completed with warnings
        rv_st_afc      = 'completedWithWarning'.
      WHEN '4'.	"Completed with error
        rv_st_afc      = 'completedWithError'.
      WHEN '5'.	"On-hold.
        rv_st_afc      = 'failed'. "???
      WHEN OTHERS.
    ENDCASE.

  ENDMETHOD.


  METHOD route_request.
    DATA: lv_method TYPE string,
          lv_path   TYPE string,
          lt_parts  TYPE STANDARD TABLE OF string WITH EMPTY KEY.

    lv_method = server->request->get_header_field( '~request_method' ).
    lv_path   = server->request->get_header_field( '~path_info' ).

    SPLIT lv_path AT '/' INTO TABLE lt_parts.
    DELETE lt_parts WHERE table_line IS INITIAL.

    " GET /jobdefinition list
    IF lv_method = 'GET'
       AND lines( lt_parts ) = 1
       AND lt_parts[ 1 ] = gc_entity-job_definition.

      handle_get_jobdefinitions( server ).
      RETURN.
    ENDIF.

    " GET /jobdefinition/{name}
    IF lv_method = 'GET'
       AND lines( lt_parts ) = 2
       AND lt_parts[ 1 ] = gc_entity-job_definition.

      handle_get_jobdefinition(
        iv_name = lt_parts[ 2 ]
        server  = server ).
      RETURN.
    ENDIF.

    " GET /jobdefinition/{name}/parameters
    IF lv_method = 'GET'
       AND lines( lt_parts ) = 3
       AND lt_parts[ 1 ] = gc_entity-job_definition
       AND lt_parts[ 3 ] = gc_entity-parameters.

      handle_get_job_parameters(
        iv_name = lt_parts[ 2 ]
        server  = server ).
      RETURN.
    ENDIF.

    " GET /capabilities
    IF lv_method = 'GET'
       AND lines( lt_parts ) = 1
       AND lt_parts[ 1 ] = gc_entity-capabilities.

      handle_get_capabilities( server ).
      RETURN.
    ENDIF.

    " GET /Job/{ID}
    IF lv_method = 'GET'
       AND lines( lt_parts ) = 2
       AND lt_parts[ 1 ] = gc_entity-job.

      handle_get_job(
        iv_name = lt_parts[ 2 ]
        server  = server ).
      RETURN.
    ENDIF.

    " POST /Job
    IF lv_method = 'POST'
       AND lines( lt_parts ) = 1
       AND lt_parts[ 1 ] = gc_entity-job.

      handle_post_job( server  = server ).
      RETURN.
    ENDIF.

    MESSAGE e031(zafc_msg) INTO DATA(lv_message).
    send_error(
      iv_status  = 404
      iv_code    = 'ZAFC_MSG031'
      iv_message = lv_message "'Endpoint not found'
      server     = server ).

  ENDMETHOD.


  METHOD send_error.
    TYPES: BEGIN OF ty_error,
             code  TYPE string,
             error TYPE string,
           END OF ty_error.

    DATA: ls_error TYPE ty_error,
          lv_json  TYPE string.

    ls_error-code  = iv_code.
    ls_error-error = iv_message.

    /ui2/cl_json=>serialize(
      EXPORTING
        data        = ls_error
        pretty_name = /ui2/cl_json=>pretty_mode-none
      RECEIVING
        r_json      = lv_json ).

    server->response->set_status( code = iv_status reason = '' ).
    server->response->set_content_type( 'application/json' ).
    server->response->set_cdata( lv_json ).
  ENDMETHOD.


  METHOD send_json_from_data.
    DATA lv_json TYPE string.

    /ui2/cl_json=>serialize(
      EXPORTING
        data        = i_data
        pretty_name = /ui2/cl_json=>pretty_mode-none
        name_mappings = iv_mappings
      RECEIVING
        r_json      = lv_json ).

    server->response->set_status( code = iv_status reason = '' ).
    server->response->set_content_type( 'application/json' ).
    server->response->set_cdata( lv_json ).
  ENDMETHOD.


  METHOD to_tmstmp.

    rv_tmstmp = |{ iv_date(4) }-{ iv_date+4(2) }-{ iv_date+6(2) }T{ iv_time(2) }:{ iv_time+2(2) }:{ iv_time+4(2) }Z|.

  ENDMETHOD.
ENDCLASS.
