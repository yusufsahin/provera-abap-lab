"! <p class="shorttext synchronized">Invalid sales amount</p>
"! Raised when a sales amount cannot be processed.
"! <ul>
"!   <li>{@link .negative}: the amount is below zero</li>
"!   <li>{@link .out_of_range}: the amount exceeds the permitted maximum;
"!       the raiser should pass that maximum in IV_LIMIT</li>
"!   <li>{@link .arithmetic}: an arithmetic error occurred while processing
"!       the amount; the original error is available in PREVIOUS</li>
"! </ul>
"! The permitted maximum is owned by the raising component, not by this class.
CLASS zcx_provera_invalid_amount DEFINITION
  PUBLIC INHERITING FROM cx_static_check FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    "! Reason code of the exception
    TYPES ty_reason TYPE c LENGTH 1.
    "! Amount is below zero
    CONSTANTS negative     TYPE ty_reason VALUE 'N'.
    "! Amount exceeds the permitted maximum (see LIMIT)
    CONSTANTS out_of_range TYPE ty_reason VALUE 'R'.
    "! Arithmetic error while processing the amount (see PREVIOUS)
    CONSTANTS arithmetic   TYPE ty_reason VALUE 'A'.
    "! Rejected amount as received by the raiser
    DATA amount TYPE decfloat34 READ-ONLY.
    "! Reason code, one of the reason constants
    DATA reason TYPE ty_reason READ-ONLY.
    "! Permitted maximum violated by AMOUNT; initial when not supplied
    DATA limit TYPE decfloat34 READ-ONLY.
    "! @parameter iv_amount | Rejected amount
    "! @parameter iv_reason | Reason code, one of the reason constants
    "! @parameter iv_limit | Optional permitted maximum, relevant for OUT_OF_RANGE
    "! @parameter previous | Optional causing exception, relevant for ARITHMETIC
    METHODS constructor
      IMPORTING iv_amount TYPE decfloat34
                iv_reason TYPE ty_reason
                iv_limit  TYPE decfloat34 OPTIONAL
                previous  TYPE REF TO cx_root OPTIONAL.
    " Language-neutral description of the violation. OUT_OF_RANGE shows
    " the supplied limit, or "?" as upper bound when no limit was supplied.
    METHODS get_text REDEFINITION.
  PRIVATE SECTION.
    DATA limit_supplied TYPE abap_bool.
ENDCLASS.

CLASS zcx_provera_invalid_amount IMPLEMENTATION.
  METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = previous ).
    amount = iv_amount.
    reason = iv_reason.
    IF iv_limit IS SUPPLIED.
      limit = iv_limit.
      limit_supplied = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD get_text.
    CASE reason.
      WHEN negative.
        result = |{ amount NUMBER = USER } < 0|.
      WHEN out_of_range.
        IF limit_supplied = abap_true.
          result = |{ amount NUMBER = USER } ∉ [0, { limit NUMBER = USER }]|.
        ELSE.
          result = |{ amount NUMBER = USER } ∉ [0, ?]|.
        ENDIF.
      WHEN arithmetic.
        IF previous IS BOUND.
          result = |{ previous->get_text( ) } ({ amount NUMBER = USER })|.
        ELSE.
          result = super->get_text( ).
        ENDIF.
      WHEN OTHERS.
        result = super->get_text( ).
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
