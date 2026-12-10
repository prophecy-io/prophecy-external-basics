{#- dynamic_input: Dynamic Input to read from an input database at runtime and dynamically choose what records are read in.

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('<seed or model>')),
          "prophecy_orchestrated": prophecy_external_basics.dynamic_input(
            tableConnector = {'kind': '<kind>', 'type': 'connector', 'properties': {'id': '<connection name>'}},
            fileConnector = {'kind': '<kind>', 'type': 'connector', 'properties': {'id': '<connection name>'}},
            readOptions = 'modifySQLQuery'
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      tableConnector (connection): Database connection configuration. Type depends on tableIntegration. Contains credentials and connection details. Used for establishing database connection for dynamic SQL queries
      fileConnector (connection): File storage connection configuration. Type depends on xlsxFileIntegration. Contains credentials and connection details. Used for accessing files from cloud or remote storage
      readOptions (string): Read mode for dynamic input. Values: modifySQLQuery for dynamic SQL with parameter substitution, dynamicReadFiles for reading XLSX files from input column paths. Determines the type of dynamic reading to perform
      appendRecordIdColumn (boolean): When true, adds a record id column as the first column of the output schema. The id counts rows in read order across every file and sheet, starting at 1. Default is false
      csvFilePathColumn (string): Name of input column containing CSV file paths to read. Each row value specifies a CSV file to load. Example: an input column file_path with values like /path/to/file1.csv. Required for CSV dynamic file reading
      defaultColumnPrefix (string): Prefix for auto-generated column names when header is false or when header cells are empty. The column index is appended directly to the prefix, e.g. prefix F produces F1, F2. Useful for Alteryx-style pipelines. When unset, defaults to legacy Column-1, Column-2 naming
      filePathColumnName (string): Name of output column to store file path. When set, adds a column with the source file path to output data. Useful for tracking data origin in dynamically read files
      fileType (string): Type of files to read for dynamic file reading. Values: fileType_XLSX for Excel files or fileType_CSV for CSV files. Determines file parsing logic. Used with xlsxFileIntegration for format-specific handling
      header (boolean): Whether XLSX files have headers. When true, first row is treated as column names. When false, columns are auto-numbered. Used for dynamic XLSX file reading
      outputMode (string): Mode for combining results from multiple reads. Values: union (stack all results) or separate (keep as separate outputs). Determines how data from multiple dynamic reads is merged
      passFieldsToOutput (array): List of input column names to pass through to output. These columns are appended to query results. Used to maintain context from input rows, e.g. batch_id or run_date
      password (string): Password for encrypted XLSX files. Used when dynamically reading password-protected Excel files. Leave empty for unprotected files. Enables reading secured spreadsheets
      recordIdColumnName (string): Name of the record id column added to the output schema. Must not match a column in the source files. Default is 'RecordId'
      replaceSpecificString (array): List of string replacement specifications for SQL query. Each entry defines a placeholder to find in sqlQuery and the input column to use as replacement value. Enables parameterized dynamic queries
        textToReplace (string): Placeholder text to find in sqlQuery, e.g. __RESTAURANT_ID__
        textToReplaceField (string): Name of the input column whose value replaces textToReplace in sqlQuery for each input row
      sheetNameColumnName (string): Name of output column to store sheet name. When set, adds a column with the Excel sheet name to output data. Useful for identifying sheet origin when reading multiple sheets
      sqlQuery (string): Base SQL query template with placeholders. Placeholders are replaced with values from input columns using replaceSpecificString mappings. Used for dynamic query generation with parameterized values
      tableIntegration (string): Database integration type for SQL queries. Values: snowflake or databricks or bigquery or redshift or mssql, etc. Used when readOptions is modifySQLQuery. Specifies which database to connect to
      templateHeaderEnabled (boolean): When true, uses a schema template to rename the merged output columns. Source is controlled by templateHeaderSource
      templateHeaderFile (string): File path on the configured file connection whose first row supplies the output column names when templateHeaderSource is file. Must be a CSV or XLSX file accessible via the same xlsxFileIntegration connection
      templateHeaderSource (string): Controls where the schema template comes from. Values: file reads the first row of templateHeaderFile on the file connection; table queries column names from templateHeaderTable on the fabric warehouse
      templateHeaderTable (string): Table portion of the fully qualified warehouse table name for schema template to form the fully qualified table name catalog.database.table
      xlsxFileIntegration (string): File integration type for dynamic file reading (XLSX or CSV). Values: databricks (Unity Catalog Volumes) or snowflake (Snowflake stages) or onedrive or sharepoint or s3 or gcs or adls or sftp. Used when readOptions is dynamicReadFiles. Specifies file storage location
      xlsxFilePathColumn (string): Name of input column containing XLSX file paths to read. Each row value specifies an XLSX file to load. Example: an input column file_path with values like /path/to/file1.xlsx. Required for XLSX dynamic file reading
      xlsxSheetColumn (string): Name of input column containing sheet names to read from XLSX files. Each row specifies which sheet to read from the file in xlsxFilePathColumn, e.g. Sheet1 or Data or Summary. Enables sheet-level control
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro dynamic_input(tableConnector=none, fileConnector=none, readOptions=none) %}
    {%- set definition = {'tableConnector': tableConnector, 'fileConnector': fileConnector, 'readOptions': readOptions} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
