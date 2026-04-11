from snowflake.snowpark import Session


def refresh_mart(session: Session, source_table: str, target_table: str) -> str:
    source_df = session.table(source_table)
    aggregated = source_df.group_by("REGION").agg(
        {"REVENUE": "sum", "ORDER_ID": "count"}
    )
    aggregated.write.mode("overwrite").save_as_table(target_table)
    return f"Successfully refreshed {target_table}"


# Requires an active session to register
# session.sproc.register(
#     func=refresh_mart,
#     name="refresh_mart",
#     is_permanent=True,
#     stage_location="@my_stage",
#     replace=True,
# )
