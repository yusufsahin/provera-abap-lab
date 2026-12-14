"! <p class="shorttext synchronized" lang="en">Provera calculator</p>
"! Basic arithmetic operations on decimal floating point numbers.
"! Results outside the DECFLOAT34 range raise CX_SY_ARITHMETIC_OVERFLOW.
CLASS zcl_provera_calculator DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES ty_number TYPE decfloat34.

    METHODS add
      IMPORTING
        left_operand  TYPE ty_number
        right_operand TYPE ty_number
      RETURNING
        VALUE(result) TYPE ty_number.

    METHODS subtract
      IMPORTING
        left_operand  TYPE ty_number
        right_operand TYPE ty_number
      RETURNING
        VALUE(result) TYPE ty_number.

    METHODS multiply
      IMPORTING
        left_operand  TYPE ty_number
        right_operand TYPE ty_number
      RETURNING
        VALUE(result) TYPE ty_number.

    "! @raising zcx_provera_division_by_zero | Divisor is zero
    METHODS divide
      IMPORTING
        dividend      TYPE ty_number
        divisor       TYPE ty_number
      RETURNING
        VALUE(result) TYPE ty_number
      RAISING
        zcx_provera_division_by_zero.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_provera_calculator IMPLEMENTATION.

  METHOD add.
    result = left_operand + right_operand.
  ENDMETHOD.


  METHOD subtract.
    result = left_operand - right_operand.
  ENDMETHOD.


  METHOD multiply.
    result = left_operand * right_operand.
  ENDMETHOD.


  METHOD divide.
    IF divisor = 0.
      RAISE EXCEPTION TYPE zcx_provera_division_by_zero.
    ENDIF.
    result = dividend / divisor.
  ENDMETHOD.

ENDCLASS.
