{#- prophecy_orchestrated: the materialization of a model that runs an orchestration gem.
    dbt runs nothing in the warehouse for it and creates no relation; the orchestrator runs the
    gem in the model's config on the relations its prophecy_inputs lists. The model is its
    config and nothing else:

      {{ config({
          "materialized": "prophecy_orchestrated",
          "prophecy_inputs": prophecy_external_basics.inputs(ref('orders')),
          "prophecy_orchestrated": prophecy_external_basics.email(
            connection = 'smtp_1',
            to = ['team@example.com'],
            subject = 'Daily orders'
          )
      }) }}

    The config keys:
      materialized           'prophecy_orchestrated'
      prophecy_inputs        what the gem reads, in input order: prophecy_external_basics.inputs(...)
                             (macros/inputs.sql); left out for a gem that reads nothing
      prophecy_orchestrated  the gem and its settings: a call of one of the macros in macros/gems/,
                             with the package name; each lists every argument it accepts
    A downstream model reads the gem's output port N with
    {{ prophecy_model_multi_output(ref('<this model>'), N) }}.
-#}
{% materialization prophecy_orchestrated, default %}

  {{ run_hooks(pre_hooks) }}

  {%- call statement('main', fetch_result=False) -%}
    -- prophecy_orchestrated materialization: the orchestrator runs this model's gem on the relations in
    -- prophecy_inputs. The model has no SQL of its own; this statement only satisfies dbt.
    select 1 where 1 = 0
  {%- endcall -%}

  {{ run_hooks(post_hooks) }}

  {{ return({'relations': []}) }}

{% endmaterialization %}
