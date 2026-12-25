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


-- Additional fictional rows for dm_logistics. Run once on the original practice schema.
USE `dm_logistics`;
START TRANSACTION;
SELECT COALESCE(MAX(id), 0) INTO @a FROM `customers`;
SELECT COALESCE(MAX(id), 0) INTO @b FROM `warehouses`;
SELECT COALESCE(MAX(id), 0) INTO @l FROM `shipments`;
SELECT COALESCE(MAX(id), 0) INTO @d FROM `shipment_events`;
SELECT COALESCE(MAX(id), 0) INTO @e FROM `shipment_inspections`;
INSERT INTO `customers` (id,name,city,joined_on) VALUES
(@a+1, 'Mara Vogel', 'Hamburg', DATE_ADD('2025-07-01', INTERVAL 1 DAY)),
(@a+2, 'Jonas Fischer', 'Bremen', DATE_ADD('2025-07-01', INTERVAL 2 DAY)),
(@a+3, 'Lea Hartmann', 'Cologne', DATE_ADD('2025-07-01', INTERVAL 3 DAY)),
(@a+4, 'Elias König', 'Bonn', DATE_ADD('2025-07-01', INTERVAL 4 DAY)),
(@a+5, 'Nina Schwarz', 'Berlin', DATE_ADD('2025-07-01', INTERVAL 5 DAY)),
(@a+6, 'David Sommer', 'Hamburg', DATE_ADD('2025-07-01', INTERVAL 6 DAY)),
(@a+7, 'Clara Neumann', 'Bremen', DATE_ADD('2025-07-01', INTERVAL 7 DAY)),
(@a+8, 'Felix Richter', 'Cologne', DATE_ADD('2025-07-01', INTERVAL 8 DAY)),
(@a+9, 'Sara Beck', 'Bonn', DATE_ADD('2025-07-01', INTERVAL 9 DAY)),
(@a+10, 'Leon Braun', 'Berlin', DATE_ADD('2025-07-01', INTERVAL 10 DAY)),
(@a+11, 'Hannah Lang', 'Hamburg', DATE_ADD('2025-07-01', INTERVAL 11 DAY)),
(@a+12, 'Paul Winter', 'Bremen', DATE_ADD('2025-07-01', INTERVAL 12 DAY)),
(@a+13, 'Amira Stein', 'Cologne', DATE_ADD('2025-07-01', INTERVAL 13 DAY)),
(@a+14, 'Lukas Frank', 'Bonn', DATE_ADD('2025-07-01', INTERVAL 14 DAY)),
(@a+15, 'Emma Klein', 'Berlin', DATE_ADD('2025-07-01', INTERVAL 15 DAY)),
(@a+16, 'Oskar Berg', 'Hamburg', DATE_ADD('2025-07-01', INTERVAL 16 DAY));
INSERT INTO `warehouses` (id,name,category) VALUES
(@b+1, 'Dresden', 'B'),
(@b+2, 'Leipzig', 'C'),
(@b+3, 'Kiel', 'A'),
(@b+4, 'Stuttgart', 'B'),
(@b+5, 'Cologne', 'C'),
(@b+6, 'Essen', 'A'),
(@b+7, 'Bonn', 'B'),
(@b+8, 'Mainz', 'C');
INSERT INTO `shipments` (id,`customer_id`,`warehouse_id`,created_on,status) VALUES
(@l+1, @a+1, @b+1, DATE_ADD('2025-08-01', INTERVAL 1 DAY), 'closed'),
(@l+2, @a+8, @b+4, DATE_ADD('2025-08-01', INTERVAL 2 DAY), 'pending'),
(@l+3, @a+1, @b+7, DATE_ADD('2025-08-01', INTERVAL 3 DAY), 'open'),
(@l+4, @a+8, @b+3, DATE_ADD('2025-08-01', INTERVAL 4 DAY), 'closed'),
(@l+5, @a+1, @b+6, DATE_ADD('2025-08-01', INTERVAL 5 DAY), 'pending'),
(@l+6, @a+8, @b+2, DATE_ADD('2025-08-01', INTERVAL 6 DAY), 'open'),
(@l+7, @a+1, @b+5, DATE_ADD('2025-08-01', INTERVAL 7 DAY), 'closed'),
(@l+8, @a+8, @b+1, DATE_ADD('2025-08-01', INTERVAL 8 DAY), 'pending'),
(@l+9, @a+1, @b+4, DATE_ADD('2025-08-01', INTERVAL 9 DAY), 'open'),
(@l+10, @a+8, @b+7, DATE_ADD('2025-08-01', INTERVAL 10 DAY), 'closed'),
(@l+11, @a+1, @b+3, DATE_ADD('2025-08-01', INTERVAL 11 DAY), 'pending'),
(@l+12, @a+8, @b+6, DATE_ADD('2025-08-01', INTERVAL 12 DAY), 'open'),
(@l+13, @a+1, @b+2, DATE_ADD('2025-08-01', INTERVAL 13 DAY), 'closed'),
(@l+14, @a+8, @b+5, DATE_ADD('2025-08-01', INTERVAL 14 DAY), 'pending'),
(@l+15, @a+1, @b+1, DATE_ADD('2025-08-01', INTERVAL 15 DAY), 'open'),
(@l+16, @a+8, @b+4, DATE_ADD('2025-08-01', INTERVAL 16 DAY), 'closed'),
(@l+17, @a+1, @b+7, DATE_ADD('2025-08-01', INTERVAL 17 DAY), 'pending'),
(@l+18, @a+8, @b+3, DATE_ADD('2025-08-01', INTERVAL 18 DAY), 'open'),
(@l+19, @a+1, @b+6, DATE_ADD('2025-08-01', INTERVAL 19 DAY), 'closed'),
(@l+20, @a+8, @b+2, DATE_ADD('2025-08-01', INTERVAL 20 DAY), 'pending'),
(@l+21, @a+1, @b+5, DATE_ADD('2025-08-01', INTERVAL 21 DAY), 'open'),
(@l+22, @a+8, @b+1, DATE_ADD('2025-08-01', INTERVAL 22 DAY), 'closed'),
(@l+23, @a+1, @b+4, DATE_ADD('2025-08-01', INTERVAL 23 DAY), 'pending'),
(@l+24, @a+8, @b+7, DATE_ADD('2025-08-01', INTERVAL 24 DAY), 'open'),
(@l+25, @a+1, @b+3, DATE_ADD('2025-08-01', INTERVAL 25 DAY), 'closed'),
(@l+26, @a+8, @b+6, DATE_ADD('2025-08-01', INTERVAL 26 DAY), 'pending'),
(@l+27, @a+1, @b+2, DATE_ADD('2025-08-01', INTERVAL 27 DAY), 'open'),
(@l+28, @a+8, @b+5, DATE_ADD('2025-08-01', INTERVAL 28 DAY), 'closed'),
(@l+29, @a+1, @b+1, DATE_ADD('2025-08-01', INTERVAL 29 DAY), 'pending'),
(@l+30, @a+8, @b+4, DATE_ADD('2025-08-01', INTERVAL 30 DAY), 'open'),
(@l+31, @a+1, @b+7, DATE_ADD('2025-08-01', INTERVAL 31 DAY), 'closed'),
(@l+32, @a+8, @b+3, DATE_ADD('2025-08-01', INTERVAL 32 DAY), 'pending');
INSERT INTO `shipment_events` (id,`shipment_id`,`weight`,recorded_on) VALUES
(@d+1, @l+6, 8, DATE_ADD('2025-09-01', INTERVAL 1 DAY)),
(@d+2, @l+11, 12, DATE_ADD('2025-09-01', INTERVAL 2 DAY)),
(@d+3, @l+16, 20, DATE_ADD('2025-09-01', INTERVAL 3 DAY)),
(@d+4, @l+21, 45, DATE_ADD('2025-09-01', INTERVAL 4 DAY)),
(@d+5, @l+26, 75, DATE_ADD('2025-09-01', INTERVAL 5 DAY)),
(@d+6, @l+2, 110, DATE_ADD('2025-09-01', INTERVAL 6 DAY)),
(@d+7, @l+7, 2.5, DATE_ADD('2025-09-01', INTERVAL 7 DAY)),
(@d+8, @l+12, 8, DATE_ADD('2025-09-01', INTERVAL 8 DAY)),
(@d+9, @l+17, 12, DATE_ADD('2025-09-01', INTERVAL 9 DAY)),
(@d+10, @l+22, 20, DATE_ADD('2025-09-01', INTERVAL 10 DAY)),
(@d+11, @l+27, 45, DATE_ADD('2025-09-01', INTERVAL 11 DAY)),
(@d+12, @l+3, 75, DATE_ADD('2025-09-01', INTERVAL 12 DAY)),
(@d+13, @l+8, 110, DATE_ADD('2025-09-01', INTERVAL 13 DAY)),
(@d+14, @l+13, 2.5, DATE_ADD('2025-09-01', INTERVAL 14 DAY)),
(@d+15, @l+18, 8, DATE_ADD('2025-09-01', INTERVAL 15 DAY)),
(@d+16, @l+23, 12, DATE_ADD('2025-09-01', INTERVAL 16 DAY)),
(@d+17, @l+28, 20, DATE_ADD('2025-09-01', INTERVAL 17 DAY)),
(@d+18, @l+4, 45, DATE_ADD('2025-09-01', INTERVAL 18 DAY)),
(@d+19, @l+9, 75, DATE_ADD('2025-09-01', INTERVAL 19 DAY)),
(@d+20, @l+14, 110, DATE_ADD('2025-09-01', INTERVAL 20 DAY)),
(@d+21, @l+19, 2.5, DATE_ADD('2025-09-01', INTERVAL 21 DAY)),
(@d+22, @l+24, 8, DATE_ADD('2025-09-01', INTERVAL 22 DAY)),
(@d+23, @l+29, 12, DATE_ADD('2025-09-01', INTERVAL 23 DAY)),
(@d+24, @l+5, 20, DATE_ADD('2025-09-01', INTERVAL 24 DAY)),
(@d+25, @l+10, 45, DATE_ADD('2025-09-01', INTERVAL 25 DAY)),
(@d+26, @l+15, 75, DATE_ADD('2025-09-01', INTERVAL 26 DAY)),
(@d+27, @l+20, 110, DATE_ADD('2025-09-01', INTERVAL 27 DAY)),
(@d+28, @l+25, 2.5, DATE_ADD('2025-09-01', INTERVAL 28 DAY)),
(@d+29, @l+1, 8, DATE_ADD('2025-09-01', INTERVAL 29 DAY)),
(@d+30, @l+6, 12, DATE_ADD('2025-09-01', INTERVAL 30 DAY)),
(@d+31, @l+11, 20, DATE_ADD('2025-09-01', INTERVAL 31 DAY)),
(@d+32, @l+16, 45, DATE_ADD('2025-09-01', INTERVAL 32 DAY)),
(@d+33, @l+21, 75, DATE_ADD('2025-09-01', INTERVAL 33 DAY)),
(@d+34, @l+26, 110, DATE_ADD('2025-09-01', INTERVAL 34 DAY)),
(@d+35, @l+2, 2.5, DATE_ADD('2025-09-01', INTERVAL 35 DAY)),
(@d+36, @l+7, 8, DATE_ADD('2025-09-01', INTERVAL 36 DAY)),
(@d+37, @l+12, 12, DATE_ADD('2025-09-01', INTERVAL 37 DAY)),
(@d+38, @l+17, 20, DATE_ADD('2025-09-01', INTERVAL 38 DAY)),
(@d+39, @l+22, 45, DATE_ADD('2025-09-01', INTERVAL 39 DAY)),
(@d+40, @l+27, 75, DATE_ADD('2025-09-01', INTERVAL 40 DAY));
INSERT INTO `shipment_inspections` (id,`shipment_id`,event_date,`inspection_status`) VALUES
(@e+1, @l+1, DATE_ADD('2025-09-01', INTERVAL 1 DAY), 'pending'),
(@e+2, @l+2, DATE_ADD('2025-09-01', INTERVAL 2 DAY), 'failed'),
(@e+3, @l+3, DATE_ADD('2025-09-01', INTERVAL 3 DAY), 'passed'),
(@e+4, @l+4, DATE_ADD('2025-09-01', INTERVAL 4 DAY), 'pending'),
(@e+5, @l+5, DATE_ADD('2025-09-01', INTERVAL 5 DAY), 'failed'),
(@e+6, @l+6, DATE_ADD('2025-09-01', INTERVAL 6 DAY), 'passed'),
(@e+7, @l+7, DATE_ADD('2025-09-01', INTERVAL 7 DAY), 'pending'),
(@e+8, @l+8, DATE_ADD('2025-09-01', INTERVAL 8 DAY), 'failed'),
(@e+9, @l+9, DATE_ADD('2025-09-01', INTERVAL 9 DAY), 'passed'),
(@e+10, @l+10, DATE_ADD('2025-09-01', INTERVAL 10 DAY), 'pending'),
(@e+11, @l+11, DATE_ADD('2025-09-01', INTERVAL 11 DAY), 'failed'),
(@e+12, @l+12, DATE_ADD('2025-09-01', INTERVAL 12 DAY), 'passed'),
(@e+13, @l+13, DATE_ADD('2025-09-01', INTERVAL 13 DAY), 'pending'),
(@e+14, @l+14, DATE_ADD('2025-09-01', INTERVAL 14 DAY), 'failed'),
(@e+15, @l+15, DATE_ADD('2025-09-01', INTERVAL 15 DAY), 'passed'),
(@e+16, @l+16, DATE_ADD('2025-09-01', INTERVAL 16 DAY), 'pending'),
(@e+17, @l+17, DATE_ADD('2025-09-01', INTERVAL 17 DAY), 'failed'),
(@e+18, @l+18, DATE_ADD('2025-09-01', INTERVAL 18 DAY), 'passed'),
(@e+19, @l+19, DATE_ADD('2025-09-01', INTERVAL 19 DAY), 'pending'),
(@e+20, @l+20, DATE_ADD('2025-09-01', INTERVAL 20 DAY), 'failed'),
(@e+21, @l+21, DATE_ADD('2025-09-01', INTERVAL 21 DAY), 'passed'),
(@e+22, @l+22, DATE_ADD('2025-09-01', INTERVAL 22 DAY), 'pending'),
(@e+23, @l+23, DATE_ADD('2025-09-01', INTERVAL 23 DAY), 'failed'),
(@e+24, @l+24, DATE_ADD('2025-09-01', INTERVAL 24 DAY), 'passed'),
(@e+25, @l+25, DATE_ADD('2025-09-01', INTERVAL 25 DAY), 'pending');
SELECT MIN(id) INTO @extra FROM `carriers`;
INSERT INTO `carrier_warehouses` (`carrier_id`,`warehouse_id`) SELECT @extra, id FROM `warehouses` WHERE id BETWEEN @b+1 AND @b+8 AND @extra IS NOT NULL;
COMMIT;
