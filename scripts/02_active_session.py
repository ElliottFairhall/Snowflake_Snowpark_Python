from snowflake.snowpark.context import get_active_session

# This is used when running code natively inside Snowflake
# (e.g. inside a stored procedure or Snowflake Notebook)
session = get_active_session()
