CREATE INDEX IF NOT EXISTS idx_raw_orders_order_id       ON raw_orders (order_id);
CREATE INDEX IF NOT EXISTS idx_raw_orders_customer_id    ON raw_orders (customer_id);
CREATE INDEX IF NOT EXISTS idx_raw_items_order_id        ON raw_order_items (order_id);
CREATE INDEX IF NOT EXISTS idx_raw_items_product_id      ON raw_order_items (product_id);
CREATE INDEX IF NOT EXISTS idx_raw_reviews_order_id      ON raw_order_reviews (order_id);
CREATE INDEX IF NOT EXISTS idx_raw_customers_customer_id ON raw_customers (customer_id);
CREATE INDEX IF NOT EXISTS idx_raw_products_product_id ON raw_products (product_id);
CREATE INDEX IF NOT EXISTS idx_raw_category_translation_category_name ON raw_category_translation (product_category_name);
--สร้าง index เพิ่มประสิทธิภาพในการใช้งาน join