# 🐍 Snowflake Snowpark Python

> Architecture and design rationale: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

[![Snowflake](https://img.shields.io/badge/Snowflake-Cloud%20Data%20Platform-29B5E8?style=flat&logo=snowflake)](https://www.snowflake.com/)
[![Python](https://img.shields.io/badge/Python-3.8%2B-blue)](https://www.python.org/)
[![Status](https://img.shields.io/badge/Status-Educational-success)](https://github.com/ElliottFairhall/Snowflake_Snowpark_Python)

A comprehensive guide to **Snowpark Python**, the developer framework that brings the power of Python directly to the
Snowflake platform. This project covers the DataFrame API, User-Defined Functions (UDFs), and Stored Procedure
deployment.

______________________________________________________________________

## Key Features

- **DataFrame API**: Familiar, pandas-like syntax for pushdown data processing.
- **UDFs**: Extending Snowflake with custom Python-based logic.
- **Stored Procedures**: Encapsulating complex ELT workflows in Python.
- **Server-Side Execution**: Running code securely inside Snowflake's governed environment.

______________________________________________________________________

## Project Structure

```text
Snowflake_Snowpark_Python/
├── README.md               # You are here
├── Tutorial/
│   └── SNOWPARK_TUTORIAL.md # Step-by-step walkthrough
├── scripts/                # Extracted Python and SQL scripts
│   ├── 01_session_connection.py
│   ├── 02_active_session.py
│   ├── 03_dataframe_basics.py
│   ├── 04_udf_definition.py
│   ├── 05_udf_sql_invocation.sql
│   ├── 06_stored_procedure.py
│   └── 07_sproc_call.sql
└── data/                   # Initialised as empty
```

______________________________________________________________________

## Getting Started

> **Environment Setup:** Before beginning, execute `scripts/00_setup_environment.sql` to provision the necessary
> databases, schemas, and sample data for this project.

1. Review the **[Snowpark Python Guide](Tutorial/SNOWPARK_TUTORIAL.md)**.
2. Setup your environment following the connection parameters in `scripts/01_session_connection.py`.

______________________________________________________________________

## Author

**Elliott Fairhall** *Data Engineering Educational Series*

______________________________________________________________________

More projects on [Data Flakes](https://www.data-flakes.dev/projects/).
