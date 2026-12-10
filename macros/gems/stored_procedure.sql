{#- stored_procedure: call stored procedure

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_orchestrated": prophecy_external_basics.stored_procedure(
            connector = {'kind': '<kind>', 'type': 'connector', 'properties': {'id': '<connection name>'}},
            storedProcedureIdentifier = '<storedProcedureIdentifier>',
            parameters = {'<key>': '<value>'},
            passThroughColumns = [{'column': '<column>', 'expression': '<expression>'}]
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connector (connector): The connection to run the procedure on when isExternalConnection is true. Its kind is mssql or postgres
      storedProcedureIdentifier (string): Fully qualified name of the stored procedure to call. Format: database.schema.procedure_name or schema.procedure_name depending on the database, e.g. mydb.dbo.sp_process_data (SQL Server) or my_schema.process_data (PostgreSQL). Required to identify which procedure to execute
      parameters (object): Map of parameter names to column expressions. Keys are stored procedure parameter names, values are column references or expressions from input data. Passes row data to the procedure
      passThroughColumns (array): List of columns to pass through from input to output. Each entry is a source column and the expression that produces it. Used to maintain context from input rows alongside procedure results.
        column (string): Output column name
        expression (string): Expression over the input that produces the column
      connectionType (string): Legacy: the database kind of the connection, kept for gems saved before isExternalConnection
      externalParameters (array): The procedure's arguments when isExternalConnection is true, in order: each has the parameter name, its SQL type (kind), its mode (IN, OUT or INOUT) and the expression passed
        expression (string): Expression passed as the argument
        kind (string): Parameter SQL type, in the database's dialect
        mode (string): Parameter mode: IN, OUT or INOUT
        name (string): Parameter name
      isExternalConnection (boolean): When true, runs the procedure on connector instead of the fabric warehouse. Default is false
      procedureParameters (array): Procedure parameter metadata populated by planner. Contains parameter names, types, and directions (IN/OUT/INOUT). Automatically filled during query planning. Do not set manually. Used internally for execution planning
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro stored_procedure(connector=none, storedProcedureIdentifier=none, parameters=none, passThroughColumns=none) %}
    {%- set definition = {'connector': connector, 'storedProcedureIdentifier': storedProcedureIdentifier, 'parameters': parameters, 'passThroughColumns': passThroughColumns} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
