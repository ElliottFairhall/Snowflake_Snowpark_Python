# 🚀 Snowpark Python Tutorial

## 🎯 Learning Objectives

1. 🧠 Understand the concept of Snowpark and its Python API within Snowflake.

2. 🛠️ Master creating sessions, working with DataFrames, and executing transformations using Snowpark Python.

3. 🔗 Learn how to deploy Python-based stored procedures and user-defined functions (UDFs) to Snowflake.

## 📚 Table of Contents

- [🚀 Snowpark Python Tutorial](#-snowpark-python-tutorial)
  - [🎯 Learning Objectives](#-learning-objectives)
  - [📚 Table of Contents](#-table-of-contents)
    - [🎉 Introduction](#-introduction)
    - [📝 Introduction to Snowpark in Snowflake](#-introduction-to-snowpark-in-snowflake)
    - [🔗 Connecting to Snowflake with a Session](#-connecting-to-snowflake-with-a-session)
    - [📊 Working with DataFrames](#-working-with-dataframes)
    - [⚙️ Transformations and Actions](#%EF%B8%8F-transformations-and-actions)
    - [🧩 User-Defined Functions (UDFs)](#-user-defined-functions-udfs)
    - [🗄️ Stored Procedures](#%EF%B8%8F-stored-procedures)
  - [💡 Tutorial](#-tutorial)
  - [🎈 Conclusion](#-conclusion)
  - [📖 Additional Resources](#-additional-resources)
  - [⚠️ Disclaimer](#%EF%B8%8F-disclaimer)

### 🎉 Introduction

Welcome to this tutorial on Snowpark Python within Snowflake! This tutorial is designed to help you understand and
implement Snowpark in your Snowflake environment. By the end of this tutorial, you'll be able to confidently use
Snowpark's DataFrame API to build data pipelines, write UDFs, and deploy stored procedures — all using Python. So, let's
dive in! 🏊‍♀️

### 📝 Introduction to Snowpark in Snowflake

Snowpark is Snowflake's developer framework that brings the power of programming languages such as Python, Java, and
Scala directly to the Snowflake platform. Rather than writing only SQL, Snowpark allows you to use familiar DataFrame
APIs to process data where it lives — inside Snowflake — without moving it out.

The core concept is **pushdown processing**: when you write Snowpark code, the operations are translated into optimised
SQL that executes within Snowflake's compute engine. This means you get the flexibility of Python with the scalability
and governance of Snowflake.

Key benefits include:

- **DataFrame API**: A familiar, pandas-like API for querying and transforming data.
- **Server-side execution**: Code runs inside Snowflake, keeping data secure and reducing latency.
- **UDFs and Stored Procedures**: Write and deploy custom Python logic as first-class Snowflake objects.
- **Integration with ML libraries**: Use packages such as scikit-learn, XGBoost, and PyTorch within Snowflake.

### 🔗 Connecting to Snowflake with a Session

A `Session` object is the entry point for all Snowpark operations. It represents your authenticated connection to
Snowflake and provides access to databases, schemas, tables, and other objects.

```python
from snowflake.snowpark import Session

connection_parameters = {
    "account": "<your_account>",
    "user": "<your_user>",
    "password": "<your_password>",
    "role": "<your_role>",
    "warehouse": "<your_warehouse>",
    "database": "<your_database>",
    "schema": "<your_schema>",
}

session = Session.builder.configs(connection_parameters).create()
```

When running inside Snowflake (e.g., in a Snowflake Notebook or stored procedure), you can retrieve the active session
directly:

```python
from snowflake.snowpark.context import get_active_session

session = get_active_session()
```

### 📊 Working with DataFrames

A Snowpark DataFrame is a lazily-evaluated, immutable representation of a dataset. Operations on a DataFrame are not
executed until an **action** (such as `.show()`, `.collect()`, or `.count()`) is called.

```python
# Read from a table
df = session.table("MY_DATABASE.MY_SCHEMA.CUSTOMERS")

# Select specific columns
df_selected = df.select("CUSTOMER_ID", "CUSTOMER_NAME", "SEGMENT")

# Filter rows
df_filtered = df_selected.filter(df_selected["SEGMENT"] == "Enterprise")

# Show results
df_filtered.show()
```

You can also create DataFrames from SQL queries:

```python
df = session.sql("SELECT * FROM MY_DATABASE.MY_SCHEMA.ORDERS WHERE order_date >= '2026-01-01'")
df.show()
```

### ⚙️ Transformations and Actions

Snowpark provides a rich set of transformation methods that mirror common SQL operations:

| Transformation      | Snowpark Method                         | Equivalent SQL       |
| ------------------- | --------------------------------------- | -------------------- |
| Select columns      | `df.select("col1", "col2")`             | `SELECT col1, col2`  |
| Filter rows         | `df.filter(df["col"] > 100)`            | `WHERE col > 100`    |
| Group and aggregate | `df.group_by("col").agg(sum("amount"))` | `GROUP BY col`       |
| Join tables         | `df1.join(df2, df1["id"] == df2["id"])` | `JOIN ... ON`        |
| Sort rows           | `df.sort(df["col"].desc())`             | `ORDER BY col DESC`  |
| Add columns         | `df.with_column("new", lit(1))`         | `SELECT *, 1 AS new` |
| Remove duplicates   | `df.distinct()`                         | `SELECT DISTINCT`    |

**Actions** trigger execution:

- `.show()` — Displays results in the console.
- `.collect()` — Returns results as a list of `Row` objects.
- `.count()` — Returns the number of rows.
- `.to_pandas()` — Converts the result to a pandas DataFrame.
- `.write.save_as_table("TABLE_NAME")` — Writes results to a Snowflake table.

### 🧩 User-Defined Functions (UDFs)

UDFs allow you to extend Snowflake's built-in functions with custom Python logic. You can register UDFs for use in both
Python and SQL contexts.

```python
from snowflake.snowpark.functions import udf
from snowflake.snowpark.types import StringType

@udf(name="categorise_revenue", is_permanent=True, stage_location="@my_stage",
     replace=True, return_type=StringType())
def categorise_revenue(revenue: float) -> str:
    if revenue > 100000:
        return "High"
    elif revenue > 25000:
        return "Medium"
    else:
        return "Low"
```

Once registered, you can call the UDF from SQL:

```sql
SELECT customer_name, revenue, categorise_revenue(revenue) AS revenue_tier
FROM customers;
```

### 🗄️ Stored Procedures

Stored procedures allow you to encapsulate complex logic — including DDL, DML, and multi-step data processing — in a
single callable unit.

```python
from snowflake.snowpark import Session

def refresh_mart(session: Session, source_table: str, target_table: str) -> str:
    source_df = session.table(source_table)
    aggregated = source_df.group_by("REGION").agg(
        {"REVENUE": "sum", "ORDER_ID": "count"}
    )
    aggregated.write.mode("overwrite").save_as_table(target_table)
    return f"Successfully refreshed {target_table}"

session.sproc.register(
    func=refresh_mart,
    name="refresh_mart",
    is_permanent=True,
    stage_location="@my_stage",
    replace=True,
)
```

You can then call the stored procedure from SQL:

```sql
CALL refresh_mart('SNOWPARK_RAW.SALES.ORDERS', 'SNOWPARK_ANALYTICS.MARTS.REVENUE_BY_REGION');
```

## 💡 Tutorial

In this tutorial, we'll be exploring how to connect to Snowflake using Snowpark Python, read data into DataFrames,
perform transformations, and write the results back to Snowflake tables. We'll also create a UDF to categorise data and
a stored procedure to automate a refresh workflow.

By the end of this tutorial, you'll have gained a comprehensive understanding of how to leverage Snowpark Python to
build data pipelines and deploy custom logic directly within the Snowflake platform.

## 🎈 Conclusion

In conclusion, Snowpark Python is a powerful framework that brings the flexibility of Python development directly into
the Snowflake platform. By using the DataFrame API, UDFs, and stored procedures, you can build sophisticated data
pipelines, deploy machine learning models, and automate complex workflows — all whilst keeping your data secure within
Snowflake. Snowpark enables Data Engineers and Data Scientists to work in their preferred language without sacrificing
the performance, scalability, and governance that Snowflake provides.

## 📖 Additional Resources

- [Snowpark Developer Guide](https://docs.snowflake.com/en/developer-guide/snowpark/index)
- [Snowpark Python API Reference](https://docs.snowflake.com/en/developer-guide/snowpark/reference/python/latest/index)
- [Quick Start - Getting Started with Snowpark Python](https://quickstarts.snowflake.com/guide/getting_started_with_snowpark_python/)

## ⚠️ Disclaimer

Please note that whilst we strive to keep this tutorial up-to-date, Snowflake's features and capabilities may change
over time. Always refer to the [official Snowflake documentation](https://docs.snowflake.com/) for the most accurate and
current information.
