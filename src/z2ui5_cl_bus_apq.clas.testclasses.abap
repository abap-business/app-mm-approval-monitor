CLASS ltcl_app DEFINITION DEFERRED.
CLASS z2ui5_cl_bus_apq DEFINITION LOCAL FRIENDS ltcl_app.
CLASS ltcl_app DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS edit FOR TESTING.
    METHODS load FOR TESTING.
ENDCLASS.
CLASS ltcl_app IMPLEMENTATION.
  METHOD edit.
    DATA(app) = NEW z2ui5_cl_bus_apq( ).
    app->example( ).
    app->refresh( ).
    cl_abap_unit_assert=>assert_char_cp( act = app->mv_status exp = `Open items: 2*` ).
    app->mv_param = `20260621`.
    app->refresh( ).
    cl_abap_unit_assert=>assert_char_cp( act = app->mv_status exp = `Open items: 3*` ).
    CLEAR app->mv_param.
    app->refresh( ).
    cl_abap_unit_assert=>assert_initial( app->mt_result ).
    cl_abap_unit_assert=>assert_equals( act = app->mv_type exp = `Error` ).
  ENDMETHOD.
  METHOD load.
    DATA(app) = NEW z2ui5_cl_bus_apq( ).
    DATA reader TYPE REF TO zcl_bus_apq_memory.
    DATA row TYPE zif_bus_apq_reader=>ty_row.
    CREATE OBJECT reader.
    reader->scope = 'EXAMPLE'.
    CLEAR row.
    row-ebeln = '4500000010'.
    row-wi_id = '12001'.
    row-wi_stat = 'READY'.
    row-wi_cd = '20260610'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-ebeln = '4500000010'.
    row-wi_id = '12002'.
    row-wi_stat = 'STARTED'.
    row-wi_cd = '20260614'.
    row-wi_aagent = 'ALEX'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-ebeln = '4500000010'.
    row-wi_id = '12003'.
    row-wi_stat = 'COMPLETED'.
    row-wi_cd = '20260608'.
    row-wi_aagent = 'SAM'.
    APPEND row TO reader->rows.
    CLEAR row.
    row-ebeln = '4500000020'.
    row-wi_id = '12004'.
    row-wi_stat = 'READY'.
    row-wi_cd = '20260617'.
    APPEND row TO reader->rows.
    DATA(error) = app->load( reader = reader scope = `EXAMPLE` param = `20260618` option = `3` ).
    cl_abap_unit_assert=>assert_initial( error ).
    cl_abap_unit_assert=>assert_char_cp( act = app->mv_status exp = `Open items: 2*` ).
    error = app->load( reader = reader scope = `WRONG` param = `20260618` option = `3` ).
    cl_abap_unit_assert=>assert_not_initial( error ).
  ENDMETHOD.
ENDCLASS.
