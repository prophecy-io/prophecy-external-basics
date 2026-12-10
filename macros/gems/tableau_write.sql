{#- tableau_write: Writes to tableau

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('<seed or model>')),
          "prophecy_orchestrated": prophecy_external_basics.tableau_write(
            connection = '<connection name>',
            dataSource = '<dataSource>',
            projectName = '<projectName>',
            skipIfZeroRows = false
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (connection): Tableau connection name; required
      dataSource (string): Published data source name, from the gem's one input; created, or replaced if it exists
      projectName (string): Name of the Tableau project where the data source will be published, e.g. 'default'
      skipIfZeroRows (boolean): When true, skips the write when the input has no rows. Default is false
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro tableau_write(connection=none) %}
    {%- set definition = {'connection': connection} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
