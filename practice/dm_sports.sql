-- Sports club: fictional data for SQL practice
CREATE DATABASE `dm_sports` CHARACTER SET utf8mb4;
USE `dm_sports`;
CREATE TABLE `players` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `teams` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `roster_entries` (id INT PRIMARY KEY, `player_id` INT NOT NULL, `team_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`player_id`) REFERENCES `players`(id), FOREIGN KEY (`team_id`) REFERENCES `teams`(id));
CREATE TABLE `appearances` (id INT PRIMARY KEY, `roster_entry_id` INT NOT NULL, `minutes` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`roster_entry_id`) REFERENCES `roster_entries`(id));
INSERT INTO `players` (id,name,city,joined_on) VALUES
(1, 'Player A', 'Hamburg', '2025-01-12'),
(2, 'Player B', 'Bremen', '2025-02-12'),
(3, 'Player C', 'Berlin', '2025-03-12'),
(4, 'Player D', 'Hamburg', '2025-04-12'),
(5, 'Player E', 'Bremen', '2025-05-12');
INSERT INTO `teams` (id,name,category) VALUES
(1, 'Falcons', 'B'),
(2, 'Lions', 'A'),
(3, 'Bears', 'B'),
(4, 'Wolves', 'A');
INSERT INTO `roster_entries` (id,`player_id`,`team_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `appearances` (id,`roster_entry_id`,`minutes`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `coaches` (id INT PRIMARY KEY, name VARCHAR(100), license_level VARCHAR(30));
INSERT INTO `coaches` VALUES (1, 'Coach A','A'), (2, 'Coach B','B');
CREATE TABLE `coach_teams` (`coach_id` INT NOT NULL, `team_id` INT NOT NULL, PRIMARY KEY (`coach_id`, `team_id`), FOREIGN KEY (`coach_id`) REFERENCES `coaches`(id), FOREIGN KEY (`team_id`) REFERENCES `teams`(id));
INSERT INTO `coach_teams` VALUES (1, 1), (2, 2), (2, 3);
CREATE TABLE `roster_checks` (id INT PRIMARY KEY, `roster_entry_id` INT NOT NULL, event_date DATE NOT NULL, `check_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`roster_entry_id`) REFERENCES `roster_entries`(id));
INSERT INTO `roster_checks` (id, `roster_entry_id`, event_date, `check_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'eligible' WHEN 1 THEN 'pending' WHEN 2 THEN 'review' END FROM `roster_entries`;

