-- Public administration: fictional data for SQL practice
CREATE DATABASE `dm_public` CHARACTER SET utf8mb4;
USE `dm_public`;
CREATE TABLE `residents` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `offices` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `cases` (id INT PRIMARY KEY, `resident_id` INT NOT NULL, `office_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`resident_id`) REFERENCES `residents`(id), FOREIGN KEY (`office_id`) REFERENCES `offices`(id));
CREATE TABLE `case_updates` (id INT PRIMARY KEY, `case_id` INT NOT NULL, `days` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`case_id`) REFERENCES `cases`(id));
INSERT INTO `residents` (id,name,city,joined_on) VALUES
(1, 'Resident A', 'Hamburg', '2025-01-12'),
(2, 'Resident B', 'Bremen', '2025-02-12'),
(3, 'Resident C', 'Berlin', '2025-03-12'),
(4, 'Resident D', 'Hamburg', '2025-04-12'),
(5, 'Resident E', 'Bremen', '2025-05-12');
INSERT INTO `offices` (id,name,category) VALUES
(1, 'Registry', 'B'),
(2, 'Housing', 'A'),
(3, 'Planning', 'B'),
(4, 'Transport', 'A');
INSERT INTO `cases` (id,`resident_id`,`office_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `case_updates` (id,`case_id`,`days`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `districts` (id INT PRIMARY KEY, name VARCHAR(100), region VARCHAR(30));
INSERT INTO `districts` VALUES (1, 'Central','North'), (2, 'West','South');
CREATE TABLE `district_offices` (`district_id` INT NOT NULL, `office_id` INT NOT NULL, PRIMARY KEY (`district_id`, `office_id`), FOREIGN KEY (`district_id`) REFERENCES `districts`(id), FOREIGN KEY (`office_id`) REFERENCES `offices`(id));
INSERT INTO `district_offices` VALUES (1, 1), (1, 2), (2, 3);
CREATE TABLE `case_decisions` (id INT PRIMARY KEY, `case_id` INT NOT NULL, event_date DATE NOT NULL, `decision_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`case_id`) REFERENCES `cases`(id));
INSERT INTO `case_decisions` (id, `case_id`, event_date, `decision_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rejected' END FROM `cases`;

