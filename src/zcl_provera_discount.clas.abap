CLASS zcl_provera_discount DEFINITION PUBLIC FINAL CREATE PRIVATE.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_result,
        gross_amount    TYPE decfloat34,
        discount_rate   TYPE decfloat34,
        discount_amount TYPE decfloat34,
        net_amount      TYPE decfloat34,
      END OF ty_result.
    "! Calculates a discount for monetary amounts with two decimal places.
    "! Rejects raw amounts below zero or above GC_MAX_AMOUNT before rounding.
    "! Rounds gross and discount amounts to two decimals using HALF_UP.
    "! The normalized gross determines the rate, starting at 0% below 1000,
    "! 5% from 1000 to below 5000, 10% from 5000 to below 10000,
    "! and 15% from 10000 through GC_MAX_AMOUNT.
    "! @parameter iv_amount | Raw amount before normalization
    "! @parameter rs_result | Discount rate in percentage points (5 means 5%).
    "!   Net equals gross minus the rounded discount, so net plus discount equals gross.
    "! @raising zcx_provera_invalid_amount | Invalid amount or arithmetic failure
    CLASS-METHODS calculate
      IMPORTING iv_amount TYPE decfloat34
      RETURNING VALUE(rs_result) TYPE ty_result
      RAISING zcx_provera_invalid_amount.

  PRIVATE SECTION.
    CONSTANTS gc_max_amount TYPE decfloat34 VALUE '999999999999.99'.
    CONSTANTS gc_decimals TYPE i VALUE 2.
    CONSTANTS gc_percent_base TYPE decfloat34 VALUE '100'.
    CONSTANTS gc_threshold_5 TYPE decfloat34 VALUE '1000'.
    CONSTANTS gc_threshold_10 TYPE decfloat34 VALUE '5000'.
    CONSTANTS gc_threshold_15 TYPE decfloat34 VALUE '10000'.
    CONSTANTS gc_rate_0 TYPE decfloat34 VALUE '0'.
    CONSTANTS gc_rate_5 TYPE decfloat34 VALUE '5'.
    CONSTANTS gc_rate_10 TYPE decfloat34 VALUE '10'.
    CONSTANTS gc_rate_15 TYPE decfloat34 VALUE '15'.
    CLASS-METHODS determine_rate
      IMPORTING iv_gross TYPE decfloat34
      RETURNING VALUE(rv_rate) TYPE decfloat34.
    CLASS-METHODS round_amount
      IMPORTING iv_amount TYPE decfloat34
      RETURNING VALUE(rv_amount) TYPE decfloat34
      RAISING cx_sy_arithmetic_error.
ENDCLASS.

CLASS zcl_provera_discount IMPLEMENTATION.
  METHOD calculate.
    TRY.
        IF iv_amount < 0.
          RAISE EXCEPTION TYPE zcx_provera_invalid_amount
            EXPORTING iv_amount = iv_amount
                      iv_reason = zcx_provera_invalid_amount=>negative.
        ENDIF.

        IF iv_amount > gc_max_amount.
          RAISE EXCEPTION TYPE zcx_provera_invalid_amount
            EXPORTING iv_amount = iv_amount
                      iv_reason = zcx_provera_invalid_amount=>out_of_range
                      iv_limit  = gc_max_amount.
        ENDIF.
        rs_result-gross_amount = round_amount( iv_amount ).
        " Guard the gross limit if rounding rules or precision change.
        IF rs_result-gross_amount > gc_max_amount.
          RAISE EXCEPTION TYPE zcx_provera_invalid_amount
            EXPORTING iv_amount = iv_amount
                      iv_reason = zcx_provera_invalid_amount=>out_of_range
                      iv_limit  = gc_max_amount.
        ENDIF.

        rs_result-discount_rate = determine_rate( rs_result-gross_amount ).
        rs_result-discount_amount = round_amount(
          rs_result-gross_amount * rs_result-discount_rate / gc_percent_base ).
        rs_result-net_amount = rs_result-gross_amount - rs_result-discount_amount.
      " Keep numeric failures within the public exception contract and preserve the cause.
      CATCH cx_sy_arithmetic_error INTO DATA(lx_arithmetic).
        RAISE EXCEPTION TYPE zcx_provera_invalid_amount
          EXPORTING iv_amount = iv_amount
                    iv_reason = zcx_provera_invalid_amount=>arithmetic
                    previous  = lx_arithmetic.
    ENDTRY.
  ENDMETHOD.

  METHOD determine_rate.
    rv_rate = COND decfloat34(
      WHEN iv_gross >= gc_threshold_15 THEN gc_rate_15
      WHEN iv_gross >= gc_threshold_10 THEN gc_rate_10
      WHEN iv_gross >= gc_threshold_5 THEN gc_rate_5
      ELSE gc_rate_0 ).
  ENDMETHOD.

  METHOD round_amount.
    TEST-SEAM normalize_money.
      rv_amount = round( val = iv_amount dec = gc_decimals
                         mode = cl_abap_math=>round_half_up ).
    END-TEST-SEAM.
  ENDMETHOD.
ENDCLASS.
