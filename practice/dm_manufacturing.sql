-- Manufacturing: fictional data for SQL practice
CREATE DATABASE `dm_manufacturing` CHARACTER SET utf8mb4;
USE `dm_manufacturing`;
CREATE TABLE `suppliers` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `components` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `purchase_orders` (id INT PRIMARY KEY, `supplier_id` INT NOT NULL, `component_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`supplier_id`) REFERENCES `suppliers`(id), FOREIGN KEY (`component_id`) REFERENCES `components`(id));
CREATE TABLE `deliveries` (id INT PRIMARY KEY, `purchase_order_id` INT NOT NULL, `quantity` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders`(id));
INSERT INTO `suppliers` (id,name,city,joined_on) VALUES
(1, 'Supplier A', 'Hamburg', '2025-01-12'),
(2, 'Supplier B', 'Bremen', '2025-02-12'),
(3, 'Supplier C', 'Berlin', '2025-03-12'),
(4, 'Supplier D', 'Hamburg', '2025-04-12'),
(5, 'Supplier E', 'Bremen', '2025-05-12');
INSERT INTO `components` (id,name,category) VALUES
(1, 'Bolt', 'B'),
(2, 'Panel', 'A'),
(3, 'Motor', 'B'),
(4, 'Sensor', 'A');
INSERT INTO `purchase_orders` (id,`supplier_id`,`component_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `deliveries` (id,`purchase_order_id`,`quantity`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `inspectors` (id INT PRIMARY KEY, name VARCHAR(100), qualification VARCHAR(30));
INSERT INTO `inspectors` VALUES (1, 'Inspector A','QA'), (2, 'Inspector B','QC');
CREATE TABLE `inspector_components` (`inspector_id` INT NOT NULL, `component_id` INT NOT NULL, PRIMARY KEY (`inspector_id`, `component_id`), FOREIGN KEY (`inspector_id`) REFERENCES `inspectors`(id), FOREIGN KEY (`component_id`) REFERENCES `components`(id));
INSERT INTO `inspector_components` VALUES (1, 1), (2, 2), (2, 3);
CREATE TABLE `purchase_approvals` (id INT PRIMARY KEY, `purchase_order_id` INT NOT NULL, event_date DATE NOT NULL, `approval_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders`(id));
INSERT INTO `purchase_approvals` (id, `purchase_order_id`, event_date, `approval_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rejected' END FROM `purchase_orders`;

