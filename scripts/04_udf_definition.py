# Requires an active session to register
# @udf(name="categorise_revenue", is_permanent=True, stage_location="@my_stage",
#      replace=True, return_type=StringType())
def categorise_revenue(revenue: float) -> str:
    if revenue > 100000:
        return "High"
    elif revenue > 25000:
        return "Medium"
    else:
        return "Low"
