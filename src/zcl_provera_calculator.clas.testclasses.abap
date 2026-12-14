CLASS ltc_calculator DEFINITION FINAL
  FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.

  PRIVATE SECTION.
    CONSTANTS:
      "! Largest finite DECFLOAT34 value (34 significant digits)
      max_value         TYPE zcl_provera_calculator=>ty_number
                        VALUE '9.999999999999999999999999999999999E6144',
      "! Smallest positive normal DECFLOAT34 value
      min_positive      TYPE zcl_provera_calculator=>ty_number
                        VALUE '1E-6143'.

    DATA cut TYPE REF TO zcl_provera_calculator.

    METHODS setup.

    METHODS assert_result
      IMPORTING
        actual   TYPE zcl_provera_calculator=>ty_number
        expected TYPE zcl_provera_calculator=>ty_number.

    " ADD
    METHODS add_positive_numbers FOR TESTING.
    METHODS add_negative_numbers FOR TESTING.
    METHODS add_zero FOR TESTING.
    METHODS add_decimals_exactly FOR TESTING.

    " SUBTRACT
    METHODS subtract_positive_numbers FOR TESTING.
    METHODS subtract_to_negative_result FOR TESTING.
    METHODS subtract_equal_numbers FOR TESTING.

    " MULTIPLY
    METHODS multiply_positive_numbers FOR TESTING.
    METHODS multiply_positive_by_negative FOR TESTING.
    METHODS multiply_two_negatives FOR TESTING.
    METHODS multiply_by_zero FOR TESTING.

    " DIVIDE
    METHODS divide_positive_numbers FOR TESTING RAISING cx_static_check.
    METHODS divide_negative_by_positive FOR TESTING RAISING cx_static_check.
    METHODS divide_to_fraction FOR TESTING RAISING cx_static_check.
    METHODS divide_zero_by_number FOR TESTING RAISING cx_static_check.
    METHODS divide_by_zero_raises FOR TESTING.
    METHODS divide_zero_by_zero_raises FOR TESTING.

    " Boundaries
    METHODS add_zero_to_max_value FOR TESTING.
    METHODS multiply_max_value_by_minus_1 FOR TESTING.
    METHODS divide_min_positive_by_one FOR TESTING RAISING cx_static_check.
    METHODS multiply_beyond_max_overflows FOR TESTING.
    METHODS add_beyond_max_overflows FOR TESTING.
    METHODS subtract_beyond_min_overflows FOR TESTING.
    METHODS divide_beyond_max_overflows FOR TESTING RAISING cx_static_check.
ENDCLASS.



CLASS ltc_calculator IMPLEMENTATION.

  METHOD setup.
    cut = NEW #( ).
  ENDMETHOD.


  METHOD assert_result.
    cl_abap_unit_assert=>assert_equals( act = actual
                                        exp = expected ).
  ENDMETHOD.


  METHOD add_positive_numbers.
    assert_result( actual   = cut->add( left_operand = 2 right_operand = 3 )
                   expected = 5 ).
  ENDMETHOD.


  METHOD add_negative_numbers.
    assert_result( actual   = cut->add( left_operand = -2 right_operand = -3 )
                   expected = -5 ).
  ENDMETHOD.


  METHOD add_zero.
    assert_result( actual   = cut->add( left_operand = 7 right_operand = 0 )
                   expected = 7 ).
  ENDMETHOD.


  METHOD add_decimals_exactly.
    assert_result( actual   = cut->add( left_operand = '0.1' right_operand = '0.2' )
                   expected = '0.3' ).
  ENDMETHOD.


  METHOD subtract_positive_numbers.
    assert_result( actual   = cut->subtract( left_operand = 10 right_operand = 4 )
                   expected = 6 ).
  ENDMETHOD.


  METHOD subtract_to_negative_result.
    assert_result( actual   = cut->subtract( left_operand = 4 right_operand = 10 )
                   expected = -6 ).
  ENDMETHOD.


  METHOD subtract_equal_numbers.
    assert_result( actual   = cut->subtract( left_operand = 7 right_operand = 7 )
                   expected = 0 ).
  ENDMETHOD.


  METHOD multiply_positive_numbers.
    assert_result( actual   = cut->multiply( left_operand = 6 right_operand = 7 )
                   expected = 42 ).
  ENDMETHOD.


  METHOD multiply_positive_by_negative.
    assert_result( actual   = cut->multiply( left_operand = 6 right_operand = -7 )
                   expected = -42 ).
  ENDMETHOD.


  METHOD multiply_two_negatives.
    assert_result( actual   = cut->multiply( left_operand = -6 right_operand = -7 )
                   expected = 42 ).
  ENDMETHOD.


  METHOD multiply_by_zero.
    assert_result( actual   = cut->multiply( left_operand = 123 right_operand = 0 )
                   expected = 0 ).
  ENDMETHOD.


  METHOD divide_positive_numbers.
    assert_result( actual   = cut->divide( dividend = 42 divisor = 6 )
                   expected = 7 ).
  ENDMETHOD.


  METHOD divide_negative_by_positive.
    assert_result( actual   = cut->divide( dividend = -42 divisor = 6 )
                   expected = -7 ).
  ENDMETHOD.


  METHOD divide_to_fraction.
    assert_result( actual   = cut->divide( dividend = 1 divisor = 4 )
                   expected = '0.25' ).
  ENDMETHOD.


  METHOD divide_zero_by_number.
    assert_result( actual   = cut->divide( dividend = 0 divisor = 5 )
                   expected = 0 ).
  ENDMETHOD.


  METHOD divide_by_zero_raises.
    TRY.
        cut->divide( dividend = 10 divisor = 0 ).
        cl_abap_unit_assert=>fail( msg = 'ZCX_PROVERA_DIVISION_BY_ZERO expected' ).
      CATCH zcx_provera_division_by_zero.
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD divide_zero_by_zero_raises.
    TRY.
        cut->divide( dividend = 0 divisor = 0 ).
        cl_abap_unit_assert=>fail( msg = 'ZCX_PROVERA_DIVISION_BY_ZERO expected' ).
      CATCH zcx_provera_division_by_zero.
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD add_zero_to_max_value.
    assert_result( actual   = cut->add( left_operand = max_value right_operand = 0 )
                   expected = max_value ).
  ENDMETHOD.


  METHOD multiply_max_value_by_minus_1.
    assert_result( actual   = cut->multiply( left_operand = max_value right_operand = -1 )
                   expected = 0 - max_value ).
  ENDMETHOD.


  METHOD divide_min_positive_by_one.
    assert_result( actual   = cut->divide( dividend = min_positive divisor = 1 )
                   expected = min_positive ).
  ENDMETHOD.


  METHOD add_beyond_max_overflows.
    TRY.
        cut->add( left_operand = max_value right_operand = max_value ).
        cl_abap_unit_assert=>fail( msg = 'CX_SY_ARITHMETIC_OVERFLOW expected' ).
      CATCH cx_sy_arithmetic_overflow.
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD subtract_beyond_min_overflows.
    TRY.
        cut->subtract( left_operand = 0 - max_value right_operand = max_value ).
        cl_abap_unit_assert=>fail( msg = 'CX_SY_ARITHMETIC_OVERFLOW expected' ).
      CATCH cx_sy_arithmetic_overflow.
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD divide_beyond_max_overflows.
    TRY.
        cut->divide( dividend = max_value divisor = '0.1' ).
        cl_abap_unit_assert=>fail( msg = 'CX_SY_ARITHMETIC_OVERFLOW expected' ).
      CATCH cx_sy_arithmetic_overflow.
        RETURN.
    ENDTRY.
  ENDMETHOD.


  METHOD multiply_beyond_max_overflows.
    TRY.
        cut->multiply( left_operand = max_value right_operand = 10 ).
        cl_abap_unit_assert=>fail( msg = 'CX_SY_ARITHMETIC_OVERFLOW expected' ).
      CATCH cx_sy_arithmetic_overflow.
        RETURN.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
