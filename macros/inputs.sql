{#- inputs: what an orchestration gem reads, in input order: argument N is the gem's input
    inN (in0, in1, ...). Pass each input positionally: a ref (the model can be ephemeral), a
    source, or one output port of a multi-output model through prophecy_model_multi_output.
    Mount the call in a prophecy_orchestrated model's config under prophecy_inputs; leave
    prophecy_inputs out for a gem that reads nothing.

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(
            ref('orders'),
            prophecy_model_multi_output(ref('split_orders'), 1),
            source('raw', 'customers')
          ),
          "prophecy_orchestrated": prophecy_external_basics.email(
            connection = 'smtp_1',
            to = ['team@example.com'],
            subject = 'Daily orders',
            includeData = true
          )
      }) }}

    Here in0 is orders, in1 is output port 1 of split_orders and in2 is raw.customers. It
    returns each input's relation name as a string, in order, for the orchestrator to read.
-#}
{% macro inputs() %}{{ return(varargs | map('string') | list) }}{% endmacro %}
