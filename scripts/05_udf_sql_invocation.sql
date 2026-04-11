SELECT
customer_name,
revenue,
categorise_revenue(revenue) AS revenue_tier
FROM customers;
