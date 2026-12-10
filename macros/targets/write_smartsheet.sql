{#- write_smartsheet: export a model's output to a SmartsheetTarget.

    Mount it in the model's config, never in the model body. The SELECT defines WHAT is written;
    this call defines WHERE and HOW, and the orchestrator moves the data after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_smartsheet(
              connection = '<connection name>',
              path = '/exports/file.smartsheet',
              format = 'smartsheet'
          )
      ) }}

      with orders as (select * from db.schema.orders)
      select region, sum(amount) as total from orders group by region

    Transform and write can be in the same model, as above.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (string): Connection name
      path (string): File path
      format (string): File or table format: 'smartsheet'
      kind (string): The target kind, as the spec spells it
      connector (connector): The connection reference; its id is passed as connection
      connector__kind (string): Kind of the connection: 'smartsheet'
      connector__type (string): 'connector' for a saved connection
      format__properties__header (boolean): Whether to write column headers in the first row of Smartsheet. When true, writes column names as first row. When false, starts writing data from first row. Default is true. Column headers help identify data in Smartsheet
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false
-#}
{% macro write_smartsheet(connection=none, path=none, format=none) %}
    {%- set definition = {'kind': 'SmartsheetTarget', 'connection': connection, 'path': path, 'format': format} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
