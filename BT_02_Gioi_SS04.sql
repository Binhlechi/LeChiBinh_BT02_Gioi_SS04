-- Tạo bảng customers
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    city VARCHAR(50)
);

-- Tạo bảng orders
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    product VARCHAR(50),
    quantity INT,
    price DECIMAL(10,2),
    order_date DATE
);

-- Insert dữ liệu vào bảng customers
INSERT INTO customers (name, city) VALUES
('An', 'Hà Nội'),
('Bình', 'HCM'),
('Cường', 'Đà Nẵng'),
('Dũng', 'Hà Nội');

-- Insert dữ liệu vào bảng orders
INSERT INTO orders (customer_id, product, quantity, price, order_date) VALUES
(1, 'Laptop', 2, 1500.00, '2025-10-01'),
(2, 'Chuột', 5, 25.50, '2025-10-02'),
(3, 'Bàn phím', 3, 120.00, '2025-10-03'),
(1, 'Laptop', 1, 1500.00, '2025-10-05'),
(4, 'Tù lạnh', 1, 800.00, '2025-10-06');
-- 1. Thêm đơn hàng mới: khách hàng "Bình" mua "Laptop" 1 cái giá 1500.00 ngày 2025-10-10
INSERT INTO orders (customer_id, product, quantity, price, order_date) 
VALUES (2, 'Laptop', 1, 1500.00, '2025-10-10');

-- Kiểm tra kết quả
SELECT * FROM orders WHERE customer_id = 2 AND product = 'Laptop';

-- 2. Cập nhật số lượng đơn hàng "Laptop" của khách hàng "An" ngày 2025-10-01 thành 3
UPDATE orders
SET quantity = 3
WHERE customer_id = (
    SELECT id 
    FROM customers 
    WHERE name = 'An'
)
AND product = 'Laptop'
AND order_date = '2025-10-01';

-- Kiểm tra kết quả
SELECT * FROM orders WHERE customer_id = 1 AND product = 'Laptop' AND order_date = '2025-10-01';

-- 3. Xóa các đơn hàng có quantity = 0
DELETE FROM orders
WHERE quantity = 0;

-- Kiểm tra kết quả
SELECT * FROM orders;

-- 4. Liệt kê tên khách hàng, sản phẩm, tổng tiền (quantity*price) cho tất cả đơn hàng, sắp xếp theo tổng tiền giảm dần
SELECT 
    customers.name AS ten_khach_hang,
    orders.product AS san_pham,
    (orders.quantity * orders.price) AS tong_tien
FROM customers
INNER JOIN orders ON customers.id = orders.customer_id
ORDER BY tong_tien DESC;

-- 5. Liệt kê các khách hàng có tổng đơn hàng > 2000 (sử dụng GROUP BY và HAVING)
SELECT 
    customers.id,
    customers.name AS ten_khach_hang,
    customers.city AS thanh_pho,
    SUM(orders.quantity * orders.price) AS tong_don_hang
FROM customers
INNER JOIN orders ON customers.id = orders.customer_id
GROUP BY customers.id, customers.name, customers.city
HAVING SUM(orders.quantity * orders.price) > 2000;

-- 6. Liệt kê các khách hàng ở Hà Nội và đã mua sản phẩm có tên chứa 'Laptop' (LIKE)
SELECT DISTINCT
    customers.id,
    customers.name AS ten_khach_hang,
    customers.city AS thanh_pho,
    orders.product AS san_pham,
    orders.quantity,
    orders.price,
    orders.order_date
FROM customers
INNER JOIN orders ON customers.id = orders.customer_id
WHERE customers.city = 'Hà Nội'
AND orders.product LIKE '%Laptop%';

-- 7. Hiển thị 3 khách hàng đầu tiên theo tổng tiền giảm dần (LIMIT/OFFSET)
SELECT 
    customers.id,
    customers.name AS ten_khach_hang,
    customers.city AS thanh_pho,
    SUM(orders.quantity * orders.price) AS tong_tien
FROM customers
INNER JOIN orders ON customers.id = orders.customer_id
GROUP BY customers.id, customers.name, customers.city
ORDER BY tong_tien DESC
LIMIT 3;