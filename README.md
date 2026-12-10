# prophecy_external_basics

dbt macros for Prophecy's orchestration gems, sources and targets. Generated from the
orchestrator's specs by prophecy-orchestrate (pkg/cmd/gen-external-basics); do not edit by hand,
a release replaces every file.

## Calling the macros

Call them with the package name; dbt only finds a package macro that way:

    {{ config({
        "materialized": "prophecy_orchestrated",
        "prophecy_inputs": prophecy_external_basics.inputs(ref('orders')),
        "prophecy_orchestrated": prophecy_external_basics.email(connection = 'smtp_1', to = ['team@example.com'], subject = 'Daily orders')
    }) }}

- macros/gems/<gem>.sql: one macro per orchestration gem; mount the call in a
  prophecy_orchestrated model's config.
- macros/sources/read_<kind>.sql: one macro per source kind; call it as a CTE body.
- macros/targets/write_<kind>.sql: one macro per target kind; mount the call in a
  prophecy_target model's config.
- macros/materializations/: the prophecy_orchestrated and prophecy_target materializations.
  They run nothing in the warehouse; the orchestrator does the work.

The source macros call prophecy_tmp_source(...), which the Prophecy project provides.

## Arguments

Each macro's header declares only the arguments a call usually passes first. A source call
also passes the connection and the file path by position (accepted through varargs); every
other argument is passed by name and accepted through kwargs. The comment above each macro's
header lists every argument it accepts, one per line, as name (type): description. Every
argument is optional: pass only what you set.

A nested setting is one argument whose name joins its levels with __, for example
format__properties__header. A list, a free-form map or a secret is one argument, by its own
name; for a list of dicts, the lines indented under it are the keys of each dict.

An argument of type connection takes the connection as the macro's usage example shows it:
its name, or a connection reference where the gem accepts connections of several kinds.

A format setting of a source or target that reads or writes several formats names the formats
it applies to after its type, for example (boolean, format 'csv' or 'xlsx'). Other conditions,
such as an argument used only when another one is true, are in the descriptions.

## Version

dbt_project.yml keeps a fixed version; the release is in its vars prophecy_external_basics_version, with the
prophecy-orchestrate commit it was generated from in prophecy_external_basics_orchestrate_commit.
