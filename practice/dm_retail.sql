-- Retail store: fictional data for SQL practice
CREATE DATABASE `dm_retail` CHARACTER SET utf8mb4;
USE `dm_retail`;
CREATE TABLE `customers` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `products` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `orders` (id INT PRIMARY KEY, `customer_id` INT NOT NULL, `product_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`customer_id`) REFERENCES `customers`(id), FOREIGN KEY (`product_id`) REFERENCES `products`(id));
CREATE TABLE `order_items` (id INT PRIMARY KEY, `order_id` INT NOT NULL, `quantity` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`order_id`) REFERENCES `orders`(id));
INSERT INTO `customers` (id,name,city,joined_on) VALUES
(1, 'Nora Stein', 'Hamburg', '2025-01-12'),
(2, 'Leo Busch', 'Bremen', '2025-02-12'),
(3, 'Ella Kern', 'Berlin', '2025-03-12'),
(4, 'Paul Adler', 'Hamburg', '2025-04-12'),
(5, 'Sara Winter', 'Bremen', '2025-05-12');
INSERT INTO `products` (id,name,category) VALUES
(1, 'Notebook', 'B'),
(2, 'Mouse', 'A'),
(3, 'Monitor', 'B'),
(4, 'Cable', 'A');
INSERT INTO `orders` (id,`customer_id`,`product_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `order_items` (id,`order_id`,`quantity`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `suppliers` (id INT PRIMARY KEY, name VARCHAR(100), country VARCHAR(30));
INSERT INTO `suppliers` VALUES (1, 'Office GmbH','DE'), (2, 'Devices AG','DE');
CREATE TABLE `supplier_products` (`supplier_id` INT NOT NULL, `product_id` INT NOT NULL, PRIMARY KEY (`supplier_id`, `product_id`), FOREIGN KEY (`supplier_id`) REFERENCES `suppliers`(id), FOREIGN KEY (`product_id`) REFERENCES `products`(id));
INSERT INTO `supplier_products` VALUES (1, 1), (2, 2), (2, 3);
CREATE TABLE `order_payments` (id INT PRIMARY KEY, `order_id` INT NOT NULL, event_date DATE NOT NULL, `payment_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`order_id`) REFERENCES `orders`(id));
INSERT INTO `order_payments` (id, `order_id`, event_date, `payment_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'paid' WHEN 1 THEN 'pending' WHEN 2 THEN 'refunded' END FROM `orders`;

