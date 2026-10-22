class ZCL_AFC_QUERY definition
  public
  final
  create public .

public section.

  class-methods READ_QUERY_FROM_TABLE .
  class-methods EXEC_QUERY .
protected section.
private section.

  class-methods READ_QUERY_FROM_SO10 .
  class-methods DYNAMIC_SUBSTITUTION_QUERY .
ENDCLASS.



CLASS ZCL_AFC_QUERY IMPLEMENTATION.


  method DYNAMIC_SUBSTITUTION_QUERY.
  endmethod.


  METHOD exec_query.

    DATA lo_res  TYPE REF TO cl_sql_result_set.
    DATA lt_output TYPE TABLE OF zafc_query.
    DATA lv_sql TYPE string.
    DATA lv_query TYPE string.
    TRY.

        DATA(lo_conn) = cl_sql_connection=>get_connection( ).
        DATA(lv_db)   = lo_conn->get_dbms( ).
        DATA(lo_stmt) = lo_conn->create_statement( ).
        CLEAR lt_output.

        lv_sql = lv_query.

        lo_res = lo_stmt->execute_query( lv_sql ).      "Esegue la query SQL
        lo_res->set_param_table( REF #( lt_output ) ).  "Collega una tabella interna ABAP al result è solo un mapping.
        lo_res->next_package( ).
        lo_conn->commit( ).
        lo_conn->close( ).

      CATCH cx_sql_exception INTO DATA(lx_exc).
        WRITE: / lx_exc->get_text( ).
    ENDTRY.

  ENDMETHOD.


  method READ_QUERY_FROM_SO10.
  endmethod.


  method READ_QUERY_FROM_TABLE.
  endmethod.
ENDCLASS.
