--Q1 ยอดขายรายเดือน เเละ pct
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

--หมวดสินค้าและรัฐที่ทำรายได้สูงสุด (RANK + สัดส่วน)
-- Q2.1 Top 10 หมวดสินค้าที่ทำรายได้สูงสุด
SELECT
    category,
    ROUND(SUM(price)::numeric, 2) AS revenue,
    ROUND((100.0 * SUM(price) / SUM(SUM(price)) OVER ())::numeric, 1) AS share_pct,
    RANK() OVER (ORDER BY SUM(price) DESC) AS revenue_rank
FROM items_clean
GROUP BY category
ORDER BY revenue_rank
LIMIT 10;
-- Q2.2 ยอดขายและจำนวนออเดอร์แยกตามรัฐของลูกค้า
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(i.price)::numeric, 2) AS revenue
FROM orders_clean o
JOIN customers_clean c ON c.customer_id = o.customer_id
JOIN items_clean i     ON i.order_id = o.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;

--Q3: ส่งช้ากระทบคะแนนรีวิวยังไง
--Q3.1 วันที่เลทส่งผลยังไงต่อคะเเนนรีวิว
SELECT
    CASE
        WHEN o.days_late <= 0 THEN 'on time or early'
        WHEN o.days_late BETWEEN 1 AND 3 THEN 'late 1-3 days'
        WHEN o.days_late BETWEEN 4 AND 7 THEN 'late 4-7 days'
        ELSE '4 late 8+ days'
    END AS delivery_bucket,
    COUNT(*)                          AS orders,
    ROUND(AVG(r.review_score), 2)     AS avg_review,
    ROUND(100.0 * AVG((r.review_score <= 2)::int), 1) AS pct_bad_review
FROM orders_clean o
JOIN reviews_clean r ON r.order_id = o.order_id
GROUP BY 1
ORDER BY 1;

--Q3.2 รัฐที่ส่งช้าสุด
SELECT
    c.customer_state,
    COUNT(*) AS orders,
    ROUND(100.0 * AVG(o.is_late::int), 1) AS pct_late
FROM orders_clean o
JOIN customers_clean c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
HAVING COUNT(*) >= 200
ORDER BY pct_la

--Q4 ลูกค้าซื้อซ้ำ
WITH per_customer AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS order_count
    FROM orders_clean o
    JOIN customers_clean c ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*)                                           AS customers,
    COUNT(*) FILTER (WHERE order_count >= 2)           AS repeat_customers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE order_count >= 2) / COUNT(*), 2) AS repeat_rate_pct
FROM per_customer;
