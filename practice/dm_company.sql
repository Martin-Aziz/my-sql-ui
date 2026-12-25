-- Company HR: fictional data for SQL practice
CREATE DATABASE `dm_company` CHARACTER SET utf8mb4;
USE `dm_company`;
CREATE TABLE `employees` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `departments` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `assignments` (id INT PRIMARY KEY, `employee_id` INT NOT NULL, `department_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`employee_id`) REFERENCES `employees`(id), FOREIGN KEY (`department_id`) REFERENCES `departments`(id));
CREATE TABLE `work_logs` (id INT PRIMARY KEY, `assignment_id` INT NOT NULL, `hours` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`assignment_id`) REFERENCES `assignments`(id));
INSERT INTO `employees` (id,name,city,joined_on) VALUES
(1, 'Alex Berg', 'Hamburg', '2025-01-12'),
(2, 'Sam Hahn', 'Bremen', '2025-02-12'),
(3, 'Robin Klein', 'Berlin', '2025-03-12'),
(4, 'Kim Vogt', 'Hamburg', '2025-04-12'),
(5, 'Jo Sommer', 'Bremen', '2025-05-12');
INSERT INTO `departments` (id,name,category) VALUES
(1, 'Engineering', 'B'),
(2, 'Sales', 'A'),
(3, 'Finance', 'B'),
(4, 'Support', 'A');
INSERT INTO `assignments` (id,`employee_id`,`department_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `work_logs` (id,`assignment_id`,`hours`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `locations` (id INT PRIMARY KEY, name VARCHAR(100), country VARCHAR(30));
INSERT INTO `locations` VALUES (1, 'Berlin','Germany'), (2, 'Vienna','Austria');
CREATE TABLE `department_locations` (`location_id` INT NOT NULL, `department_id` INT NOT NULL, PRIMARY KEY (`location_id`, `department_id`), FOREIGN KEY (`location_id`) REFERENCES `locations`(id), FOREIGN KEY (`department_id`) REFERENCES `departments`(id));
INSERT INTO `department_locations` VALUES (1, 1), (1, 2), (2, 3);
CREATE TABLE `assignment_reviews` (id INT PRIMARY KEY, `assignment_id` INT NOT NULL, event_date DATE NOT NULL, `review_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`assignment_id`) REFERENCES `assignments`(id));
INSERT INTO `assignment_reviews` (id, `assignment_id`, event_date, `review_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rework' END FROM `assignments`;

