# prophecy_external_basics

dbt macros for Prophecy's orchestration gems, sources and targets. Generated from the
orchestrator's specs by prophecy-orchestrate (pkg/cmd/gen-external-basics); do not edit by hand,
a release replaces every file.

## Calling the macros

Call them with the package name; dbt only finds a package macro that way:

    {{ config({
        "materialized": "prophecy_orchestrated",
        "prophecy_inputs": prophecy_external_basics.prophecy_inputs(ref('orders')),
        "prophecy_orchestrated": prophecy_external_basics.prophecy_email(connection = 'smtp_1', to = ['team@example.com'], subject = 'Daily orders')
    }) }}

- macros/gems/prophecy_<gem>.sql: one macro per orchestration gem; mount the call in a
  prophecy_orchestrated model's config.
- macros/sources/prophecy_read_<kind>.sql: one macro per source kind; call it as a CTE body.
- macros/targets/prophecy_write_<kind>.sql: one macro per target kind; mount the call in a
  prophecy_target model's config.
- macros/materializations/: the prophecy_orchestrated and prophecy_target materializations.
  They run nothing in the warehouse; the orchestrator does the work.

The source macros call prophecy_tmp_source(...), which the Prophecy project provides.

## Arguments: macros/prophecy_external_basics.yml

Each macro's header declares only the arguments a call usually passes first. A source call
also passes the connection and the file path by position (accepted through varargs); every
other argument is passed by name and accepted through kwargs. The full list of arguments a macro
accepts, with each one's type and description, is in macros/prophecy_external_basics.yml, under the macro's
meta.prophecy_arguments. Every argument is optional: pass only what you set.

A nested setting is one argument whose name joins its levels with __, for example
format__properties__header. A list, a free-form map or a secret is one argument, by its own name.

Fields of an entry in meta.prophecy_arguments besides name, type and description:

- applicable_for_<field>: [values]: the argument applies only when the call passes <field>
  as one of these values. Today only applicable_for_format, on the format settings of the
  sources and targets that read or write several formats, e.g. applicable_for_format: [xlsx].
- items: the argument is a list of dicts; these are the keys of each dict.

Other conditions, such as an argument used only when another one is true, are in the
descriptions.

Prophecy reads meta.prophecy_arguments to tell whether an installed version of this package
knows an argument; when it does not, it asks you to upgrade the package.

## Version

dbt_project.yml keeps a fixed version; the release is in its vars prophecy_external_basics_version, with the
prophecy-orchestrate commit it was generated from in prophecy_external_basics_orchestrate_commit.
