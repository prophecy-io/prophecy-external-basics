{#- pipeline: Run a pipeline within a pipeline

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('<seed or model>')),
          "prophecy_orchestrated": prophecy_external_basics.pipeline(
            pipelineName = '<pipelineName>',
            releaseVersion = '<releaseVersion>',
            parameterSet = '<parameterSet>',
            triggerCondition = 'Always',
            enableMaxTriggers = false,
            failIfChildFails = false,
            maxTriggers = 10000,
            parameters = {'<key>': '<value>'},
            iteratorMode = false
          )
      }) }}
-#}
{#- Every argument this macro accepts, all optional: pass only what you set. A nested setting joins its levels with __; an indented line is a key of each dict in the list above it.
      pipelineName (string): Name of the pipeline to run, in the project named by projectId (the current project when empty), e.g. 'daily_load'. With one input it runs once per input row (once if no input); with several inputs it runs once, after every upstream gem has finished
      releaseVersion (string): Release version (published tag) whose code the pipeline runs. Empty runs the calling pipeline's version, or for a dependency named by projectId, the version in packages.yml. Pin a version to stay on known-good code; latest follows the most recently deployed release
      parameterSet (string): Pipeline parameter set of the triggered pipeline. For the project parameter set use projectParameterSet
      triggerCondition (string): When to run, from the status column of the input (the output of an upstream Pipeline gem): Always (default), AllSuccess, AllFailed, AnySuccess or AnyFailed. A status of success counts as a successful run, any other value as a failure. With several inputs the condition is evaluated over the status rows of all inputs together. Ignored when the input has no status column. Runs it doesn't make are recorded with status skipped. Required
      enableMaxTriggers (boolean): When true, the pipeline runs at most maxTriggers times. Required for iteratorMode. Default is false
      failIfChildFails (boolean): When true, this gem fails when the called pipeline fails. When false, the failure is only recorded in the output, which has one row per run with status, run_id, start_time, end_time, error and logs. Default is false
      maxTriggers (integer): Maximum number of runs, from 1 to 10000, used when enableMaxTriggers is true. Default is 10000
      parameters (object): Values for the called pipeline's parameters, by name. Each value reaches the pipeline exactly as written, so text needs SQL quotes, e.g. {'region': "'EAST'", 'max_rows': '3'}. Jinja such as {{ var('x') }} in a value is resolved first. For a SQL-expression parameter, a value naming a text column of the input gives each run that row's value (one input only: with several inputs, input rows are not passed)
      iteratorMode (boolean): When true and the gem has no input, runs the pipeline repeatedly, up to maxTriggers times, stopping early when iterativeInputTable is empty. Needs enableMaxTriggers. Not allowed when the gem has more than one input port. Default is false
      iterationParameterName (string): Parameter of the called pipeline that gets the iteration number (1, 2, ...) on each run. Iterator mode only
      iterativeInputTable (object): Table checked before each iteration; the loop stops when it is empty. Iterator mode only
      iterativeOutputTable (object): Table whose rows replace iterativeInputTable before each iteration. Iterator mode only
      multipleInputs (boolean): Set by Prophecy from the gem's input ports. Do not set it. It is true when the gem has more than one input: triggerCondition then reads the status rows of all inputs together, and the pipeline runs once after every upstream gem has finished. Input rows are not passed to the pipeline, so parameters cannot read input columns such as in1.x; to pass them, feed a single input from a SQL gem that unions the upstream outputs
      projectId (string): Project ID of the dependency that owns the pipeline. Empty means the current project
      projectParameterSet (string): Project parameter set of the dependency project. Not used for the current project.
      outputPortSlugs (array): Output port slugs, in port order; written when the gem has two or more output ports
-#}
{% macro pipeline(pipelineName=none, releaseVersion=none, parameterSet=none, triggerCondition=none, enableMaxTriggers=none, failIfChildFails=none, maxTriggers=none, parameters=none, iteratorMode=none) %}
    {%- set definition = {'pipelineName': pipelineName, 'releaseVersion': releaseVersion, 'parameterSet': parameterSet, 'triggerCondition': triggerCondition, 'enableMaxTriggers': enableMaxTriggers, 'failIfChildFails': failIfChildFails, 'maxTriggers': maxTriggers, 'parameters': parameters, 'iteratorMode': iteratorMode} -%}
    {%- do definition.update(kwargs) -%}
    {%- for key in definition | list -%}
        {%- if definition[key] is none -%}{%- do definition.pop(key) -%}{%- endif -%}
    {%- endfor -%}
    {%- set _ = varargs -%}
    {{ return(definition) }}
{% endmacro %}
