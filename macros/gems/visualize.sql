{#- visualize: Push data to analysis tools

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('<seed or model>')),
          "prophecy_orchestrated": prophecy_external_basics.visualize(
            description = '<description>',
            label = '<label>'
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      description (string): Optional note on what the rows are
      label (string): Optional name for the rows
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro visualize() %}
    {%- set definition = {} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
