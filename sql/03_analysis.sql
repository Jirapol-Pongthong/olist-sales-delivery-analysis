--ยอดขายรายเดือน เเละ pct
WITH monthly AS (
    SELECT
        o.purchase_month,
        COUNT(DISTINCT o.order_id) AS orders,
        SUM(i.price)::numeric           AS revenue
    FROM orders_clean o 
    JOIN items_clean i ON i.order_id = o.order_id
	WHERE o.purchase_month >= '2017-01-01'
      AND o.purchase_month <= '2018-08-01'
    GROUP BY o.purchase_month
)
SELECT
    purchase_month,
    orders,
    ROUND(revenue, 2) AS revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY purchase_month))
          / NULLIF(LAG(revenue) OVER (ORDER BY purchase_month), 0), 1) AS mom_growth_pct
FROM monthly
ORDER BY purchase_month;

