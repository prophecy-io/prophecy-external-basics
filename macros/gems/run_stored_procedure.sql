{#- run_stored_procedure: Run a stored procedure on the configured warehouse connection without returning a dataset.

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_orchestrated": prophecy_external_basics.run_stored_procedure(
            connector = {'kind': '<kind>', 'type': 'connector', 'properties': {'id': '<connection name>'}},
            connectionType = 'mssql',
            storedProcedure = '<storedProcedure>'
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connector (connector): The connection to run the stored procedure on
      connectionType (string): Database kind of connector: mssql or postgres. Changing it resets connector
      storedProcedure (string): The call to run, e.g. dbo.refresh_sales or EXEC dbo.refresh_sales @year = 2024
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro run_stored_procedure(connector=none) %}
    {%- set definition = {'connector': connector} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
