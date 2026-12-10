{#- write_salesforce: export a model's output to a SalesforceTarget.

    Mount it in the model's config, never in the model body. The SELECT defines WHAT is written;
    this call defines WHERE and HOW, and the orchestrator moves the data after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_salesforce(
              connection = '<connection name>',
              format = 'salesforce'
          )
      ) }}

      with orders as (select * from db.schema.orders)
      select region, sum(amount) as total from orders group by region

    Transform and write can be in the same model, as above.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (string): Connection name
      format (string): File or table format: 'salesforce'
      write_mode (string): How rows are written to the table: overwrite, append, errorIfExists, merge, insert, update, delete or truncate_insert; the modes a target accepts depend on its database
      kind (string): The target kind, as the spec spells it
      connector (connector): The connection reference; its id is passed as connection
      connector__kind (string): Kind of the connection: 'salesforce'
      connector__type (string): 'connector' for a saved connection
      format__properties__bulkMode (boolean): When true, writes through the Salesforce Bulk API, which suits large volumes; when false, through the REST API. Default is false
      format__properties__description (string): Optional description of the data format. Human-readable text explaining the purpose or characteristics of this format configuration. Useful for documentation and understanding format settings in complex pipelines
      format__properties__externalId (string): External ID field used to match existing records for update, upsert and delete, e.g. Email__c. Overrides the target's externalId
      properties__externalId (string): External ID field name for upsert operations in Salesforce. Used to match existing records, e.g. Email__c or Account_ID__c. With the upsert write mode, Salesforce updates existing records or inserts new ones based on this field
      properties__objectName (string): Salesforce standard or custom object name to write data to. Examples: Account or Contact or CustomObject__c. Specifies which Salesforce object will receive the data. Required for identifying target object
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false
-#}
{% macro write_salesforce(connection=none, format=none) %}
    {%- set definition = {'kind': 'SalesforceTarget', 'connection': connection, 'format': format} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
