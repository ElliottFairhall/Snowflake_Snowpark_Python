# Snowflake Snowpark Python - Architecture and design rationale

*Last updated: 2026-11-07 · commit 2edefc322*

## 1. Purpose and scope

A learning tutorial for Snowpark Python: opening a session, building DataFrames, registering a Python UDF and a Python
stored procedure, then calling both from SQL. It is for the author's own development and for readers learning the
framework. It is not a production service, has no tests, and has not been benchmarked. The README and tutorial do not
say which kind of Snowflake account it was run against (trial, sandbox or other); that is not documented.

## 2. How this project was built

This project was built with Claude Code (Anthropic's AI coding assistant) in a complementary role. Elliott Fairhall is
the author and owner: the project is debugged, tested and used by him for learning and development, and the design
decisions below are explained so that they can be understood, questioned and learned from. The scripts are tutorial
material; the repository does not record how much of each script was run, so nothing here should be read as a claim of
full verification.

## 3. Architecture at a glance

```mermaid
graph LR
    setup["00_setup_environment.sql - (Snowflake SQL, SYSADMIN)"] -->|creates| tables["Sample tables - (Snowflake tables)"]
    client["Python client - (snowflake-snowpark-python)"] -->|opens session to| sf["Snowflake virtual warehouse - (SQL engine)"]
    client -->|registers UDF and procedure on| stage["MY_STAGE - (internal stage)"]
    sf -->|reads and writes| tables
    sql["05 and 07 SQL scripts - (Snowflake SQL)"] -->|call UDF and procedure in| sf
```

Snowpark translates DataFrame calls into SQL that runs inside Snowflake. The UDF and procedure are uploaded to an
internal stage, registered as permanent objects, and then invoked from plain SQL with no Python client involved.

## 4. Learning path

| Step | File                               | What it teaches                                                                             | Why here                                                              |
| ---- | ---------------------------------- | ------------------------------------------------------------------------------------------- | --------------------------------------------------------------------- |
| 0    | `scripts/00_setup_environment.sql` | Creates `MY_DATABASE`, `SNOWPARK_RAW`, `SNOWPARK_ANALYTICS`, a stage and three small tables | Everything later needs data and a stage                               |
| 1    | `01_session_connection.py`         | `Session.builder.configs(...)`, placeholder connection parameters                           | Nothing works without a session                                       |
| 2    | `02_active_session.py`             | `get_active_session()` for code running inside Snowflake                                    | Shows the other way to get a session, once the reader knows the first |
| 3    | `03_dataframe_basics.py`           | `table`, `select`, `filter`, `show`, `session.sql` (all commented out)                      | Lazy DataFrames come before functions that use them                   |
| 4    | `04_udf_definition.py`             | A pure Python function and the commented `@udf(...)` registration                           | A scalar function is the smallest unit of server-side Python          |
| 5    | `05_udf_sql_invocation.sql`        | Calling the UDF from SQL                                                                    | Proves the registered object outlives the Python session              |
| 6    | `06_stored_procedure.py`           | `refresh_mart` (group, aggregate, overwrite) and `session.sproc.register`                   | Procedures can write; UDFs cannot, so this follows the UDF            |
| 7    | `07_sproc_call.sql`                | `CALL refresh_mart(...)`                                                                    | Closes the loop: build in Python, run from SQL                        |

The order is documented in the tutorial's table of contents (connect, DataFrames, transformations, UDFs, procedures);
the reasons in the "Why here" column are inferred.

## 5. Design rationale

### Teach connection first, then the in-Snowflake session

- **Why:** a reader on a laptop needs `Session.builder` first; `get_active_session()` only works in a notebook or
  procedure, which the tutorial reaches later.
- **Gave up:** the in-Snowflake form is the better default for code that will be deployed, and the project's own
  Snowpark rule prefers it. Teaching the local form first puts a credentials dictionary (placeholders only) up front.
- **Alternative not taken:** start inside a Snowflake notebook and avoid credentials altogether.
- **Evidence:** inferred from the code and the tutorial's section order.

### Show the DataFrame, UDF and procedure code commented out in the scripts

- **Why:** the files are reference extracts, not runnable programs; a `session` object does not exist when the file is
  opened, so lines that need one are commented (`# Requires an active session to register`).
- **Gave up:** the scripts cannot be executed as they stand. `04_udf_definition.py` has no imports for `udf` or
  `StringType`, and its decorator is commented, so it registers nothing; the working version is in the tutorial.
- **Alternative not taken:** self-contained scripts that build a session from environment variables and run end to end.
- **Evidence:** documented in the comments in files 03, 04 and 06.

### Generic sample data in three databases

- **Why:** `SNOWPARK_RAW.SALES.ORDERS` feeding `SNOWPARK_ANALYTICS.MARTS.REVENUE_BY_REGION` mirrors a raw-to-mart layout
  the reader will meet in real work, and a handful of rows makes every result checkable by eye. Customer tiers (150000,
  210000, 12000) sit either side of the UDF thresholds so all three branches are exercised.
- **Gave up:** full isolation. `RAW` and `ANALYTICS` now carry a `SNOWPARK_` prefix (changed 2026-11-07), so they no
  longer collide with other tutorials, but `MY_DATABASE` is still a generic name that would reuse a real database of
  that name.
- **Alternative not taken:** a uniquely named tutorial database that is dropped at the end, as the Streams and Time
  Travel notebooks do.
- **Evidence:** inferred from the code. `00_setup_environment.sql` uses `IF NOT EXISTS` for databases and schemas.

### Permanent UDF and procedure with `replace=True`

- **Why:** `is_permanent=True` plus `stage_location` is what lets step 5 and step 7 call the objects from SQL in a later
  session; `replace=True` makes re-running the registration safe.
- **Gave up:** a stale object is silently overwritten, and the tutorial never drops the objects, the stage, or the mart
  table, so there is no cleanup path.
- **Alternative not taken:** temporary registration, which would disappear with the session and break the SQL calls.
- **Evidence:** inferred from the code.

### `refresh_mart` overwrites the target table

- **Why:** a full rebuild is the simplest correct refresh for a three-row aggregate and shows `save_as_table` with
  `mode("overwrite")`.
- **Gave up:** nothing is incremental, and an overwrite replaces whatever the target table held, including if the caller
  passes the wrong table name. Under this repository's SQL rules an overwrite on a populated table calls for a merge or
  a clone first; here the target is a disposable mart.
- **Alternative not taken:** append mode or `MERGE` for an idempotent incremental refresh.
- **Evidence:** inferred from the code.

### Unpinned packages and unqualified names in SQL

- **Why (inferred):** brevity for a tutorial.
- **Gave up:** `05_udf_sql_invocation.sql` selects `FROM customers` and relies on the session's current database and
  schema being `MY_DATABASE.MY_SCHEMA`. Neither registration pins a package version, which the project's Snowpark rule
  asks for.
- **Alternative not taken:** fully qualified names and pinned `packages=[...]`.
- **Evidence:** inferred from the code.

## 6. Quality and testing

There are no automated tests and no CI configuration in the project folder. Nothing in the repository records a run
against a live account. A failure would show as a Snowflake error on `CALL` or `SELECT` (for example an unknown
function) or a Python import error.

## 7. Constraints, limitations and known gaps

- Scripts 03, 04 and 06 are not executable as written (commented or missing imports).
- `README.md` lists a `data/` folder "initialised as empty"; no such folder is tracked in git.
- The Python 3.8+ badge in the README has not been checked against the Snowpark version the tutorial targets.
  `TODO: verify`
- The setup script now begins with a warning that it drops and recreates these tables (a reset step), and should only be
  run in a scratch account or clean database. Each tutorial now has its own database names (prefix `SNOWPARK_` here), so
  it no longer touches another tutorial's tables (changed 2026-11-07).
- `00_setup_environment.sql` uses `CREATE OR REPLACE TABLE` on `MY_DATABASE.MY_SCHEMA.CUSTOMERS`, `ORDERS` and
  `SNOWPARK_RAW.SALES.ORDERS`; re-running it on an environment where these hold data replaces the tables, so that data
  survives only in Time Travel.
- The scripts use `USE ROLE SYSADMIN` only; no grants are shown, so the permissions a different role would need are not
  documented.
- The SQL UDF name `categorise_revenue` is also used by the Stored Procedures and UDFs tutorial with different tier
  labels; running both in one schema makes the second replace the first.
- The tutorial's "Python 3.8+", "ML libraries" and pushdown statements are not verified by this document. `TODO: verify`

## 8. Running and extending

Setup and usage are in the [README](../README.md) and [tutorial](../Tutorial/SNOWPARK_TUTORIAL.md). To extend safely:
keep the numeric file prefixes in step with the tutorial's section order, keep the setup script as the single place that
creates sample data, and add a cleanup script (drop the procedure, function, stage and mart) before adding more
permanent registrations.

## 9. Rationale (confirmed by the owner)

Confirmed by Elliott Fairhall on 2026-11-07. This reasoning was first reconstructed from the code and commit history;
the owner has since agreed it is correct, so it is now the stated rationale rather than an inference.

- The tutorial starts with `Session.builder` because readers are assumed to be working from a local machine, not a
  Snowflake notebook.
- The scripts were deliberately left as commented reference extracts rather than runnable files, with the tutorial
  carrying the full code.
- `MY_DATABASE`, `RAW` and `ANALYTICS` were originally chosen as generic names to match the rest of the series,
  accepting the collision risk. `RAW` and `ANALYTICS` are now `SNOWPARK_`-prefixed (changed 2026-11-07).
- Permanent registration with `replace=True` was chosen so SQL-side calls in steps 5 and 7 work after the Python session
  ends.
- The overwrite in `refresh_mart` was chosen as the simplest teachable refresh, not as a recommended production pattern.
