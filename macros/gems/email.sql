{#- email: Send an email to a list of recipients

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('<seed or model>')),
          "prophecy_orchestrated": prophecy_external_basics.email(
            connection = '<connection name>',
            to = ['<to>'],
            subject = '<subject>',
            body = '<body>',
            includeData = false,
            fileFormat = 'xlsx',
            fileName = '<fileName>',
            hasTemplate = false
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      connection (connection): SMTP connection name; required
      to (array): List of recipient email addresses, e.g. ['team@company.com']. Used when toFromColumn is false; to send to addresses from a column, use toFromColumn
      subject (string): Email subject line, sent exactly as written. Used when subjectFromColumn is false. For a different subject per row, use subjectFromColumn
      body (string): Email body, plain text or HTML (see bodyType), sent exactly as written. Used when bodyFromColumn is false. For a different body per row, use bodyFromColumn
      includeData (boolean): When true, attaches the input data as a file named fileName in fileFormat. With two inputs, the attachment is in1. Default is false
      fileFormat (string): Format of the data attachment when includeData is true. Values: csv or xlsx. Default is xlsx
      fileName (string): Name of the attachment file when includeData is true, e.g. 'daily_report.csv'. Its extension should match fileFormat
      hasTemplate (boolean): When true, wraps the body in Prophecy's email template, with a header, footer and a preview of the data. When false, sends the body as written. Default is false
      attachmentPath (string): Optional path to more files to attach, besides the data file. Can reference files in S3, ADLS, GCS or local storage
      bcc (array): List of BCC email addresses; other recipients don't see them, e.g. ['audit@company.com']. Optional. Used when bccFromColumn is false; to take BCC addresses from a column, use bccFromColumn
      bccColumn (string): Name of the in0 column holding each row's BCC addresses, comma-separated, e.g. audit_email. Used when bccFromColumn is true
      bccFromColumn (boolean): When true, reads each row's BCC addresses from bccColumn. When false, uses the bcc list. Default is false
      bodyColumn (string): Name of the in0 column holding each row's body, e.g. email_body. Used when bodyFromColumn is true
      bodyFromColumn (boolean): When true, each row's body is the value of bodyColumn, one email per row of in0. When false, uses body. Default is false
      bodyType (boolean): When true, the body is HTML. When false, plain text. Default is false
      cc (array): List of CC email addresses, e.g. ['manager@company.com']. Optional. Used when ccFromColumn is false; to take CC addresses from a column, use ccFromColumn
      ccColumn (string): Name of the in0 column holding each row's CC addresses, comma-separated, e.g. manager_email. Used when ccFromColumn is true
      ccFromColumn (boolean): When true, reads each row's CC addresses from ccColumn. When false, uses the cc list. Default is false
      showCcBcc (boolean): Only shows or hides the CC and BCC fields on the canvas; it doesn't affect sending. Default is false
      skipIfZeroRows (boolean): When true, skips the gem when its input has no rows. Default is false
      subjectColumn (string): Name of the in0 column holding each row's subject, e.g. email_subject. Used when subjectFromColumn is true
      subjectFromColumn (boolean): When true, each row's subject is the value of subjectColumn, one email per row of in0. When false, uses subject. Default is false
      toColumn (string): Name of the in0 column holding each row's recipient addresses, one or comma-separated, e.g. customer_email. Used when toFromColumn is true
      toFromColumn (boolean): When true, sends one email per row of in0, to the addresses in toColumn. When false, sends to the to list. Default is false
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro email(connection=none, to=none, subject=none, body=none, includeData=none, fileFormat=none, fileName=none, hasTemplate=none) %}
    {%- set definition = {'connection': connection, 'to': to, 'subject': subject, 'body': body, 'includeData': includeData, 'fileFormat': fileFormat, 'fileName': fileName, 'hasTemplate': hasTemplate} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
