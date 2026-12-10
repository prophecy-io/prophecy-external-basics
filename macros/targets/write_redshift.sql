{#- write_redshift: export a model's output to a RedshiftTarget.

    Mount it in the model's config, never in the model body. The SELECT defines WHAT is written;
    this call defines WHERE and HOW, and the orchestrator moves the data after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_redshift(
              connection = '<connection name>',
              format = 'redshift'
          )
      ) }}

      with orders as (select * from db.schema.orders)
      select region, sum(amount) as total from orders group by region

    Transform and write can be in the same model, as above.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (string): Connection name
      format (string): File or table format: 'redshift'
      write_mode (string): How rows are written to the table: overwrite, append, errorIfExists, merge, insert, update, delete or truncate_insert; the modes a target accepts depend on its database
      kind (string): The target kind, as the spec spells it
      connector (connector): The connection reference; its id is passed as connection
      connector__kind (string): Kind of the connection: 'redshift'
      connector__type (string): 'connector' for a saved connection
      format__properties__postSql (string): SQL statement(s) executed against the connection after the actual table write. Multiple statements can be separated by semicolons.
      format__properties__preSql (string): SQL statement(s) executed against the connection before the actual table write. Multiple statements can be separated by semicolons.
      properties__copyIamRoleArn (string): ARN of the IAM role Redshift's COPY uses to read the staged files. Required when loadStrategy is s3Copy
      properties__loadStrategy (string): How rows are loaded: insert writes them with INSERT statements; s3Copy stages them as files in S3 and loads them with COPY. Default is insert
      properties__s3StagingConnection__kind (string)
      properties__s3StagingConnection__properties (object)
      properties__s3StagingConnection__type (string)
      properties__s3StagingPrefix (string): Folder in the staging bucket the files are written under. Default is prophecy/redshift-staging/
      properties__tableFullName__database (string): Name of the database where the table resides, e.g. production or analytics_db or dev_warehouse. Top level container in data warehouse hierarchy
      properties__tableFullName__name (string): Name of the table itself, e.g. customers or orders or fact_sales. Actual table identifier within the schema
      properties__tableFullName__schema (string): Name of the schema within the database, e.g. public or dbo or sales_schema. Second level container for organizing tables
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false
-#}
{% macro write_redshift(connection=none, format=none) %}
    {%- set definition = {'kind': 'RedshiftTarget', 'connection': connection, 'format': format} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
