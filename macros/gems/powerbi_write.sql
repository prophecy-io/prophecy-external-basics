{#- powerbi_write: Write data into PowerBI

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('<seed or model>')),
          "prophecy_orchestrated": prophecy_external_basics.powerbi_write(
            connection = '<connection name>',
            workspaceName = '<workspaceName>',
            datasetType = 'datasetName',
            datasetTables = [{'inputAlias': 'in0', 'overwriteSchema': 'No', 'tableName': '', 'writeMode': 'overwrite'}]
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (connection): Power BI connection name; required
      workspaceName (string): Power BI workspace name, exactly as in Power BI, e.g. 'Sales Analytics'
      datasetType (string): datasetName (default): every run creates a new dataset named datasetName; writeMode and overwriteSchema are ignored. datasetID: writes into the existing dataset datasetID, using writeMode and overwriteSchema
      datasetTables (array): One entry per input, in input order; entry N has inputAlias 'in<N>'. tableName is the Power BI table. With datasetID: writeMode 'append' or 'overwrite' (default), overwriteSchema 'Yes' or 'No' (default)
        inputAlias (string): Input this table is written from: in0, in1, ...
        overwriteSchema (string): With datasetID: Yes replaces the table's schema with the input's, No keeps it. Default is No
        tableName (string): Power BI table name
        writeMode (string): With datasetID: append or overwrite. Default is overwrite
      datasetID (string): GUID of the existing dataset to write into. Used when datasetType is datasetID
      datasetName (string): Name of the dataset each run creates. Used when datasetType is datasetName
      skipIfZeroRows (boolean): When true, skips the write when the input has no rows. Default is false
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro powerbi_write(connection=none, workspaceName=none, datasetType=none, datasetTables=none) %}
    {%- set definition = {'connection': connection, 'workspaceName': workspaceName, 'datasetType': datasetType, 'datasetTables': datasetTables} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
