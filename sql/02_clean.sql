--สร้างตารางใหม่ orders_clean โดยเลือกเฉพาะคำสั่งซื้อที่มีสถานะ 'delivered' และวันที่ส่งมอบไม่เป็นค่าว่าง
CREATE TABLE orders_clean AS
SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp::timestamp          AS purchase_ts,
    o.order_purchase_timestamp::timestamp::date    AS purchase_date,
    o.order_delivered_customer_date::timestamp     AS delivered_ts,
    o.order_estimated_delivery_date::timestamp     AS estimated_ts,
    DATE_TRUNC('month', o.order_purchase_timestamp::timestamp)::date AS purchase_month,
    (o.order_delivered_customer_date::timestamp::date
       - o.order_estimated_delivery_date::timestamp::date) AS days_late,
    (o.order_delivered_customer_date::timestamp::date > o.order_estimated_delivery_date::timestamp::date) AS is_late
FROM raw_orders o
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;


-- รีวิวล่าสุดต่ออเดอร์ (กัน join แล้วยอดซ้ำ)
CREATE TABLE reviews_clean AS
SELECT DISTINCT ON (order_id)
    order_id,
    review_score,
    review_creation_date::timestamp AS review_ts
FROM raw_order_reviews
ORDER BY order_id, review_answer_timestamp::timestamp DESC;

-- ยอดขายระดับรายการสินค้า ชื่อหมวดภาษาอังกฤษ
CREATE TABLE items_clean AS
SELECT
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    i.price,
    i.freight_value,
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category
FROM raw_order_items i
LEFT JOIN raw_products p ON p.product_id = i.product_id
LEFT JOIN raw_category_translation t ON t.product_category_name = p.product_category_name;

-- ลูกค้า
CREATE TABLE customers_clean AS
SELECT customer_id, customer_unique_id, customer_city, customer_state
FROM raw_customers;

--เอาไว้ตรวจสอบ create table ที่สร้างมา
-- จำนวนออเดอร์เท่าต้นฉบับมั้ย
SELECT COUNT(*) FROM orders_clean;
SELECT COUNT(*) FROM raw_orders WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- รีวิวต้องไม่ซ้ำต่ออเดอร์
SELECT order_id, COUNT(*) FROM reviews_clean GROUP BY order_id HAVING COUNT(*) > 1;

-- หมวดunknownมีกี่รายการ
SELECT COUNT(*) FROM items_clean WHERE category = 'unknown';

