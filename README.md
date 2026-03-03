# DBT Interview Project

This is a toy example replicating a DBT-based repo for a data warehouse - it is intended to function as a basic tech test to gauge understanding of DBT and data warehousing workflows in general. It is not intended to be fully functional or fully featured.

## DBT

DBT is an open-source command-line tool that enables data analysts and engineers to transform and manage data in their data warehouse. It follows a "transform, then load" approach, allowing users to define data transformations in SQL and apply them to their data before loading it into their target system.

## Key Features

- **Modularity**: DBT promotes modular code by allowing users to define reusable SQL transformations known as "models". These models can be easily plugged into other models, promoting code reuse and maintainability.
- **Version Control**: DBT integrates with version control systems like Git, allowing users to track changes made to their data transformations and collaborate with others effectively.
- **Testing**: DBT provides a testing framework that allows users to define tests to validate the integrity and quality of their data. This ensures that data transformations are working as expected and helps catch errors and inconsistencies.
- **Documentation**: DBT allows users to document their data models and transformations using Markdown, making it easier for others to understand and use the data.

## Getting Started

### Requirements

- [uv](https://docs.astral.sh/uv/)
- [docker](https://docs.docker.com/engine/install/)

### Initialise the repo

Install uv (if not already installed):

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

Use uv to install all dependencies:

```bash
uv sync
```

Activate the Python virtual environment:

```bash
source .venv/bin/activate
```

Copy `.env.example` to a `.env` file and populate values as desired:

```bash
cp .env.example .env
```

Use the Makefile target to initialise DBT, which will:

- Create a DBT profile in `~/.dbt/profiles.yml` (including the values specified in `.env`)
- Spin up a Postgres Docker container with docker compose
- Install DBT dependencies
- Verify DBT connectivity to Postgres DB using `dbt debug`

```bash
make init
```

If needed later, you can subsequently spin up the Postgres Docker container with:

```bash
make postgres_up
```

And spin it down with:

```bash
make postgres_down
```

### Using DBT

You can run dbt commands locally using your terminal - see the [DBT CLI Reference](https://docs.getdbt.com/reference/dbt-commands) for more information.

```bash
# Test the connection to your data warehouse
dbt debug

# Build and run models, tests, snapshots and seeds
dbt build

# Run all models in the project (quicker but dbt build is recommended)
dbt run

# Test the data quality of the models
dbt test

# Generate documentation for the project
dbt docs generate

# Serve the documentation on a local web server
dbt docs serve
```

## What does this project contain?

This project contains the following directories and files:

- `models` - This directory contains the SQL files that define the logic of your data transformation. Each file represents a model, which is a table or view in your data warehouse. You can organize your models into subdirectories based on their purpose or source. For example, `models/staging` contains models that load raw data from source tables, and `models/marts` contains models that aggregate and analyze data for business users.
- `tests` - This directory contains the YAML files that define the tests for your data quality. Each file represents a test suite, which is a collection of tests that apply to one or more models. You can use predefined tests provided by dbt, such as `unique`, `not_null`, or `accepted_values`, or write your own custom tests using SQL expressions. For more information about testing in dbt, see [Testing](https://docs.getdbt.com/docs/build/tests).
- `macros` - This directory contains the Jinja files that define the macros for your SQL code. Macros are reusable snippets of code that you can invoke in your models or tests. You can use predefined macros provided by dbt or the dbt-redshift package, such as `ref`, `source`, or `get_columns_in_relation`, or write your own custom macros using Jinja syntax. For more information about macros in dbt, see [Macros](https://docs.getdbt.com/docs/build/jinja-macros).
- `analysis` - This directory contains the SQL files that define the queries for your data analysis. These files are not executed by dbt, but they can be useful for exploring and validating your data using your favorite SQL client. You can use the same Jinja syntax as in your models or macros to reference other objects in your project.
- `dbt_project.yml` - This file contains the configuration of your dbt project. You can specify general settings such as your project name, version, or source paths, as well as model-specific settings such as materialization, tags, or pre- or post-hooks. For more information about dbt project configuration, see [Project configuration](https://docs.getdbt.com/docs/build/projects#project-configuration).

## References

[Official DBT documentation](https://docs.getdbt.com/).
