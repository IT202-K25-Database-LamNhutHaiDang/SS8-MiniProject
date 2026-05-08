CREATE DATABASE sales_management_system;
USE sales_management_system;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    gender TINYINT NOT NULL,
    birth_date DATE NOT NULL
);

CREATE TABLE Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    category_id INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Category(category_id)
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Order_Detail (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

INSERT INTO Customer(full_name, email, gender, birth_date)
VALUES
('Nguyen Van An', 'an@gmail.com', 1, '2001-05-12'),
('Tran Thi Bich', 'bich@gmail.com', 0, '2003-07-21'),
('Le Hoang Nam', 'nam@gmail.com', 1, '1999-09-15'),
('Pham Thu Ha', 'ha@gmail.com', 0, '2005-11-01'),
('Vo Minh Quan', 'quan@gmail.com', 1, '2002-03-18'),
('Dang Ngoc Linh', 'linh@gmail.com', 0, '2004-01-25');

INSERT INTO Category(category_name)
VALUES
('Dien tu'),
('Thoi trang'),
('Gia dung'),
('Sach'),
('The thao');

INSERT INTO Product(product_name, price, category_id)
VALUES
('Laptop Dell', 25000000, 1),
('iPhone 15', 30000000, 1),
('Ao Hoodie', 450000, 2),
('May giat', 12000000, 3),
('Sach SQL', 250000, 4),
('Giay Nike', 3200000, 5),
('Tai nghe Bluetooth', 1500000, 1),
('Quan Jean', 700000, 2);

INSERT INTO Orders(customer_id, order_date)
VALUES
(1, '2026-01-10'),
(2, '2026-01-15'),
(1, '2026-02-01'),
(3, '2026-02-20'),
(5, '2026-03-05'),
(2, '2026-03-18');

INSERT INTO Order_Detail(order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 1, 25000000),
(1, 7, 2, 1500000),
(2, 3, 3, 450000),
(2, 8, 1, 700000),
(3, 2, 1, 30000000),
(3, 5, 2, 250000),
(4, 4, 1, 12000000),
(5, 6, 2, 3200000),
(6, 7, 1, 1500000),
(6, 3, 2, 450000);

UPDATE Product
SET price = 27000000
WHERE product_name = 'Laptop Dell';

UPDATE Customer
SET email = 'new_an@gmail.com'
WHERE customer_id = 1;

DELETE FROM Order_Detail
WHERE order_id = 6
AND product_id = 3;

SELECT
    full_name AS 'Ho Ten',
    email AS 'Email',
    CASE
        WHEN gender = 1 THEN 'Nam'
        ELSE 'Nu'
    END AS 'Gioi Tinh'
FROM Customer;

SELECT
    full_name,
    birth_date,
    YEAR(NOW()) - YEAR(birth_date) AS age
FROM Customer
ORDER BY age ASC
LIMIT 3;

SELECT
    o.order_id,
    c.full_name,
    o.order_date
FROM Orders o
INNER JOIN Customer c
ON o.customer_id = c.customer_id;

SELECT
    c.category_name,
    COUNT(p.product_id) AS total_product
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(p.product_id) >= 2;

SELECT
    product_id,
    product_name,
    price
FROM Product
WHERE price > (
    SELECT AVG(price)
    FROM Product
);

SELECT
    *
FROM Customer
WHERE customer_id NOT IN (
    SELECT customer_id
    FROM Orders
);

SELECT
    c.category_id,
    c.category_name,
    SUM(od.quantity * od.unit_price) AS total_revenue
FROM Category c
INNER JOIN Product p
ON c.category_id = p.category_id
INNER JOIN Order_Detail od
ON p.product_id = od.product_id
GROUP BY c.category_id, c.category_name
HAVING SUM(od.quantity * od.unit_price) > (
    SELECT AVG(category_revenue)
    FROM (
        SELECT
            SUM(od2.quantity * od2.unit_price) AS category_revenue
        FROM Category c2
        INNER JOIN Product p2
        ON c2.category_id = p2.category_id
        INNER JOIN Order_Detail od2
        ON p2.product_id = od2.product_id
        GROUP BY c2.category_id
    ) AS revenue_table
) * 1.2;

SELECT
    p.product_id,
    p.product_name,
    p.price,
    c.category_name
FROM Product p
INNER JOIN Category c
ON p.category_id = c.category_id
WHERE p.price = (
    SELECT MAX(p2.price)
    FROM Product p2
    WHERE p2.category_id = p.category_id
);

SELECT DISTINCT full_name
FROM Customer
WHERE customer_id IN (
    SELECT customer_id
    FROM Orders
    WHERE order_id IN (
        SELECT order_id
        FROM Order_Detail
        WHERE product_id IN (
            SELECT product_id
            FROM Product
            WHERE category_id = (
                SELECT category_id
                FROM Category
                WHERE category_name = 'Dien tu'
            )
        )
    )
);