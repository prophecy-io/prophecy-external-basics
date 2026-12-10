{#- directory: List the files and folders in a folder of a file store, one row per entry

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_orchestrated": prophecy_external_basics.directory(
            connector = {'kind': '<kind>', 'type': 'connector', 'properties': {'id': '<connection name>'}},
            integration = '<integration>',
            path = '<path>'
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connector (connection): The connection to list through; its kind matches integration
      integration (string): Where to list: databricks (Unity Catalog volumes), s3, sftp, onedrive, sharepoint, smartsheet or snowflake (stage)
      path (string): Folder to list, in the integration's form: databricks '/Volumes/catalog/schema/volume/folder'; s3 a folder in the connection's bucket, e.g. 'landing/2026' (an s3://bucket/ prefix is ignored); sftp a server path, e.g. '/home/user/incoming'; onedrive or sharepoint a folder in the drive, e.g. '/Reports'; snowflake a stage path, e.g. '@my_stage/folder'
      addSheetNameColumn (boolean): When true, adds a sheet_name column: each .xlsx file gives one row per sheet, and other entries get an empty sheet_name. Default is false
      password (string): Password for opening password-protected .xlsx files when addSheetNameColumn is true; the same password is used for every file. Empty for unprotected files
      pattern (string): Keeps only entries whose name matches, e.g. '*.csv' or 'data_*'. Matches the name, not the path; * and ? only. Empty keeps everything
      recursive (boolean): When true, also lists everything inside subfolders. Default is false
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro directory(connector=none, integration=none, path=none) %}
    {%- set definition = {'connector': connector, 'integration': integration, 'path': path} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
