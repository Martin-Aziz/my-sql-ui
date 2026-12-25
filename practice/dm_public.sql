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


-- Additional fictional rows for dm_public. Run once on the original practice schema.
USE `dm_public`;
START TRANSACTION;
SELECT COALESCE(MAX(id), 0) INTO @a FROM `residents`;
SELECT COALESCE(MAX(id), 0) INTO @b FROM `offices`;
SELECT COALESCE(MAX(id), 0) INTO @l FROM `cases`;
SELECT COALESCE(MAX(id), 0) INTO @d FROM `case_updates`;
SELECT COALESCE(MAX(id), 0) INTO @e FROM `case_decisions`;
INSERT INTO `residents` (id,name,city,joined_on) VALUES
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
INSERT INTO `offices` (id,name,category) VALUES
(@b+1, 'Education', 'B'),
(@b+2, 'Health', 'C'),
(@b+3, 'Parks', 'A'),
(@b+4, 'Finance', 'B'),
(@b+5, 'Housing II', 'C'),
(@b+6, 'Culture', 'A'),
(@b+7, 'Licensing', 'B'),
(@b+8, 'Environment', 'C');
INSERT INTO `cases` (id,`resident_id`,`office_id`,created_on,status) VALUES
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
INSERT INTO `case_updates` (id,`case_id`,`days`,recorded_on) VALUES
(@d+1, @l+6, 2, DATE_ADD('2025-09-01', INTERVAL 1 DAY)),
(@d+2, @l+11, 3, DATE_ADD('2025-09-01', INTERVAL 2 DAY)),
(@d+3, @l+16, 7, DATE_ADD('2025-09-01', INTERVAL 3 DAY)),
(@d+4, @l+21, 10, DATE_ADD('2025-09-01', INTERVAL 4 DAY)),
(@d+5, @l+26, 14, DATE_ADD('2025-09-01', INTERVAL 5 DAY)),
(@d+6, @l+2, 21, DATE_ADD('2025-09-01', INTERVAL 6 DAY)),
(@d+7, @l+7, 1, DATE_ADD('2025-09-01', INTERVAL 7 DAY)),
(@d+8, @l+12, 2, DATE_ADD('2025-09-01', INTERVAL 8 DAY)),
(@d+9, @l+17, 3, DATE_ADD('2025-09-01', INTERVAL 9 DAY)),
(@d+10, @l+22, 7, DATE_ADD('2025-09-01', INTERVAL 10 DAY)),
(@d+11, @l+27, 10, DATE_ADD('2025-09-01', INTERVAL 11 DAY)),
(@d+12, @l+3, 14, DATE_ADD('2025-09-01', INTERVAL 12 DAY)),
(@d+13, @l+8, 21, DATE_ADD('2025-09-01', INTERVAL 13 DAY)),
(@d+14, @l+13, 1, DATE_ADD('2025-09-01', INTERVAL 14 DAY)),
(@d+15, @l+18, 2, DATE_ADD('2025-09-01', INTERVAL 15 DAY)),
(@d+16, @l+23, 3, DATE_ADD('2025-09-01', INTERVAL 16 DAY)),
(@d+17, @l+28, 7, DATE_ADD('2025-09-01', INTERVAL 17 DAY)),
(@d+18, @l+4, 10, DATE_ADD('2025-09-01', INTERVAL 18 DAY)),
(@d+19, @l+9, 14, DATE_ADD('2025-09-01', INTERVAL 19 DAY)),
(@d+20, @l+14, 21, DATE_ADD('2025-09-01', INTERVAL 20 DAY)),
(@d+21, @l+19, 1, DATE_ADD('2025-09-01', INTERVAL 21 DAY)),
(@d+22, @l+24, 2, DATE_ADD('2025-09-01', INTERVAL 22 DAY)),
(@d+23, @l+29, 3, DATE_ADD('2025-09-01', INTERVAL 23 DAY)),
(@d+24, @l+5, 7, DATE_ADD('2025-09-01', INTERVAL 24 DAY)),
(@d+25, @l+10, 10, DATE_ADD('2025-09-01', INTERVAL 25 DAY)),
(@d+26, @l+15, 14, DATE_ADD('2025-09-01', INTERVAL 26 DAY)),
(@d+27, @l+20, 21, DATE_ADD('2025-09-01', INTERVAL 27 DAY)),
(@d+28, @l+25, 1, DATE_ADD('2025-09-01', INTERVAL 28 DAY)),
(@d+29, @l+1, 2, DATE_ADD('2025-09-01', INTERVAL 29 DAY)),
(@d+30, @l+6, 3, DATE_ADD('2025-09-01', INTERVAL 30 DAY)),
(@d+31, @l+11, 7, DATE_ADD('2025-09-01', INTERVAL 31 DAY)),
(@d+32, @l+16, 10, DATE_ADD('2025-09-01', INTERVAL 32 DAY)),
(@d+33, @l+21, 14, DATE_ADD('2025-09-01', INTERVAL 33 DAY)),
(@d+34, @l+26, 21, DATE_ADD('2025-09-01', INTERVAL 34 DAY)),
(@d+35, @l+2, 1, DATE_ADD('2025-09-01', INTERVAL 35 DAY)),
(@d+36, @l+7, 2, DATE_ADD('2025-09-01', INTERVAL 36 DAY)),
(@d+37, @l+12, 3, DATE_ADD('2025-09-01', INTERVAL 37 DAY)),
(@d+38, @l+17, 7, DATE_ADD('2025-09-01', INTERVAL 38 DAY)),
(@d+39, @l+22, 10, DATE_ADD('2025-09-01', INTERVAL 39 DAY)),
(@d+40, @l+27, 14, DATE_ADD('2025-09-01', INTERVAL 40 DAY));
INSERT INTO `case_decisions` (id,`case_id`,event_date,`decision_status`) VALUES
(@e+1, @l+1, DATE_ADD('2025-09-01', INTERVAL 1 DAY), 'pending'),
(@e+2, @l+2, DATE_ADD('2025-09-01', INTERVAL 2 DAY), 'rejected'),
(@e+3, @l+3, DATE_ADD('2025-09-01', INTERVAL 3 DAY), 'approved'),
(@e+4, @l+4, DATE_ADD('2025-09-01', INTERVAL 4 DAY), 'pending'),
(@e+5, @l+5, DATE_ADD('2025-09-01', INTERVAL 5 DAY), 'rejected'),
(@e+6, @l+6, DATE_ADD('2025-09-01', INTERVAL 6 DAY), 'approved'),
(@e+7, @l+7, DATE_ADD('2025-09-01', INTERVAL 7 DAY), 'pending'),
(@e+8, @l+8, DATE_ADD('2025-09-01', INTERVAL 8 DAY), 'rejected'),
(@e+9, @l+9, DATE_ADD('2025-09-01', INTERVAL 9 DAY), 'approved'),
(@e+10, @l+10, DATE_ADD('2025-09-01', INTERVAL 10 DAY), 'pending'),
(@e+11, @l+11, DATE_ADD('2025-09-01', INTERVAL 11 DAY), 'rejected'),
(@e+12, @l+12, DATE_ADD('2025-09-01', INTERVAL 12 DAY), 'approved'),
(@e+13, @l+13, DATE_ADD('2025-09-01', INTERVAL 13 DAY), 'pending'),
(@e+14, @l+14, DATE_ADD('2025-09-01', INTERVAL 14 DAY), 'rejected'),
(@e+15, @l+15, DATE_ADD('2025-09-01', INTERVAL 15 DAY), 'approved'),
(@e+16, @l+16, DATE_ADD('2025-09-01', INTERVAL 16 DAY), 'pending'),
(@e+17, @l+17, DATE_ADD('2025-09-01', INTERVAL 17 DAY), 'rejected'),
(@e+18, @l+18, DATE_ADD('2025-09-01', INTERVAL 18 DAY), 'approved'),
(@e+19, @l+19, DATE_ADD('2025-09-01', INTERVAL 19 DAY), 'pending'),
(@e+20, @l+20, DATE_ADD('2025-09-01', INTERVAL 20 DAY), 'rejected'),
(@e+21, @l+21, DATE_ADD('2025-09-01', INTERVAL 21 DAY), 'approved'),
(@e+22, @l+22, DATE_ADD('2025-09-01', INTERVAL 22 DAY), 'pending'),
(@e+23, @l+23, DATE_ADD('2025-09-01', INTERVAL 23 DAY), 'rejected'),
(@e+24, @l+24, DATE_ADD('2025-09-01', INTERVAL 24 DAY), 'approved'),
(@e+25, @l+25, DATE_ADD('2025-09-01', INTERVAL 25 DAY), 'pending');
SELECT MIN(id) INTO @extra FROM `districts`;
INSERT INTO `district_offices` (`district_id`,`office_id`) SELECT @extra, id FROM `offices` WHERE id BETWEEN @b+1 AND @b+8 AND @extra IS NOT NULL;
COMMIT;
