class ZCL_RECN_CONTRACT_PC definition
  public
  final
  create public .

public section.

  interfaces IF_BADI_INTERFACE .
  interfaces IF_EX_RECN_CONTRACT .
protected section.
private section.
ENDCLASS.



CLASS ZCL_RECN_CONTRACT_PC IMPLEMENTATION.


  METHOD if_ex_recn_contract~substitute.

    DATA: lt_cn_detail  TYPE bapi_re_t_term_oa_int,
          et_object_rel TYPE bapi_re_t_object_rel_int,
          es_contract   TYPE bapi_re_contract_int,
          lt_prctr      TYPE bapi_re_t_term_oa_intc,
          lv_kostl      TYPE kostl.

    "Lettura dettagli contratto
    CALL FUNCTION 'API_RE_CN_GET_DETAIL'
      EXPORTING
        io_object              = io_object
      IMPORTING
        et_term_org_assignment = lt_cn_detail
        et_object_rel          = et_object_rel
        es_contract            = es_contract
      EXCEPTIONS
        error                  = 1
        OTHERS                 = 2.
    IF sy-subrc EQ 0.
      "Reperimento del CdC
      READ TABLE et_object_rel ASSIGNING FIELD-SYMBOL(<fs_object_rel>) WITH KEY objtypecn = 'KS'.
      IF sy-subrc EQ 0.
        CLEAR lv_kostl.
        lv_kostl = <fs_object_rel>-objidcn+5.
        "Reperimento del PC
        SELECT SINGLE prctr
          FROM ztco_rl_contract
            INTO @DATA(lv_prctr)
              WHERE bukrs EQ @es_contract-bukrs
                AND kostl EQ @lv_kostl.
        IF sy-subrc EQ 0.
          MOVE-CORRESPONDING lt_cn_detail TO lt_prctr.
          LOOP AT lt_prctr ASSIGNING FIELD-SYMBOL(<fs_prctr>).
            <fs_prctr>-changeind = 'U'.
            <fs_prctr>-prctr = lv_prctr.
          ENDLOOP.
          "Sostituzione del PC nel contratto
          CALL FUNCTION 'API_RE_CN_CHANGE'
            EXPORTING
              io_object              = io_object
              it_term_org_assignment = lt_prctr
            EXCEPTIONS
              error                  = 1
              OTHERS                 = 2.
          IF sy-subrc <> 0.
            "Implement suitable error handling here
          ELSE.
*            COMMIT WORK.
          ENDIF.
        ENDIF.
      ELSE.

        READ TABLE et_object_rel ASSIGNING <fs_object_rel> WITH KEY objtypecn = 'J4'.
        IF sy-subrc EQ 0.
          CLEAR: lv_kostl,
                 lv_prctr.
          lv_kostl = <fs_object_rel>-acctobjnr+6.
          "Reperimento del PC
          SELECT SINGLE prctr
            FROM ztco_rl_contract
              INTO @lv_prctr
                WHERE bukrs EQ @es_contract-bukrs
                  AND kostl EQ @lv_kostl.
          IF sy-subrc EQ 0.
            MOVE-CORRESPONDING lt_cn_detail TO lt_prctr.
            LOOP AT lt_prctr ASSIGNING <fs_prctr>.
              <fs_prctr>-changeind = 'U'.
              <fs_prctr>-prctr = lv_prctr.
            ENDLOOP.
            "Sostituzione del PC nel contratto
            CALL FUNCTION 'API_RE_CN_CHANGE'
              EXPORTING
                io_object              = io_object
                it_term_org_assignment = lt_prctr
              EXCEPTIONS
                error                  = 1
                OTHERS                 = 2.
            IF sy-subrc <> 0.
              "Implement suitable error handling here
            ELSE.
*              COMMIT WORK.
            ENDIF.
          ENDIF.
        ELSE.
          DATA: r_bukrs_prctr_free TYPE RANGE OF bukrs.
          SELECT 'I' AS sign, 'EQ' AS option, valfrom AS low
            FROM setleaf
              INTO TABLE @r_bukrs_prctr_free
                WHERE setclass = '0000'
                  AND subclass = @space
                  AND setname  = 'BUKRS_PRCTR_FREE'.
          IF es_contract-bukrs IN r_bukrs_prctr_free AND r_bukrs_prctr_free[] IS NOT INITIAL.
            IF lt_cn_detail[ 1 ]-prctr IS INITIAL.
              MOVE-CORRESPONDING lt_cn_detail TO lt_prctr.
              SELECT SINGLE prctr
                FROM cepc_bukrs
                    WHERE bukrs EQ @es_contract-bukrs
                      AND ( left( prctr, 2 ) = @es_contract-bukrs+2(2)
                         OR left( prctr, 1 ) = 'M'
                         OR left( prctr, 1 ) = 'S')
                          INTO @lv_prctr.
              IF sy-subrc EQ 0.
                LOOP AT lt_prctr ASSIGNING <fs_prctr>.
                  <fs_prctr>-changeind = 'U'.
                  <fs_prctr>-prctr = lv_prctr.
                ENDLOOP.
                "Sostituzione del PC nel contratto
                CALL FUNCTION 'API_RE_CN_CHANGE'
                  EXPORTING
                    io_object              = io_object
                    it_term_org_assignment = lt_prctr
                  EXCEPTIONS
                    error                  = 1
                    OTHERS                 = 2.
                IF sy-subrc <> 0.
                  "Implement suitable error handling here
                ELSE.
*                  COMMIT WORK.
                ENDIF.
              ENDIF.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.

  ENDMETHOD.


  method IF_EX_RECN_CONTRACT~AFTER_DELETE.
  endmethod.


  method IF_EX_RECN_CONTRACT~AFTER_OBJECT_REL_CHANGE.
  endmethod.


  method IF_EX_RECN_CONTRACT~AFTER_STORE.
  endmethod.


  method IF_EX_RECN_CONTRACT~BEFORE_DELETE.
  endmethod.


  method IF_EX_RECN_CONTRACT~CHANGE_FM_DOCUMENT_DATA.
  endmethod.


  method IF_EX_RECN_CONTRACT~CHECK_ALL.
  endmethod.


  method IF_EX_RECN_CONTRACT~GET_BEHAVIOR_CONTEXT.
  endmethod.


  method IF_EX_RECN_CONTRACT~GET_NUMBER.
  endmethod.
ENDCLASS.
