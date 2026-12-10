{#- write_hana: export a model's output to a HANATarget.

    Mount it in the model's config, never in the model body. The SELECT defines WHAT is written;
    this call defines WHERE and HOW, and the orchestrator moves the data after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_hana(
              connection = '<connection name>',
              format = 'hana'
          )
      ) }}

      with orders as (select * from db.schema.orders)
      select region, sum(amount) as total from orders group by region

    Transform and write can be in the same model, as above.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (string): Connection name
      format (string): File or table format: 'hana'
      kind (string): The target kind, as the spec spells it
      connector (connector): The connection reference; its id is passed as connection
      connector__kind (string): Kind of the connection: 'hana'
      connector__type (string): 'connector' for a saved connection
      format__properties__columnInfo (object): Generated and identity columns of the table, by column name: their generation type, expression and data type. Filled from the table, not set by hand
      format__properties__postSql (string): SQL statement(s) executed against the connection after the actual table write. Multiple statements can be separated by semicolons.
      format__properties__preSql (string): SQL statement(s) executed against the connection before the actual table write. Multiple statements can be separated by semicolons.
      format__properties__useDropAndCreate (boolean): For the overwrite write mode - drop and recreate the table instead of truncating it in place. Requires the DROP privilege (applicable for Wipe & replace Table mode).
      format__properties__writeOptions__batchSize (integer): Number of rows written per batch; with parallelism, that many batches are held in memory at once
      format__properties__writeOptions__entityConfig__check_cols (array): Columns compared to detect a changed row when strategy is check; empty compares every column
      format__properties__writeOptions__entityConfig__incremental_predicates (array): Raw SQL predicates added to the merge's ON clause, or used as the DELETE condition of replace_where. Postgres only
      format__properties__writeOptions__entityConfig__invalidate_hard_deletes (boolean): When true, SCD2 closes the current version of rows that are gone from the source. Default is false
      format__properties__writeOptions__entityConfig__merge_exclude_columns (array): Columns a merge leaves unchanged on a match
      format__properties__writeOptions__entityConfig__merge_update_columns (array): Columns a merge updates on a match; empty updates every column
      format__properties__writeOptions__entityConfig__not_matched_by_source_action (string): What a merge does to table rows whose key is not in the source: delete, or update set <assignments>. Postgres only
      format__properties__writeOptions__entityConfig__not_matched_by_source_condition (string): SQL predicate limiting which unmatched table rows not_matched_by_source_action applies to; table columns are DBT_INTERNAL_DEST.<column>. Postgres only
      format__properties__writeOptions__entityConfig__on_schema_change (string): What a merge does when the source columns differ from the table's: ignore, fail, append_new_columns or sync_all_columns. Postgres only
      format__properties__writeOptions__entityConfig__scd2_active_column (string): SCD2 column marking the current row version. Default is is_active
      format__properties__writeOptions__entityConfig__scd2_end_time_column (string): SCD2 column holding when a row version stopped being current. Default is end_time
      format__properties__writeOptions__entityConfig__scd2_start_time_column (string): SCD2 column holding when a row version became current. Default is start_time
      format__properties__writeOptions__entityConfig__strategy (string): How SCD2 detects a changed row: timestamp compares updated_at, check compares check_cols. Default is check
      format__properties__writeOptions__entityConfig__unique_key (array): Columns that identify a row; a merge matches source and target rows on them
      format__properties__writeOptions__entityConfig__updated_at (string): Column holding when a source row last changed. Used when strategy is timestamp
      format__properties__writeOptions__mergeApproach (string): How a merge applies the rows: columns, scd2, delete+insert, delete_and_insert, delete, insert_overwrite or replace_where
      format__properties__writeOptions__parallelism (integer): Number of batches written at the same time
      format__properties__writeOptions__useDropAndCreate (boolean): For the overwrite write mode: drop and recreate the table instead of truncating it in place. Requires the DROP privilege
      format__properties__writeOptions__writeMode (string): How rows are written to the table: overwrite, append, errorIfExists, merge, insert, update, delete or truncate_insert; the modes a target accepts depend on its database
      properties__tableFullName__database (string): Name of the database where the table resides, e.g. production or analytics_db or dev_warehouse. Top level container in data warehouse hierarchy
      properties__tableFullName__name (string): Name of the table itself, e.g. customers or orders or fact_sales. Actual table identifier within the schema
      properties__tableFullName__schema (string): Name of the schema within the database, e.g. public or dbo or sales_schema. Second level container for organizing tables
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false
-#}
{% macro write_hana(connection=none, format=none) %}
    {%- set definition = {'kind': 'HANATarget', 'connection': connection, 'format': format} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
