{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      label (string): Name of the CTE the call sits in; first positional argument
      connector (string): Connection name; second positional argument
      kind (string): The source kind, as the spec spells it
      connector__kind (string): Kind of the connection: 'salesforce'
      format (string): File or table format: 'salesforce'
      format__bulk (boolean): When true, uses Salesforce Bulk API for large data volumes (better for millions of records). When false, uses standard REST API. Default is false. Enable for high-volume data extraction with better performance and higher limits
      format__description (string): Optional description of the data format. Human-readable text explaining the purpose or characteristics of this format configuration. Useful for documentation and understanding format settings in complex pipelines
      format__inferenceDataSamplingLimit (integer): Maximum number of rows to sample for automatic schema inference. Default is 1000. Higher values provide more accurate schema detection but take longer. Lower values are faster but may miss data type variations. Set to 0 to infer from all data
      format__queryAll (boolean): When true, uses queryAll API to include deleted and archived records in Salesforce. When false, uses standard query API that only returns active records. Default is false. Enable to access all historical data including soft-deleted items
      format__sampleSize (integer): Number of records to sample for automatic schema inference. Default is 1. Higher values provide more accurate schema detection but take longer. Used when schema is not explicitly provided to infer field types from sample data
      readFromSource (string): Data source type in Salesforce. Values: sfobj for standard/custom objects, soql for custom SOQL queries, saql for Salesforce Analytics queries. Determines which field (sfobj, soql or saql) is used for data retrieval
      saql (string): Salesforce Analytics Query Language (SAQL) query for reading from Salesforce Analytics. Used when readFromSource is saql. Provides access to Salesforce Analytics datasets and dashboards. Powerful for analytics workloads
      sfobj (string): Salesforce standard or custom object name. Used when readFromSource is sfobj. Examples: Account or Contact or CustomObject__c. Simple way to read all fields from a Salesforce object
      soql (string): Custom Salesforce Object Query Language (SOQL) query. Used when readFromSource is soql. Example: SELECT Id, Name FROM Account WHERE Industry = 'Technology'. Provides flexibility for complex queries with filters, JOINs and relationships
-#}
{% macro read_salesforce(label=none) %}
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
