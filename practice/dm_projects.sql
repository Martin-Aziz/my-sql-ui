-- Work projects: fictional data for SQL practice
CREATE DATABASE `dm_projects` CHARACTER SET utf8mb4;
USE `dm_projects`;
CREATE TABLE `consultants` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `projects` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `allocations` (id INT PRIMARY KEY, `consultant_id` INT NOT NULL, `project_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`consultant_id`) REFERENCES `consultants`(id), FOREIGN KEY (`project_id`) REFERENCES `projects`(id));
CREATE TABLE `time_entries` (id INT PRIMARY KEY, `allocation_id` INT NOT NULL, `hours` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`allocation_id`) REFERENCES `allocations`(id));
INSERT INTO `consultants` (id,name,city,joined_on) VALUES
(1, 'Lena Brandt', 'Hamburg', '2025-01-12'),
(2, 'Ben Frank', 'Bremen', '2025-02-12'),
(3, 'Mia Lang', 'Berlin', '2025-03-12'),
(4, 'Max Fuchs', 'Hamburg', '2025-04-12'),
(5, 'Eva Beck', 'Bremen', '2025-05-12');
INSERT INTO `projects` (id,name,category) VALUES
(1, 'Portal', 'B'),
(2, 'Migration', 'A'),
(3, 'Audit', 'B'),
(4, 'Training', 'A');
INSERT INTO `allocations` (id,`consultant_id`,`project_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `time_entries` (id,`allocation_id`,`hours`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `clients` (id INT PRIMARY KEY, name VARCHAR(100), sector VARCHAR(30));
INSERT INTO `clients` VALUES (1, 'North AG','Retail'), (2, 'West KG','Technology');
CREATE TABLE `client_projects` (`client_id` INT NOT NULL, `project_id` INT NOT NULL, PRIMARY KEY (`client_id`, `project_id`), FOREIGN KEY (`client_id`) REFERENCES `clients`(id), FOREIGN KEY (`project_id`) REFERENCES `projects`(id));
INSERT INTO `client_projects` VALUES (1, 1), (2, 2), (2, 3);
CREATE TABLE `allocation_reviews` (id INT PRIMARY KEY, `allocation_id` INT NOT NULL, event_date DATE NOT NULL, `review_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`allocation_id`) REFERENCES `allocations`(id));
INSERT INTO `allocation_reviews` (id, `allocation_id`, event_date, `review_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rework' END FROM `allocations`;

