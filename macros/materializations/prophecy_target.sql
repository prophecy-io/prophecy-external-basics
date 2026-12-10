{#- prophecy_target: the materialization of a model whose output a target exports. dbt
    writes nothing to the warehouse and creates no relation. The model's SELECT defines what is
    written; the prophecy_target config defines where and how, and the orchestrator writes it
    after dbt runs:

      {{ config(
          materialized = 'prophecy_target',
          prophecy_target = prophecy_external_basics.write_s3(
              connection = 's3_exports',
              path = '/exports/orders_by_region.csv',
              format = 'csv',
              format__properties__header = true
          )
      ) }}

      select region, sum(amount) as total from {{ ref('orders') }} group by region

    prophecy_target is a call of one of the macros in macros/targets/, with the package name;
    each lists every argument it accepts.
-#}
{% materialization prophecy_target, default %}

  {{ run_hooks(pre_hooks) }}

  {%- call statement('main', fetch_result=False) -%}
    -- prophecy_target materialization: nothing is written to the warehouse
    select 1 where 1 = 0
  {%- endcall -%}

  {{ run_hooks(post_hooks) }}

  {# No relation is created, so nothing to hand back for catalog/cache updates. #}
  {{ return({'relations': []}) }}

{% endmaterialization %}
