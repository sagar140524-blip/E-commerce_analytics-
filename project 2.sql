
-- customers
create table customers(
customer_id serial primary key,
name varchar(100) not null ,
email varchar (200) unique not null ,
created_at    TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP);

-- products
CREATE TABLE products (
  product_id    SERIAL PRIMARY KEY,
  name          VARCHAR(150) NOT NULL,
  category      VARCHAR(50),
  price         NUMERIC(10,2) NOT NULL CHECK (price >= 0));

-- orders
CREATE TABLE orders (
  order_id      SERIAL PRIMARY KEY,
  customer_id   INT NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
  order_date    TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  status        VARCHAR(20) NOT NULL CHECK (status IN ('Pending','Shipped','Delivered','Cancelled')));

-- order_items
CREATE TABLE orders_items (
  order_item_id SERIAL PRIMARY KEY,
  order_id      INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
  product_id    INT NOT NULL REFERENCES products(product_id),
  quantity      INT NOT NULL CHECK (quantity > 0),
  price_each    NUMERIC(10,2) NOT NULL CHECK (price_each >= 0),
  total_price   NUMERIC(12,2) GENERATED ALWAYS AS (quantity * price_each) STORED);

-- payments
CREATE TABLE payments (
  payment_id    SERIAL PRIMARY KEY,
  order_id      INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
  amount        NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
  payment_date  TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
  method        VARCHAR(20) NOT NULL CHECK (method IN ('Card','UPI','NetBanking','COD')));

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orderitems_product ON orders_items(product_id);
CREATE INDEX idx_payments_order ON payments(order_id);
CREATE INDEX idx_products_category ON products(category);

--customers
INSERT INTO customers (name,email) VALUES
('Alice','alice@example.com'),
('Bob','bob@example.com'),
('Charlie','charlie@example.com');

-- products
INSERT INTO products (name,category,price) VALUES
('Laptop','Electronics',60000),
('Phone','Electronics',30000),
('Shoes','Fashion',2000),
('Watch','Fashion',5000);

-- orders 
INSERT INTO orders (customer_id, status, order_date) VALUES
(1,'Delivered','2025-01-10'),
(2,'Shipped','2025-02-12'),
(1,'Delivered','2025-03-01'),
(3,'Pending','2025-04-01');

-- order_items
INSERT INTO orders_items (order_id, product_id, quantity, price_each) VALUES
(1,1,1,60000),
(1,3,2,2000),
(2,2,1,30000),
(3,1,1,60000),
(4,4,1,5000);

-- payments 
INSERT INTO payments (order_id, amount, method, payment_date) VALUES
(1,64000,'Card','2025-01-10'),
(2,30000,'UPI','2025-02-13'),
(3,60000,'Card','2025-03-02');

-- queries

--          total revenue 
SELECT SUM(amount) AS total_revenue FROM payments;

--        Top products by units sold:    
SELECT p.product_id, p.name, SUM(oi.quantity) AS total_sold
FROM orders_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.name
ORDER BY total_sold DESC
LIMIT 10;

--         Daily revenue (trend):
SELECT DATE(payment_date) AS sales_day, SUM(amount) AS daily_revenue
FROM payments
GROUP BY sales_day
ORDER BY sales_day;

--        Top order for each customer (window function):
SELECT customer_id, order_id, amount
FROM (
    SELECT 
        c.customer_id,
        o.order_id,
        SUM(p.amount) AS amount,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_id 
            ORDER BY SUM(p.amount) DESC
        ) AS rn
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    LEFT JOIN payments p ON o.order_id = p.order_id
    GROUP BY c.customer_id, o.order_id
) t
WHERE rn = 1;








