{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      label (string): Name of the CTE the call sits in; first positional argument
      connector (string): Connection name; second positional argument
      filePath (string): File path; third positional argument when a connection is given, else passed by name
      kind (string): The source kind, as the spec spells it
      connector__kind (string): Kind of the connection: 'smartsheet'
      format (string): File or table format: 'smartsheet'
      format__dateFormatRef (string): Date format string for parsing date columns from Smartsheet. Supports standard date format patterns like YYYY-MM-DD, DD/MM/YYYY or MM-DD-YYYY. Used to correctly interpret date values stored in Smartsheet cells
      format__description (string): Optional description of the data format. Human-readable text explaining the purpose or characteristics of this format configuration. Useful for documentation and understanding format settings in complex pipelines
      format__ignoreCellFormatting (boolean): When true, ignores cell formatting from Smartsheet and reads raw values. When false, respects cell formatting. Useful for getting unformatted data when cell display formatting differs from underlying values
      format__inferenceDataSamplingLimit (integer): Maximum number of rows to sample for automatic schema inference. Default is 1000. Higher values provide more accurate schema detection but take longer. Lower values are faster but may miss data type variations. Set to 0 to infer from all data
      format__timeFormatRef (string): Time format string for parsing time columns from Smartsheet. Supports standard time format patterns like HH:mm:ss, hh:mm:ss a or HH:mm. Used to correctly interpret time values stored in Smartsheet cells
      format__timestampFormatRef (string): Timestamp format string for parsing timestamp columns from Smartsheet. Combines date and time patterns like YYYY-MM-DD HH:mm:ss or DD/MM/YYYY hh:mm:ss a. Used to correctly interpret datetime values stored in Smartsheet cells
-#}
{% macro read_smartsheet(label=none) %}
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
