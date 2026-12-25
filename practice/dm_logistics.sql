-- Logistics: fictional data for SQL practice
CREATE DATABASE `dm_logistics` CHARACTER SET utf8mb4;
USE `dm_logistics`;
CREATE TABLE `customers` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `warehouses` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `shipments` (id INT PRIMARY KEY, `customer_id` INT NOT NULL, `warehouse_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`customer_id`) REFERENCES `customers`(id), FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses`(id));
CREATE TABLE `shipment_events` (id INT PRIMARY KEY, `shipment_id` INT NOT NULL, `weight` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`shipment_id`) REFERENCES `shipments`(id));
INSERT INTO `customers` (id,name,city,joined_on) VALUES
(1, 'Meyer GmbH', 'Hamburg', '2025-01-12'),
(2, 'Nord Handel', 'Bremen', '2025-02-12'),
(3, 'Atlas AG', 'Berlin', '2025-03-12'),
(4, 'Komet KG', 'Hamburg', '2025-04-12'),
(5, 'Delta GmbH', 'Bremen', '2025-05-12');
INSERT INTO `warehouses` (id,name,category) VALUES
(1, 'Berlin', 'B'),
(2, 'Hamburg', 'A'),
(3, 'Bremen', 'B'),
(4, 'Munich', 'A');
INSERT INTO `shipments` (id,`customer_id`,`warehouse_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `shipment_events` (id,`shipment_id`,`weight`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `carriers` (id INT PRIMARY KEY, name VARCHAR(100), transport_mode VARCHAR(30));
INSERT INTO `carriers` VALUES (1, 'Rapid','Road'), (2, 'Cargo','Rail');
CREATE TABLE `carrier_warehouses` (`carrier_id` INT NOT NULL, `warehouse_id` INT NOT NULL, PRIMARY KEY (`carrier_id`, `warehouse_id`), FOREIGN KEY (`carrier_id`) REFERENCES `carriers`(id), FOREIGN KEY (`warehouse_id`) REFERENCES `warehouses`(id));
INSERT INTO `carrier_warehouses` VALUES (1, 1), (2, 2), (2, 3);
CREATE TABLE `shipment_inspections` (id INT PRIMARY KEY, `shipment_id` INT NOT NULL, event_date DATE NOT NULL, `inspection_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`shipment_id`) REFERENCES `shipments`(id));
INSERT INTO `shipment_inspections` (id, `shipment_id`, event_date, `inspection_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'passed' WHEN 1 THEN 'pending' WHEN 2 THEN 'failed' END FROM `shipments`;

