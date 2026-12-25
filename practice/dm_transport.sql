-- Public transport: fictional data for SQL practice
CREATE DATABASE `dm_transport` CHARACTER SET utf8mb4;
USE `dm_transport`;
CREATE TABLE `drivers` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `routes` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `trips` (id INT PRIMARY KEY, `driver_id` INT NOT NULL, `route_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`driver_id`) REFERENCES `drivers`(id), FOREIGN KEY (`route_id`) REFERENCES `routes`(id));
CREATE TABLE `stop_events` (id INT PRIMARY KEY, `trip_id` INT NOT NULL, `minutes` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`trip_id`) REFERENCES `trips`(id));
INSERT INTO `drivers` (id,name,city,joined_on) VALUES
(1, 'Driver A', 'Hamburg', '2025-01-12'),
(2, 'Driver B', 'Bremen', '2025-02-12'),
(3, 'Driver C', 'Berlin', '2025-03-12'),
(4, 'Driver D', 'Hamburg', '2025-04-12'),
(5, 'Driver E', 'Bremen', '2025-05-12');
INSERT INTO `routes` (id,name,category) VALUES
(1, 'North', 'B'),
(2, 'South', 'A'),
(3, 'East', 'B'),
(4, 'West', 'A');
INSERT INTO `trips` (id,`driver_id`,`route_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `stop_events` (id,`trip_id`,`minutes`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `stations` (id INT PRIMARY KEY, name VARCHAR(100), zone_name VARCHAR(30));
INSERT INTO `stations` VALUES (1, 'Central','A'), (2, 'Park','B');
CREATE TABLE `route_stations` (`station_id` INT NOT NULL, `route_id` INT NOT NULL, PRIMARY KEY (`station_id`, `route_id`), FOREIGN KEY (`station_id`) REFERENCES `stations`(id), FOREIGN KEY (`route_id`) REFERENCES `routes`(id));
INSERT INTO `route_stations` VALUES (1, 1), (2, 2), (2, 3);
CREATE TABLE `trip_checks` (id INT PRIMARY KEY, `trip_id` INT NOT NULL, event_date DATE NOT NULL, `check_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`trip_id`) REFERENCES `trips`(id));
INSERT INTO `trip_checks` (id, `trip_id`, event_date, `check_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'passed' WHEN 1 THEN 'pending' WHEN 2 THEN 'failed' END FROM `trips`;

