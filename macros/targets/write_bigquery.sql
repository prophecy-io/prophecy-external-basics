{#- write_bigquery: export a model's output to a BigQueryTarget.

    Mount it in the model's config, never in the model body. The SELECT defines WHAT is written;
    this call defines WHERE and HOW, and the orchestrator moves the data after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_bigquery(
              connection = '<connection name>',
              format = 'bigquery'
          )
      ) }}

      with orders as (select * from db.schema.orders)
      select region, sum(amount) as total from orders group by region

    Transform and write can be in the same model, as above.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (string): Connection name
      format (string): File or table format: 'bigquery'
      write_mode (string): How rows are written to the table: overwrite, append, errorIfExists, merge, insert, update, delete or truncate_insert; the modes a target accepts depend on its database
      kind (string): The target kind, as the spec spells it
      connector (connector): The connection reference; its id is passed as connection
      connector__kind (string): Kind of the connection: 'bigquery'
      connector__type (string): 'connector' for a saved connection
      format__properties__parquetBatchRows (integer): Number of rows written to the staging Parquet file per batch. Larger batches produce larger row groups at the cost of more memory. Only applies when the connection has a GCS bucket. Leave empty to use the default of 10000.
      format__properties__useDropAndCreate (boolean): For the overwrite write mode - drop and recreate the table instead of truncating it in place. Requires the DROP privilege.
      properties__tableFullName__database (string): Name of the database where the table resides, e.g. production or analytics_db or dev_warehouse. Top level container in data warehouse hierarchy
      properties__tableFullName__name (string): Name of the table itself, e.g. customers or orders or fact_sales. Actual table identifier within the schema
      properties__tableFullName__schema (string): Name of the schema within the database, e.g. public or dbo or sales_schema. Second level container for organizing tables
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false
-#}
{% macro write_bigquery(connection=none, format=none) %}
    {%- set definition = {'kind': 'BigQueryTarget', 'connection': connection, 'format': format} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
