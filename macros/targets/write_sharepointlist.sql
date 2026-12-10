{#- write_sharepointlist: export a model's output to a SharepointListTarget.

    Mount it in the model's config, never in the model body. The SELECT defines WHAT is written;
    this call defines WHERE and HOW, and the orchestrator moves the data after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_sharepointlist(
              connection = '<connection name>',
              format = 'sharepoint_list'
          )
      ) }}

      with orders as (select * from db.schema.orders)
      select region, sum(amount) as total from orders group by region

    Transform and write can be in the same model, as above.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (string): Connection name
      format (string): File or table format: 'sharepoint_list'
      write_mode (string): How to write to the list: append, overwrite, or create_new_list.
      kind (string): The target kind, as the spec spells it
      connector (connector): The connection reference; its id is passed as connection
      connector__kind (string): Kind of the connection: 'sharepoint'
      connector__type (string): 'connector' for a saved connection
      format__properties__skipIfZeroRows (boolean): If true, skip writing if the input has no rows.
      properties__listName (string): Display name (or internal name/GUID) of the SharePoint List to write to. All input rows are posted as new list items via the Graph API.
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false
-#}
{% macro write_sharepointlist(connection=none, format=none) %}
    {%- set definition = {'kind': 'SharepointListTarget', 'connection': connection, 'format': format} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
