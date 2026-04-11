# Requires an active session to run
# df = session.table("MY_DATABASE.MY_SCHEMA.CUSTOMERS")

# Select specific columns
# df_selected = df.select("CUSTOMER_ID", "CUSTOMER_NAME", "SEGMENT")

# Filter rows
# df_filtered = df_selected.filter(df_selected["SEGMENT"] == "Enterprise")

# Show results
# df_filtered.show()

# From SQL directly
# df = session.sql("SELECT * FROM MY_DATABASE.MY_SCHEMA.ORDERS WHERE order_date >= '2026-01-01'")
# df.show()
