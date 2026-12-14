CLASS ltc_discount DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS assert_invalid
      IMPORTING iv_amount    TYPE decfloat34
                iv_reason    TYPE zcx_provera_invalid_amount=>ty_reason
                iv_prev_kind TYPE char1 OPTIONAL
                iv_context   TYPE string OPTIONAL.
    METHODS assert_result
      IMPORTING iv_amount   TYPE decfloat34
                iv_gross    TYPE decfloat34
                iv_rate     TYPE decfloat34
                iv_discount TYPE decfloat34
                iv_net      TYPE decfloat34
                iv_context  TYPE string OPTIONAL.
    "! REQ-DISC-NEG-01
    METHODS reject_negative_amount FOR TESTING.
    "! REQ-DISC-NEG-02
    METHODS reject_negative_cent FOR TESTING.
    "! REQ-DISC-NEG-03
    METHODS reject_negative_fraction FOR TESTING.
    "! REQ-DISC-RATE-00
    METHODS accept_zero_amount FOR TESTING.
    "! REQ-DISC-RATE-01
    METHODS no_discount_small_amount FOR TESTING.
    "! REQ-DISC-RATE-02
    METHODS accept_positive_cent FOR TESTING.
    "! REQ-DISC-BVA-01
    METHODS below_1000 FOR TESTING.
    "! REQ-DISC-NORM-01
    METHODS positive_fraction_to_zero FOR TESTING.
    "! REQ-DISC-RATE-05
    METHODS apply_five_percent FOR TESTING.
    "! REQ-DISC-BVA-02
    METHODS at_1000 FOR TESTING.
    "! REQ-DISC-BVA-03
    METHODS above_1000 FOR TESTING.
    "! REQ-DISC-BVA-04
    METHODS below_5000 FOR TESTING.
    "! REQ-DISC-RATE-10
    METHODS apply_ten_percent FOR TESTING.
    "! REQ-DISC-BVA-05
    METHODS at_5000 FOR TESTING.
    "! REQ-DISC-BVA-06
    METHODS above_5000 FOR TESTING.
    "! REQ-DISC-BVA-07
    METHODS below_10000 FOR TESTING.
    "! REQ-DISC-RATE-15
    METHODS apply_fifteen_percent FOR TESTING.
    "! REQ-DISC-BVA-08
    METHODS at_10000 FOR TESTING.
    "! REQ-DISC-BVA-09
    METHODS above_10000 FOR TESTING.
    "! REQ-DISC-RATE-16
    METHODS handle_large_amount FOR TESTING.
    "! REQ-DISC-ROUND-01
    METHODS round_discount_down FOR TESTING.
    "! REQ-DISC-ROUND-02
    METHODS round_discount_half_up FOR TESTING.
    "! REQ-DISC-ROUND-03
    METHODS round_discount_up FOR TESTING.
    "! REQ-DISC-ROUND-04
    METHODS round_ten_percent_half FOR TESTING.
    "! REQ-DISC-ROUND-05
    METHODS round_fifteen_percent_half FOR TESTING.
    "! REQ-DISC-ROUND-06
    METHODS round_gross_amount FOR TESTING.
    "! REQ-DISC-NORM-02
    METHODS normalize_before_rate FOR TESTING.
    "! REQ-DISC-NORM-03
    METHODS discount_uses_gross FOR TESTING.
    "! REQ-DISC-NORM-04
    METHODS normalize_to_5000 FOR TESTING.
    "! REQ-DISC-NORM-05
    METHODS normalize_to_10000 FOR TESTING.
    "! REQ-DISC-MAX-01
    METHODS accept_max_amount FOR TESTING.
    "! REQ-DISC-MAX-02
    METHODS reject_above_raw_max FOR TESTING.
    "! REQ-DISC-MAX-03
    METHODS reject_normalized_overflow FOR TESTING.
    "! REQ-DISC-ISO-01
    METHODS repeat_calculation FOR TESTING.
    "! REQ-DISC-EXC-OVF T30 overflow-specific previous
    METHODS wrap_arithmetic_error FOR TESTING.
    "! REQ-DISC-X01 normalize stays below 1000
    METHODS normalize_stays_below_1000 FOR TESTING.
    "! REQ-DISC-X02 normalize stays at 1000
    METHODS normalize_stays_at_1000 FOR TESTING.
    "! REQ-DISC-X03 normalize stays at 5000
    METHODS normalize_stays_at_5000 FOR TESTING.
    "! REQ-DISC-X04 gross round down
    METHODS round_gross_amount_down FOR TESTING.
    "! REQ-DISC-X05 HALF_UP vs HALF_EVEN distinguisher
    METHODS round_gross_half_up_tie FOR TESTING.
    "! REQ-DISC-X06 half cent up
    METHODS round_half_cent_up FOR TESTING.
    "! REQ-DISC-X07 sub half cent to zero
    METHODS round_sub_half_cent_to_zero FOR TESTING.
    "! REQ-DISC-X08 near max amount
    METHODS accept_near_max_amount FOR TESTING.
    "! REQ-DISC-X09 large negative
    METHODS reject_large_negative FOR TESTING.
    "! REQ-DISC-X10 normalize then five percent
    METHODS normalize_then_apply_five FOR TESTING.
    "! REQ-DISC-X11 zerodivide without weakening T30
    METHODS wrap_zerodivide_error FOR TESTING.
    "! REQ-DISC-X12 negative message locale-safe
    METHODS negative_msg_locale_safe FOR TESTING.
    "! REQ-DISC-X13 OUT_OF_RANGE message uses limit
    METHODS out_of_range_msg_limit FOR TESTING.
    "! REQ-DISC-X14 ARITHMETIC message with previous
    METHODS arith_msg_with_previous FOR TESTING.
    "! REQ-DISC-X15 ARITHMETIC message without previous
    METHODS arith_msg_without_prev FOR TESTING.
    "! REQ-DISC-X16 unknown reason fallback
    METHODS unknown_reason_msg_fb FOR TESTING.
ENDCLASS.

CLASS ltc_discount IMPLEMENTATION.
  METHOD assert_invalid.
    DATA(context) = COND string( WHEN iv_context IS NOT INITIAL THEN iv_context ELSE |amount={ iv_amount }| ).
    TRY.
        DATA(actual) = zcl_provera_discount=>calculate( iv_amount ).
        cl_abap_unit_assert=>fail(
          msg = |{ context }: unexpected success gross={ actual-gross_amount }| ).
      CATCH zcx_provera_invalid_amount INTO DATA(error).
        cl_abap_unit_assert=>assert_equals(
          exp = iv_reason
          act = error->reason
          msg = |{ context }: field=reason| ).
        cl_abap_unit_assert=>assert_equals(
          exp = iv_amount
          act = error->amount
          msg = |{ context }: field=amount| ).
        IF iv_reason = zcx_provera_invalid_amount=>arithmetic.
          cl_abap_unit_assert=>assert_bound(
            act = error->previous
            msg = |{ context }: previous must be bound| ).
          IF iv_prev_kind = 'Z'.
            cl_abap_unit_assert=>assert_true(
              act = xsdbool( error->previous IS INSTANCE OF cx_sy_zerodivide )
              msg = |{ context }: previous must be CX_SY_ZERODIVIDE| ).
          ELSE.
            cl_abap_unit_assert=>assert_true(
              act = xsdbool( error->previous IS INSTANCE OF cx_sy_arithmetic_overflow )
              msg = |{ context }: previous must be CX_SY_ARITHMETIC_OVERFLOW| ).
          ENDIF.
        ELSE.
          cl_abap_unit_assert=>assert_initial(
            act = error->previous
            msg = |{ context }: previous must be initial| ).
        ENDIF.
    ENDTRY.
  ENDMETHOD.

  METHOD assert_result.
    DATA(context) = COND string( WHEN iv_context IS NOT INITIAL THEN iv_context ELSE |amount={ iv_amount }| ).
    TRY.
        DATA(actual) = zcl_provera_discount=>calculate( iv_amount ).
      CATCH zcx_provera_invalid_amount INTO DATA(error).
        cl_abap_unit_assert=>fail( msg = |{ context }: { error->get_text( ) }| ).
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>assert_equals(
      exp = iv_gross
      act = actual-gross_amount
      msg = |{ context }: field=gross_amount exp={ iv_gross }| ).
    cl_abap_unit_assert=>assert_equals(
      exp = iv_rate
      act = actual-discount_rate
      msg = |{ context }: field=discount_rate exp={ iv_rate }| ).
    cl_abap_unit_assert=>assert_equals(
      exp = iv_discount
      act = actual-discount_amount
      msg = |{ context }: field=discount_amount exp={ iv_discount }| ).
    cl_abap_unit_assert=>assert_equals(
      exp = iv_net
      act = actual-net_amount
      msg = |{ context }: field=net_amount exp={ iv_net }| ).
    cl_abap_unit_assert=>assert_equals(
      exp = actual-gross_amount
      act = actual-discount_amount + actual-net_amount
      msg = |{ context }: reconciliation gross=discount+net| ).
  ENDMETHOD.

  METHOD reject_negative_amount.
    assert_invalid( iv_amount = CONV decfloat34( '-100' )
                    iv_reason = zcx_provera_invalid_amount=>negative
                    iv_context = 'REQ-DISC-NEG-01' ).
  ENDMETHOD.

  METHOD reject_negative_cent.
    assert_invalid( iv_amount = CONV decfloat34( '-0.01' )
                    iv_reason = zcx_provera_invalid_amount=>negative
                    iv_context = 'REQ-DISC-NEG-02' ).
  ENDMETHOD.

  METHOD reject_negative_fraction.
    assert_invalid( iv_amount = CONV decfloat34( '-0.001' )
                    iv_reason = zcx_provera_invalid_amount=>negative
                    iv_context = 'REQ-DISC-NEG-03' ).
  ENDMETHOD.

  METHOD accept_zero_amount.
    assert_result( iv_amount = CONV decfloat34( '0' )
                   iv_gross = CONV decfloat34( '0' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0' )
                   iv_net = CONV decfloat34( '0' )
                   iv_context = 'REQ-DISC-RATE-00' ).
  ENDMETHOD.

  METHOD no_discount_small_amount.
    assert_result( iv_amount = CONV decfloat34( '500' )
                   iv_gross = CONV decfloat34( '500' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0' )
                   iv_net = CONV decfloat34( '500' )
                   iv_context = 'REQ-DISC-RATE-01' ).
  ENDMETHOD.

  METHOD accept_positive_cent.
    assert_result( iv_amount = CONV decfloat34( '0.01' )
                   iv_gross = CONV decfloat34( '0.01' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0' )
                   iv_net = CONV decfloat34( '0.01' )
                   iv_context = 'REQ-DISC-RATE-02' ).
  ENDMETHOD.

  METHOD below_1000.
    assert_result( iv_amount = CONV decfloat34( '999.99' )
                   iv_gross = CONV decfloat34( '999.99' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0' )
                   iv_net = CONV decfloat34( '999.99' )
                   iv_context = 'REQ-DISC-BVA-01' ).
  ENDMETHOD.

  METHOD positive_fraction_to_zero.
    assert_result( iv_amount = CONV decfloat34( '0.001' )
                   iv_gross = CONV decfloat34( '0' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0' )
                   iv_net = CONV decfloat34( '0' )
                   iv_context = 'REQ-DISC-NORM-01' ).
  ENDMETHOD.

  METHOD apply_five_percent.
    assert_result( iv_amount = CONV decfloat34( '2500' )
                   iv_gross = CONV decfloat34( '2500' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '125' )
                   iv_net = CONV decfloat34( '2375' )
                   iv_context = 'REQ-DISC-RATE-05' ).
  ENDMETHOD.

  METHOD at_1000.
    assert_result( iv_amount = CONV decfloat34( '1000' )
                   iv_gross = CONV decfloat34( '1000' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50' )
                   iv_net = CONV decfloat34( '950' )
                   iv_context = 'REQ-DISC-BVA-02' ).
  ENDMETHOD.

  METHOD above_1000.
    assert_result( iv_amount = CONV decfloat34( '1000.01' )
                   iv_gross = CONV decfloat34( '1000.01' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50' )
                   iv_net = CONV decfloat34( '950.01' )
                   iv_context = 'REQ-DISC-BVA-03' ).
  ENDMETHOD.

  METHOD below_5000.
    assert_result( iv_amount = CONV decfloat34( '4999.99' )
                   iv_gross = CONV decfloat34( '4999.99' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '250' )
                   iv_net = CONV decfloat34( '4749.99' )
                   iv_context = 'REQ-DISC-BVA-04' ).
  ENDMETHOD.

  METHOD apply_ten_percent.
    assert_result( iv_amount = CONV decfloat34( '7500' )
                   iv_gross = CONV decfloat34( '7500' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '750' )
                   iv_net = CONV decfloat34( '6750' )
                   iv_context = 'REQ-DISC-RATE-10' ).
  ENDMETHOD.

  METHOD at_5000.
    assert_result( iv_amount = CONV decfloat34( '5000' )
                   iv_gross = CONV decfloat34( '5000' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '500' )
                   iv_net = CONV decfloat34( '4500' )
                   iv_context = 'REQ-DISC-BVA-05' ).
  ENDMETHOD.

  METHOD above_5000.
    assert_result( iv_amount = CONV decfloat34( '5000.01' )
                   iv_gross = CONV decfloat34( '5000.01' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '500' )
                   iv_net = CONV decfloat34( '4500.01' )
                   iv_context = 'REQ-DISC-BVA-06' ).
  ENDMETHOD.

  METHOD below_10000.
    assert_result( iv_amount = CONV decfloat34( '9999.99' )
                   iv_gross = CONV decfloat34( '9999.99' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '1000' )
                   iv_net = CONV decfloat34( '8999.99' )
                   iv_context = 'REQ-DISC-BVA-07' ).
  ENDMETHOD.

  METHOD apply_fifteen_percent.
    assert_result( iv_amount = CONV decfloat34( '20000' )
                   iv_gross = CONV decfloat34( '20000' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '3000' )
                   iv_net = CONV decfloat34( '17000' )
                   iv_context = 'REQ-DISC-RATE-15' ).
  ENDMETHOD.

  METHOD at_10000.
    assert_result( iv_amount = CONV decfloat34( '10000' )
                   iv_gross = CONV decfloat34( '10000' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '1500' )
                   iv_net = CONV decfloat34( '8500' )
                   iv_context = 'REQ-DISC-BVA-08' ).
  ENDMETHOD.

  METHOD above_10000.
    assert_result( iv_amount = CONV decfloat34( '10000.01' )
                   iv_gross = CONV decfloat34( '10000.01' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '1500' )
                   iv_net = CONV decfloat34( '8500.01' )
                   iv_context = 'REQ-DISC-BVA-09' ).
  ENDMETHOD.

  METHOD handle_large_amount.
    assert_result( iv_amount = CONV decfloat34( '1000000000' )
                   iv_gross = CONV decfloat34( '1000000000' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '150000000' )
                   iv_net = CONV decfloat34( '850000000' )
                   iv_context = 'REQ-DISC-RATE-16' ).
  ENDMETHOD.

  METHOD round_discount_down.
    assert_result( iv_amount = CONV decfloat34( '1000.09' )
                   iv_gross = CONV decfloat34( '1000.09' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50' )
                   iv_net = CONV decfloat34( '950.09' )
                   iv_context = 'REQ-DISC-ROUND-01' ).
  ENDMETHOD.

  METHOD round_discount_half_up.
    assert_result( iv_amount = CONV decfloat34( '1000.10' )
                   iv_gross = CONV decfloat34( '1000.10' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50.01' )
                   iv_net = CONV decfloat34( '950.09' )
                   iv_context = 'REQ-DISC-ROUND-02' ).
  ENDMETHOD.

  METHOD round_discount_up.
    assert_result( iv_amount = CONV decfloat34( '1000.11' )
                   iv_gross = CONV decfloat34( '1000.11' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50.01' )
                   iv_net = CONV decfloat34( '950.10' )
                   iv_context = 'REQ-DISC-ROUND-03' ).
  ENDMETHOD.

  METHOD round_ten_percent_half.
    assert_result( iv_amount = CONV decfloat34( '5000.05' )
                   iv_gross = CONV decfloat34( '5000.05' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '500.01' )
                   iv_net = CONV decfloat34( '4500.04' )
                   iv_context = 'REQ-DISC-ROUND-04' ).
  ENDMETHOD.

  METHOD round_fifteen_percent_half.
    assert_result( iv_amount = CONV decfloat34( '10000.10' )
                   iv_gross = CONV decfloat34( '10000.10' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '1500.02' )
                   iv_net = CONV decfloat34( '8500.08' )
                   iv_context = 'REQ-DISC-ROUND-05' ).
  ENDMETHOD.

  METHOD round_gross_amount.
    assert_result( iv_amount = CONV decfloat34( '123.455' )
                   iv_gross = CONV decfloat34( '123.46' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0' )
                   iv_net = CONV decfloat34( '123.46' )
                   iv_context = 'REQ-DISC-ROUND-06' ).
  ENDMETHOD.

  METHOD normalize_before_rate.
    assert_result( iv_amount = CONV decfloat34( '999.999' )
                   iv_gross = CONV decfloat34( '1000' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50' )
                   iv_net = CONV decfloat34( '950' )
                   iv_context = 'REQ-DISC-NORM-02' ).
  ENDMETHOD.

  METHOD discount_uses_gross.
    assert_result( iv_amount = CONV decfloat34( '1000.099' )
                   iv_gross = CONV decfloat34( '1000.10' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50.01' )
                   iv_net = CONV decfloat34( '950.09' )
                   iv_context = 'REQ-DISC-NORM-03' ).
  ENDMETHOD.

  METHOD normalize_to_5000.
    assert_result( iv_amount = CONV decfloat34( '4999.995' )
                   iv_gross = CONV decfloat34( '5000' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '500' )
                   iv_net = CONV decfloat34( '4500' )
                   iv_context = 'REQ-DISC-NORM-04' ).
  ENDMETHOD.

  METHOD normalize_to_10000.
    assert_result( iv_amount = CONV decfloat34( '9999.995' )
                   iv_gross = CONV decfloat34( '10000' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '1500' )
                   iv_net = CONV decfloat34( '8500' )
                   iv_context = 'REQ-DISC-NORM-05' ).
  ENDMETHOD.

  METHOD accept_max_amount.
    assert_result( iv_amount = CONV decfloat34( '999999999999.99' )
                   iv_gross = CONV decfloat34( '999999999999.99' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '150000000000' )
                   iv_net = CONV decfloat34( '849999999999.99' )
                   iv_context = 'REQ-DISC-MAX-01' ).
  ENDMETHOD.

  METHOD reject_above_raw_max.
    assert_invalid( iv_amount = CONV decfloat34( '999999999999.991' )
                    iv_reason = zcx_provera_invalid_amount=>out_of_range
                    iv_context = 'REQ-DISC-MAX-02' ).
  ENDMETHOD.

  METHOD reject_normalized_overflow.
    TEST-INJECTION normalize_money.
      rv_amount = CONV decfloat34( '1000000000000.00' ).
    END-TEST-INJECTION.
    assert_invalid( iv_amount = CONV decfloat34( '999999999999.99' )
                    iv_reason = zcx_provera_invalid_amount=>out_of_range
                    iv_context = 'REQ-DISC-MAX-03' ).
  ENDMETHOD.

  METHOD repeat_calculation.
    assert_result( iv_amount = CONV decfloat34( '7500' )
                   iv_gross = CONV decfloat34( '7500' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '750' )
                   iv_net = CONV decfloat34( '6750' )
                   iv_context = 'REQ-DISC-ISO-01a' ).
    assert_result( iv_amount = CONV decfloat34( '500' )
                   iv_gross = CONV decfloat34( '500' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0' )
                   iv_net = CONV decfloat34( '500' )
                   iv_context = 'REQ-DISC-ISO-01b' ).
    assert_result( iv_amount = CONV decfloat34( '7500' )
                   iv_gross = CONV decfloat34( '7500' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '750' )
                   iv_net = CONV decfloat34( '6750' )
                   iv_context = 'REQ-DISC-ISO-01c' ).
  ENDMETHOD.

  METHOD wrap_arithmetic_error.
    TEST-INJECTION normalize_money.
      RAISE EXCEPTION TYPE cx_sy_arithmetic_overflow.
    END-TEST-INJECTION.
    assert_invalid( iv_amount = CONV decfloat34( '1000' )
                    iv_reason = zcx_provera_invalid_amount=>arithmetic
                    iv_context = 'REQ-DISC-EXC-OVF' ).
  ENDMETHOD.

  METHOD normalize_stays_below_1000.
    assert_result( iv_amount = CONV decfloat34( '999.994' )
                   iv_gross = CONV decfloat34( '999.99' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0.00' )
                   iv_net = CONV decfloat34( '999.99' )
                   iv_context = 'REQ-DISC-X01' ).
  ENDMETHOD.

  METHOD normalize_stays_at_1000.
    assert_result( iv_amount = CONV decfloat34( '1000.004' )
                   iv_gross = CONV decfloat34( '1000.00' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '50.00' )
                   iv_net = CONV decfloat34( '950.00' )
                   iv_context = 'REQ-DISC-X02' ).
  ENDMETHOD.

  METHOD normalize_stays_at_5000.
    assert_result( iv_amount = CONV decfloat34( '5000.004' )
                   iv_gross = CONV decfloat34( '5000.00' )
                   iv_rate = CONV decfloat34( '10' )
                   iv_discount = CONV decfloat34( '500.00' )
                   iv_net = CONV decfloat34( '4500.00' )
                   iv_context = 'REQ-DISC-X03' ).
  ENDMETHOD.

  METHOD round_gross_amount_down.
    assert_result( iv_amount = CONV decfloat34( '123.454' )
                   iv_gross = CONV decfloat34( '123.45' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0.00' )
                   iv_net = CONV decfloat34( '123.45' )
                   iv_context = 'REQ-DISC-X04' ).
  ENDMETHOD.

  METHOD round_gross_half_up_tie.
    assert_result( iv_amount = CONV decfloat34( '123.445' )
                   iv_gross = CONV decfloat34( '123.45' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0.00' )
                   iv_net = CONV decfloat34( '123.45' )
                   iv_context = 'REQ-DISC-X05' ).
  ENDMETHOD.

  METHOD round_half_cent_up.
    assert_result( iv_amount = CONV decfloat34( '0.005' )
                   iv_gross = CONV decfloat34( '0.01' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0.00' )
                   iv_net = CONV decfloat34( '0.01' )
                   iv_context = 'REQ-DISC-X06' ).
  ENDMETHOD.

  METHOD round_sub_half_cent_to_zero.
    assert_result( iv_amount = CONV decfloat34( '0.004' )
                   iv_gross = CONV decfloat34( '0.00' )
                   iv_rate = CONV decfloat34( '0' )
                   iv_discount = CONV decfloat34( '0.00' )
                   iv_net = CONV decfloat34( '0.00' )
                   iv_context = 'REQ-DISC-X07' ).
  ENDMETHOD.

  METHOD accept_near_max_amount.
    assert_result( iv_amount = CONV decfloat34( '999999999999.98' )
                   iv_gross = CONV decfloat34( '999999999999.98' )
                   iv_rate = CONV decfloat34( '15' )
                   iv_discount = CONV decfloat34( '150000000000.00' )
                   iv_net = CONV decfloat34( '849999999999.98' )
                   iv_context = 'REQ-DISC-X08' ).
  ENDMETHOD.

  METHOD reject_large_negative.
    assert_invalid( iv_amount = CONV decfloat34( '-999999999999.99' )
                    iv_reason = zcx_provera_invalid_amount=>negative
                    iv_context = 'REQ-DISC-X09' ).
  ENDMETHOD.

  METHOD normalize_then_apply_five.
    assert_result( iv_amount = CONV decfloat34( '2500.015' )
                   iv_gross = CONV decfloat34( '2500.02' )
                   iv_rate = CONV decfloat34( '5' )
                   iv_discount = CONV decfloat34( '125.00' )
                   iv_net = CONV decfloat34( '2375.02' )
                   iv_context = 'REQ-DISC-X10' ).
  ENDMETHOD.

  METHOD wrap_zerodivide_error.
    TEST-INJECTION normalize_money.
      RAISE EXCEPTION TYPE cx_sy_zerodivide.
    END-TEST-INJECTION.
    assert_invalid( iv_amount = CONV decfloat34( '1000' )
                    iv_reason = zcx_provera_invalid_amount=>arithmetic
                    iv_prev_kind = 'Z'
                    iv_context = 'REQ-DISC-X11' ).
  ENDMETHOD.

  METHOD negative_msg_locale_safe.
    DATA(amount) = CONV decfloat34( '-100' ).
    TRY.
        zcl_provera_discount=>calculate( amount ).
        cl_abap_unit_assert=>fail( msg = 'REQ-DISC-X12: expected NEGATIVE' ).
      CATCH zcx_provera_invalid_amount INTO DATA(error).
        cl_abap_unit_assert=>assert_equals(
          exp = zcx_provera_invalid_amount=>negative
          act = error->reason
          msg = 'REQ-DISC-X12: field=reason' ).
        DATA(expected) = |{ error->amount NUMBER = USER } < 0|.
        cl_abap_unit_assert=>assert_equals(
          exp = expected
          act = error->get_text( )
          msg = 'REQ-DISC-X12: locale-safe negative message' ).
    ENDTRY.
  ENDMETHOD.

  METHOD out_of_range_msg_limit.
    DATA(amount) = CONV decfloat34( '1000000000000' ).
    DATA(maximum) = CONV decfloat34( '999999999999.99' ).
    DATA(error) = NEW zcx_provera_invalid_amount(
      iv_amount = amount
      iv_reason = zcx_provera_invalid_amount=>out_of_range
      iv_limit  = maximum ).
    DATA(expected) = |{ amount NUMBER = USER } ∉ [0, { maximum NUMBER = USER }]|.
    cl_abap_unit_assert=>assert_equals(
      exp = expected
      act = error->get_text( )
      msg = 'REQ-DISC-X13: OUT_OF_RANGE must embed supplied limit' ).
  ENDMETHOD.

  METHOD arith_msg_with_previous.
    DATA(amount) = CONV decfloat34( '1000' ).
    DATA(previous) = NEW cx_sy_zerodivide( ).
    DATA(error) = NEW zcx_provera_invalid_amount(
      iv_amount = amount
      iv_reason = zcx_provera_invalid_amount=>arithmetic
      previous  = previous ).
    DATA(expected) = |{ previous->get_text( ) } ({ amount NUMBER = USER })|.
    cl_abap_unit_assert=>assert_equals(
      exp = expected
      act = error->get_text( )
      msg = 'REQ-DISC-X14: ARITHMETIC with previous' ).
  ENDMETHOD.

  METHOD arith_msg_without_prev.
    DATA(amount) = CONV decfloat34( '42' ).
    DATA(error) = NEW zcx_provera_invalid_amount(
      iv_amount = amount
      iv_reason = zcx_provera_invalid_amount=>arithmetic ).
    DATA(fallback) = NEW zcx_provera_invalid_amount(
      iv_amount = amount
      iv_reason = 'X' ).
    cl_abap_unit_assert=>assert_equals(
      exp = fallback->get_text( )
      act = error->get_text( )
      msg = 'REQ-DISC-X15: ARITHMETIC without previous uses fallback' ).
  ENDMETHOD.

  METHOD unknown_reason_msg_fb.
    DATA(amount) = CONV decfloat34( '7' ).
    DATA(error) = NEW zcx_provera_invalid_amount(
      iv_amount = amount
      iv_reason = 'X' ).
    DATA(baseline) = NEW zcx_provera_invalid_amount(
      iv_amount = amount
      iv_reason = zcx_provera_invalid_amount=>arithmetic ).
    cl_abap_unit_assert=>assert_equals(
      exp = baseline->get_text( )
      act = error->get_text( )
      msg = 'REQ-DISC-X16: unknown reason uses superclass fallback' ).
    cl_abap_unit_assert=>assert_true(
      act = xsdbool( NOT error->get_text( ) CS '∉' )
      msg = 'REQ-DISC-X16: fallback must not use OUT_OF_RANGE pattern' ).
    cl_abap_unit_assert=>assert_true(
      act = xsdbool( NOT error->get_text( ) CS '< 0' )
      msg = 'REQ-DISC-X16: fallback must not use NEGATIVE pattern' ).
  ENDMETHOD.
ENDCLASS.
