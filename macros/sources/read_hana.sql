{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      label (string): Name of the CTE the call sits in; first positional argument
      connector (string): Connection name; second positional argument
      kind (string): The source kind, as the spec spells it
      connector__kind (string): Kind of the connection: 'hana'
      format (string): File or table format: 'hana'
      format__description (string): Optional description of the data format. Human-readable text explaining the purpose or characteristics of this format configuration. Useful for documentation and understanding format settings in complex pipelines
      format__inferenceDataSamplingLimit (integer): Maximum number of rows to sample for automatic schema inference. Default is 1000. Higher values provide more accurate schema detection but take longer. Lower values are faster but may miss data type variations. Set to 0 to infer from all data
      format__postSql (string): SQL statement(s) executed against the connection after the actual table read or query. Multiple statements can be separated by semicolons.
      format__preSql (string): SQL statement(s) executed against the connection before the actual table read or query. Multiple statements can be separated by semicolons.
      pathSelection (string): Selection mode for data source. Values: tableFullName to read from a table, query to execute custom SQL. Determines whether to use tableFullName or warehouseQuery for data retrieval from SAP HANA
      tableFullName__database (string): Name of the database where the table resides, e.g. production or analytics_db or dev_warehouse. Top level container in data warehouse hierarchy
      tableFullName__name (string): Name of the table itself, e.g. customers or orders or fact_sales. Actual table identifier within the schema
      tableFullName__schema (string): Name of the schema within the database, e.g. public or dbo or sales_schema. Second level container for organizing tables
      warehouseQuery__query (string): SQL query string to be executed against the data warehouse. SELECT * FROM customers WHERE status = active. Can include complex joins, aggregations, and filters. Used for custom data retrieval
-#}
{% macro read_hana(label=none) %}
    {#- The call also carries the source's visual definition (connector, format, ...), which the
        editor reads back out of it; running the model only needs the label. Jinja accepts those
        extra arguments ONLY for a macro whose body names varargs/kwargs, so keep the two lines
        below: without them every call fails with "takes no keyword argument". -#}
    {%- set _ = varargs -%}
    {%- set _ = kwargs -%}
    {#- the model's own folder IS its pipeline; read it from the tail so the answer is the
        same whether dbt reports the path with or without the models/ prefix -#}
    {%- set pipeline = model.path.split('/')[-2] -%}
    SELECT * FROM {{ prophecy_tmp_source(pipeline, label) }}
{% endmacro %}
