-- Restaurant: fictional data for SQL practice
CREATE DATABASE `dm_restaurant` CHARACTER SET utf8mb4;
USE `dm_restaurant`;
CREATE TABLE `customers` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `menu_items` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `orders` (id INT PRIMARY KEY, `customer_id` INT NOT NULL, `menu_item_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`customer_id`) REFERENCES `customers`(id), FOREIGN KEY (`menu_item_id`) REFERENCES `menu_items`(id));
CREATE TABLE `order_items` (id INT PRIMARY KEY, `order_id` INT NOT NULL, `quantity` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`order_id`) REFERENCES `orders`(id));
INSERT INTO `customers` (id,name,city,joined_on) VALUES
(1, 'Mara Klein', 'Hamburg', '2025-01-12'),
(2, 'Jan Wolf', 'Bremen', '2025-02-12'),
(3, 'Pia Berg', 'Berlin', '2025-03-12'),
(4, 'Ali Stern', 'Hamburg', '2025-04-12'),
(5, 'Lia Haas', 'Bremen', '2025-05-12');
INSERT INTO `menu_items` (id,name,category) VALUES
(1, 'Soup', 'B'),
(2, 'Pasta', 'A'),
(3, 'Salad', 'B'),
(4, 'Tea', 'A');
INSERT INTO `orders` (id,`customer_id`,`menu_item_id`,created_on,status) VALUES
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
CREATE TABLE `chefs` (id INT PRIMARY KEY, name VARCHAR(100), specialty VARCHAR(30));
INSERT INTO `chefs` VALUES (1, 'Chef A','Pasta'), (2, 'Chef B','Soup');
CREATE TABLE `chef_items` (`chef_id` INT NOT NULL, `menu_item_id` INT NOT NULL, PRIMARY KEY (`chef_id`, `menu_item_id`), FOREIGN KEY (`chef_id`) REFERENCES `chefs`(id), FOREIGN KEY (`menu_item_id`) REFERENCES `menu_items`(id));
INSERT INTO `chef_items` VALUES (1, 2), (2, 1), (2, 3);
CREATE TABLE `order_payments` (id INT PRIMARY KEY, `order_id` INT NOT NULL, event_date DATE NOT NULL, `payment_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`order_id`) REFERENCES `orders`(id));
INSERT INTO `order_payments` (id, `order_id`, event_date, `payment_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'paid' WHEN 1 THEN 'pending' WHEN 2 THEN 'refunded' END FROM `orders`;

