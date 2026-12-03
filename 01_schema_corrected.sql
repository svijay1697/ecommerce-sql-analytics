-- ============================================================================
-- E-COMMERCE ANALYTICS (OLIST-MODELED) - DATABASE SCHEMA (CORRECTED)
-- Compatible with MySQL 8.0+ / MariaDB (utf8mb4_general_ci)
-- ============================================================================

DROP DATABASE IF EXISTS ecommerce_analytics;

CREATE DATABASE ecommerce_analytics
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_general_ci;

USE ecommerce_analytics;

CREATE TABLE category_translation (
  product_category_name VARCHAR(100) NOT NULL,
  product_category_name_english VARCHAR(100) DEFAULT NULL,
  PRIMARY KEY (product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE customers (
  customer_id VARCHAR(50) NOT NULL,
  customer_unique_id VARCHAR(50) NOT NULL,
  customer_zip_code_prefix VARCHAR(10) DEFAULT NULL,
  customer_city VARCHAR(100) DEFAULT NULL,
  customer_state VARCHAR(10) DEFAULT NULL,
  PRIMARY KEY (customer_id),
  INDEX idx_customers_unique_id (customer_unique_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE products (
  product_id VARCHAR(50) NOT NULL,
  product_category_name VARCHAR(100) DEFAULT NULL,
  product_name_length INT DEFAULT NULL,
  product_description_length INT DEFAULT NULL,
  product_photos_qty INT DEFAULT NULL,
  product_weight_g INT DEFAULT NULL,
  product_length_cm INT DEFAULT NULL,
  product_height_cm INT DEFAULT NULL,
  product_width_cm INT DEFAULT NULL,
  PRIMARY KEY (product_id),
  INDEX idx_products_category (product_category_name),
  CONSTRAINT fk_products_category
    FOREIGN KEY (product_category_name) REFERENCES category_translation(product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE orders (
  order_id VARCHAR(50) NOT NULL,
  customer_id VARCHAR(50) NOT NULL,
  order_status VARCHAR(30) NOT NULL,
  order_purchase_timestamp DATETIME NOT NULL,
  order_approved_at DATETIME DEFAULT NULL,
  order_delivered_carrier_date DATETIME DEFAULT NULL,
  order_delivered_customer_date DATETIME DEFAULT NULL,
  order_estimated_delivery_date DATETIME DEFAULT NULL,
  PRIMARY KEY (order_id),
  INDEX idx_orders_customer_id (customer_id),
  INDEX idx_orders_status (order_status),
  INDEX idx_orders_purchase_ts (order_purchase_timestamp),
  CONSTRAINT fk_orders_customer
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE order_items (
  order_id VARCHAR(50) NOT NULL,
  order_item_id INT NOT NULL,
  product_id VARCHAR(50) NOT NULL,
  seller_id VARCHAR(50) DEFAULT NULL,
  shipping_limit_date DATETIME DEFAULT NULL,
  price DECIMAL(10,2) NOT NULL,
  freight_value DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (order_id, order_item_id),
  INDEX idx_order_items_product_id (product_id),
  CONSTRAINT fk_order_items_order
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
  CONSTRAINT fk_order_items_product
    FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE payments (
  order_id VARCHAR(50) NOT NULL,
  payment_sequential INT NOT NULL,
  payment_type VARCHAR(50) NOT NULL,
  payment_installments INT NOT NULL DEFAULT 1,
  payment_value DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (order_id, payment_sequential),
  CONSTRAINT fk_payments_order
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Row count verification query (run after loading data)
SELECT 'category_translation' AS table_name, COUNT(*) AS row_count FROM category_translation
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'payments', COUNT(*) FROM payments;
