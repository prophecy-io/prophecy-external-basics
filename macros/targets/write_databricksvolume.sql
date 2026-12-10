{#- write_databricksvolume: export a model's output to a DatabricksVolumeTarget.

    Mount it in the model's config, never in the model body. The SELECT defines WHAT is written;
    this call defines WHERE and HOW, and the orchestrator moves the data after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_databricksvolume(
              connection = '<connection name>',
              path = '/Volumes/<catalog>/<schema>/<volume>/exports/file.csv',
              format = 'csv'
          )
      ) }}

      with orders as (select * from db.schema.orders)
      select region, sum(amount) as total from orders group by region

    Transform and write can be in the same model, as above.
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (string): Connection name
      path (string): File path
      format (string): File or table format: 'csv' or 'json' or 'parquet' or 'xlsx' or 'xml'
      kind (string): The target kind, as the spec spells it
      compression__kind (string): Compression type (e.g., gzip, zstd, lz4, snappy, zlib, lzo, uncompressed)
      connector (connector): The connection reference; its id is passed as connection
      connector__kind (string): Kind of the connection: 'databricks'
      connector__type (string): 'connector' for a saved connection
      encryption__key (string): Secret key for the key-based algorithms (Encryption Key in the UI). Not used for unencrypted or fabric-key
      encryption__kind (string): Encryption algorithm (Encryption Algorithm in the UI). One of unencrypted, fabric-key (Prophecy KMS key of the fabric), aes192, aes256, blowfish, cast5, des, triple-des, twofish. Default is unencrypted
      encryption__mac__key (string): HMAC secret key (Hash Key in the UI)
      encryption__mac__kind (string): HMAC algorithm (Hash Algorithm in the UI). One of hmac-sha256, hmac-sha384, hmac-sha512, hmac-sha1, hmac-ripemd160
      format__properties__WriteMethod (string, format 'csv' or 'xlsx'): csv: Method for writing CSV data. Values: SingleFile (default) writes all data to a single file; MultiFileData writes one file per unique value of the file column. Default is SingleFile; xlsx: Method for writing Excel data. Values: SingleSheetData (default) writes all data to one sheet; MultiSheetData writes one sheet per unique value of sheetColumnName; MultiFileData writes one file per unique value of the file column. Determines workbook structure and data organization
      format__properties__allowEmptyColumnNames (boolean, format 'csv'): When true allows columns without names in the header row. Empty column names are auto-generated. When false raises an error if header contains empty column names. Default is true
      format__properties__allowLazyQuotes (boolean, format 'csv'): When true allows quoted fields to contain unescaped quotes. Relaxes strict CSV parsing rules. Useful for malformed CSV files. When false enforces strict quoting rules. Default is false
      format__properties__allowReadingIncompleteRows (boolean, format 'csv'): When true allows reading incomplete rows. When false raises an error if a row has less columns than the header. Default is false
      format__properties__attributePrefix (string, format 'xml'): Prefix for column names that should be written as XML attributes instead of child elements. Default is @
      format__properties__comment (string, format 'csv'): Character that indicates comment lines in CSV files. Lines starting with this character are ignored during reading. Commonly set to hash or double-slash. Must be a single character. Empty by default with no comments
      format__properties__defaultColumnPrefix (string, format 'csv'): Prefix for auto-generated column names when header is false or when header cells are empty. Column index is appended to the prefix, e.g. prefix F produces F1, F2. When unset, CSV uses legacy _c0, _c1 naming and XLSX uses Column-1 or Column_1 in cell ranges
      format__properties__enableIndent (boolean, format 'json'): When true, formats JSON with indentation for readability (pretty-print). When false, writes compact JSON without whitespace. Default is false. Enable for human-readable output, disable for smaller file size
      format__properties__enableSchemaMerging (boolean, format 'csv'): When true and several files are read, builds the schema from the columns of every file instead of the saved schema; a column missing from a file is null there. Cannot be combined with masterSchemaFilePath. Default is false
      format__properties__encoding (string, format 'csv'): Character encoding of the CSV file. Default is UTF-8. Other common values include ISO-8859-1 or Windows-1252 or ASCII. Used to correctly decode text from files with different encodings
      format__properties__escapeHtml (boolean, format 'json'): When true, escapes HTML characters (less-than, greater-than and ampersand) in JSON strings for safe embedding in HTML. When false, writes HTML characters as-is. Default is true. Disable if JSON will not be embedded in HTML for slightly smaller output
      format__properties__excelTargetMode (string, format 'xlsx'): How to write the XLSX target. NewFile - write a brand new workbook to the target path, replacing any file already there in full and losing its other sheets. FromTemplate - write a brand new workbook built from a separate template file, also replacing the target in full. OverwriteBase - open the existing target file and write only the selected sheet in it, leaving all other sheets and their positions untouched, creating the sheet or the file when either is missing. WriteMethod decides whether that sheet is overwritten or written over
      format__properties__header (boolean, format 'csv' or 'xlsx'): csv: Whether the first row of CSV file contains column headers. When true first row is treated as column names. When false columns are auto-numbered as col0 and col1 etc. Default is true; xlsx: Whether to write column headers in the first row. When true, writes column names as first row. When false, starts writing data from first row. Default is true. Essential for self-documenting Excel files
      format__properties__ignoreCellFormatting (boolean, format 'xlsx'): When true, writes plain values without any cell formatting. When false, applies default Excel formatting. Default is true. Set to false for formatted Excel output with colors, fonts, etc
      format__properties__indentation (integer, format 'json'): Number of spaces to use for each indentation level when enableIndent is true. Valid range is 1-64. Default is 2. Common values are 2 or 4 spaces. Ignored when enableIndent is false
      format__properties__lineSep (boolean, format 'csv'): When true, uses Windows-style line endings (CRLF, \r\n). When false, uses Unix-style line endings (LF, \n). Default depends on platform. Use true for Windows compatibility, false for Unix/Linux systems
      format__properties__multiDoc (boolean, format 'json'): When true, writes each record as a separate JSON document per line (NDJSON/JSON Lines format). When false, writes a single JSON array. Default is false. Enable for streaming JSON output or when processing large datasets
      format__properties__multiFileWriteFileColumnName (string, format 'csv' or 'xlsx'): Column name to use for the file name when writing to multiple files
      format__properties__multiFileWriteFilePrefix (string, format 'csv' or 'xlsx'): csv: Prefix for the file name when writing to multiple files. Optional - leave empty for no prefix; xlsx: Prefix for the file name when writing to multiple files
      format__properties__multiFileWriteFileSuffix (string, format 'csv'): Suffix for the file name when writing to multiple files. Added before the .csv extension. Optional - leave empty for no suffix
      format__properties__multiFileWriteIncludeFileColumn (boolean, format 'csv'): When true, the file column is included as a column in each output file. When false, it is used only to split the data and is dropped from the output. Default is true
      format__properties__multiFileWriteSheetName (string, format 'xlsx'): Column name to use for the sheet name when writing to multiple files
      format__properties__nullAsEmptyString (boolean, format 'csv'): When true, null values are written as empty fields instead of the Null Value string. Takes precedence over Null Value. Use it when the consumer expects blanks for missing values. In a file with a single column the empty field is written as "" so that the row is not a blank line. Default is false
      format__properties__nullValue (string, format 'csv' or 'xml'): csv: String value to be interpreted as NULL or missing values in CSV. Empty string by default. Common values include NULL or NA or N/A. Used to identify null values during reading and writing; xml: String to write for null values. If empty, nulls are omitted
      format__properties__password (string, format 'xlsx'): Password to encrypt the output Excel file. When provided, creates a password-protected workbook. Leave empty for unprotected files. Use to secure sensitive data in Excel workbooks
      format__properties__quoteChar (string, format 'csv'): Character used to enclose every CSV field, e.g. a double quote or single quote. Must be a single character. When set, every field is wrapped in this character, escaping any occurrence of it already inside the field by doubling it, except a field whose value is already fully enclosed in this character, which is written unchanged. When left empty, no enclosure is forced and fields are auto-quoted only when they contain the separator, a quote character, or a newline
      format__properties__rawContent (boolean, format 'xml'): When true, the content column is written to the file exactly as given, one value per row separated by a newline. No XML declaration, root, row or column tags are added and Root Tag, Row Tag, XML Declaration, Attribute Prefix and Value Tag are ignored. Use it when the XML document is built upstream. Default is false
      format__properties__rawContentColumn (string, format 'xml'): String column holding the pre-built XML when Raw Content is true. Other columns are ignored. Optional when the input has exactly one column
      format__properties__rootTag (string, format 'xml'): Name of the root XML element that wraps all row elements. Default is root. Example: <root><row>...</row></root>. Same as Root Tag in the UI.
      format__properties__rowTag (string, format 'xml'): XML tag name for each data row/record. Default is row. Must be a valid XML element name.
      format__properties__separator (string, format 'csv'): Character used as field delimiter or separator in CSV files. Default is comma. Other common values include semicolon or tab or pipe. Must be a single character
      format__properties__sheetColumnName (string, format 'xlsx'): Column name to use for the sheet name when writing to multiple files
      format__properties__sheetName (string, format 'xlsx'): Name of the Excel sheet to write data to when WriteMethod is Single Sheet. Default is Sheet1. Can be any valid Excel sheet name. Used to organize data in specific sheets within the workbook
      format__properties__skipIfZeroRows (boolean, format 'xlsx'): Skip writing header row if input table is empty
      format__properties__skipTopRows (integer, format 'csv'): Number of rows to skip at the beginning of the file before reading data. When header is true, row skipTopRows+1 is treated as the header row. When header is false, row skipTopRows+1 is the first data row. Default is 0
      format__properties__startCell (string, format 'xlsx'): Starting cell (e.g. A1 or C3) to write header/data in the target sheet. Default is A1. When header is true, header is written at this cell and data starts from the next row
      format__properties__timeCustomFormat (string, format 'xlsx'): Custom Excel format string for time columns. Examples: h:mm:ss AM/PM or HH:mm:ss or h:mm. Used to control how time values are displayed in Excel cells. Overrides default time formatting when useSchema is true
      format__properties__useSchema (boolean, format 'xlsx'): When true, applies data type formatting to cells based on schema (dates as dates or numbers as numbers). When false, writes all values as general format. Default is false. Enable for proper Excel data type representation
      format__properties__valueTag (string, format 'xml'): Tag name used for simple scalar values when needed. Default is _VALUE
      format__properties__writeRaw (boolean, format 'csv'): When true, every value is written exactly as given with no enclosure and no escaping - no quotes are added and embedded quotes are not doubled - while the separator, line terminator and encoding still apply. Use it for byte-exact delivery of pre-formatted lines, e.g. a single column holding a complete delimited or fixed-width record. Field Enclosed By is ignored when this is on. Values containing the separator or a newline are not protected. Default is false
      format__properties__xmlDeclaration (string, format 'xml'): XML declaration content written at the start of the document. Provide only the inner content without the surrounding <? ?> markers (e.g. version="1.0" encoding="UTF-8" standalone="yes"). Matches Spark's xml writer 'declaration' option.
      properties__addExcelTemplatePath (boolean): When true, use an Excel template file and write data starting from StartCell for XLSX format
      properties__excelTemplatePath (string): Path to the Excel template file in Databricks Volume to use for XLSX format output
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false
-#}
{% macro write_databricksvolume(connection=none, path=none, format=none) %}
    {%- set definition = {'kind': 'DatabricksVolumeTarget', 'connection': connection, 'path': path, 'format': format} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
