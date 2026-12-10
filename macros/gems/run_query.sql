{#- run_query: Run a standalone SQL script (DDL, DML, etc.) against a warehouse connection. Similar to Alteryx Pre/Post SQL, it has no ports and executes as pre or post SQL depending on the gem phase.

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_orchestrated": prophecy_external_basics.run_query(
            tableConnector = {'kind': '<kind>', 'type': 'connector', 'properties': {'id': '<connection name>'}},
            sqlQuery = '<sqlQuery>',
            tableIntegration = '<tableIntegration>'
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      tableConnector (connection): Database connection configuration. Type depends on tableIntegration. Contains the selected connection used to establish the warehouse session for executing the query
      sqlQuery (string): Standalone SQL script to execute. Accepts any statement type (DDL, DML, TCL, etc.) and multiple statements separated by semicolons. No result set is returned. Runs as pre or post SQL depending on the gem phase
      tableIntegration (string): Database connection type to run the SQL against. Supported values: oracle, mssql, synapse, redshift, postgres, hana. Determines which warehouse the standalone query is executed on
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro run_query(tableConnector=none) %}
    {%- set definition = {'tableConnector': tableConnector} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
