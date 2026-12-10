{#- condition: Switch/case branch based on SQL conditions, that sends all input rows to one output port

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('<seed or model>')),
          "prophecy_orchestrated": prophecy_external_basics.condition(
            conditions = [{'expression': '<expression>', 'portSlug': 'out0'}],
            outputPortSlugs = ['out0', 'out1']
          )
      }) }}
    Downstream models read port outN with {{ prophecy_model_multi_output(ref('<this model>'), N) }} in SQL, dbt.ref('<this model>', port=N) in Python.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      conditions (array): Ordered condition branches; the first true one gets all rows
        expression (string): SQL boolean expression for the branch; one true/false value over the whole input, read as in0. Parameters go inside the string as {{ var('x') }}, e.g. (SELECT COUNT(*) FROM in0) > {{ var('min_rows') }}
        portSlug (string): Output port slug
      outputPortSlugs (array): Every output port in port order, including the one with no condition (the "else" branch). Each is named out<N>
-#}
{% macro condition() %}
    {%- set definition = {} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
