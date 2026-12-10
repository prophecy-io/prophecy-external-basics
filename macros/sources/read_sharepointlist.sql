{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      label (string): Name of the CTE the call sits in; first positional argument
      connector (string): Connection name; second positional argument
      kind (string): The source kind, as the spec spells it
      connector__kind (string): Kind of the connection: 'sharepoint'
      format (string): File or table format: 'sharepoint_list'
      format__description (string): Optional description of the data format. Human-readable text explaining the purpose or characteristics of this format configuration. Useful for documentation and understanding format settings in complex pipelines
      format__includeSharepointListInternalFields (boolean): When true, also reads the list's hidden SharePoint system columns. Default is false
      format__inferenceDataSamplingLimit (integer): Maximum number of rows to sample for automatic schema inference. Default is 1000. Higher values provide more accurate schema detection but take longer. Lower values are faster but may miss data type variations. Set to 0 to infer from all data
      listName (string): Display name (or internal name) of the SharePoint List to read. All items are fetched via the Graph API and delivered as JSON rows.
-#}
{% macro read_sharepointlist(label=none) %}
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
