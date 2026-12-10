{#- rest_api: Transform data using a REST API

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_orchestrated": prophecy_external_basics.rest_api(
            oAuthConnector = '<connection name>',
            credentials = {'type': 'secret', 'kind': 'prophecy', 'subKind': 'text', 'properties': {'name': '<secret name>'}},
            targetColumnName = '<targetColumnName>',
            url = '<url>',
            method = 'GET',
            body = '<body>',
            params = [{'key': '<key>', 'value': '<value>'}],
            headers = [{'key': '<key>', 'value': '<value>'}],
            parseAPIResponse = false,
            autoFlattenStruct = false,
            authType = 'none'
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      oAuthConnector (connection): The OAuth connection. Used only when authType is oauth
      targetColumnName (string): Output column holding the response; the output is the input columns plus this one
      url (string): API endpoint URL, called once per input row (once if no input); {{ column }} is the current row's value, filled in by Prophecy (e.g. 'https://api.x.com/users/{{ user_id }}')
      method (string): HTTP method for API request. Values: GET or POST or PUT or DELETE or PATCH. Determines the type of operation to perform on the API endpoint
      body (string): Request body for POST/PUT/PATCH; empty for GET/DELETE. {{ column }} is the current row's value, inserted as is, so quote text values, e.g. {"title": "{{ title }}", "userId": {{ user_id }}}
      params (array): Query parameters added to the URL, e.g. [{'key': 'id', 'value': '{{ user_id }}'}]; {{ column }} in a value is the current row's value
        key (string): Name
        value (string): Value; {{ column }} in it is the current row's value
      headers (array): HTTP headers, e.g. [{'key': 'Accept', 'value': 'application/json'}]; {{ column }} in a value is the current row's value
        key (string): Name
        value (string): Value; {{ column }} in it is the current row's value
      parseAPIResponse (boolean): Legacy response parsing flag. When parseResponseAs is absent, true maps to json and false maps to none
      autoFlattenStruct (boolean): When parsed response mode is enabled, maps top-level JSON/XML fields to output columns while nested objects and arrays stay as typed struct/array columns. When false, preserves the entire parsed response as a single struct column
      authType (string): Authentication type for API calls. Values: none or basic or bearer or api_key. Determines how credentials are sent with requests. Used with credentials field for secure API access
      credentials (secret): The stored secret to authenticate with. A login for basic auth with subKind username_password. Otherwise a token with subKind text. Not used when authType is none or oauth
      apiKeyName (string): Header or query parameter name used when authType is api_key
      apiKeyPlacement (string): Where to send the API key when authType is api_key. Values: header or query
      asyncPathQuery (string): JSON/XML path expression used to decide whether async polling should continue
      bodyType (string): Request body format. Values: json or xml or text. Used to choose default Content-Type and editor highlighting
      maxAttempts (integer): Maximum async polling attempts including the first request
      parseResponseAs (string): none keeps the raw response as text; json or xml parse it, and then the output columns must be declared (the input columns plus the parsed response)
      pollInterval (integer): Seconds to wait between async polling attempts
      retryAttempts (integer): Additional retry attempts after the first failed request
      retryDelay (integer): Seconds to wait before each retry
      retryEnabled (boolean): When enabled, retry transient network/HTTP failures
      skipIfZeroRows (boolean): When enabled, skips execution if all input data contains zero rows. Default is false. Legacy/backward-compatible field not shown in new revamp UI
      waitForAsync (boolean): When enabled, polls the API until asyncPathQuery evaluates false or maxAttempts is reached
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro rest_api(oAuthConnector=none, targetColumnName=none, url=none, method=none, body=none, params=none, headers=none, parseAPIResponse=none, autoFlattenStruct=none, authType=none, credentials=none) %}
    {%- set definition = {'oAuthConnector': oAuthConnector, 'targetColumnName': targetColumnName, 'url': url, 'method': method, 'body': body, 'params': params, 'headers': headers, 'parseAPIResponse': parseAPIResponse, 'autoFlattenStruct': autoFlattenStruct, 'authType': authType, 'credentials': credentials} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
