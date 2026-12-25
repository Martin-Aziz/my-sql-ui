-- Event management: fictional data for SQL practice
CREATE DATABASE `dm_events` CHARACTER SET utf8mb4;
USE `dm_events`;
CREATE TABLE `attendees` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `sessions` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `registrations` (id INT PRIMARY KEY, `attendee_id` INT NOT NULL, `session_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`attendee_id`) REFERENCES `attendees`(id), FOREIGN KEY (`session_id`) REFERENCES `sessions`(id));
CREATE TABLE `checkins` (id INT PRIMARY KEY, `registration_id` INT NOT NULL, `minutes` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`registration_id`) REFERENCES `registrations`(id));
INSERT INTO `attendees` (id,name,city,joined_on) VALUES
(1, 'Ava Klein', 'Hamburg', '2025-01-12'),
(2, 'Noel Berg', 'Bremen', '2025-02-12'),
(3, 'Eli Hahn', 'Berlin', '2025-03-12'),
(4, 'Lena Wolf', 'Hamburg', '2025-04-12'),
(5, 'Milo Roth', 'Bremen', '2025-05-12');
INSERT INTO `sessions` (id,name,category) VALUES
(1, 'Opening', 'B'),
(2, 'SQL Workshop', 'A'),
(3, 'Analytics', 'B'),
(4, 'Closing', 'A');
INSERT INTO `registrations` (id,`attendee_id`,`session_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `checkins` (id,`registration_id`,`minutes`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `speakers` (id INT PRIMARY KEY, name VARCHAR(100), topic VARCHAR(30));
INSERT INTO `speakers` VALUES (1, 'Speaker A','SQL'), (2, 'Speaker B','Analytics');
CREATE TABLE `speaker_sessions` (`speaker_id` INT NOT NULL, `session_id` INT NOT NULL, PRIMARY KEY (`speaker_id`, `session_id`), FOREIGN KEY (`speaker_id`) REFERENCES `speakers`(id), FOREIGN KEY (`session_id`) REFERENCES `sessions`(id));
INSERT INTO `speaker_sessions` VALUES (1, 2), (2, 3), (2, 4);
CREATE TABLE `registration_confirmations` (id INT PRIMARY KEY, `registration_id` INT NOT NULL, event_date DATE NOT NULL, `confirmation_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`registration_id`) REFERENCES `registrations`(id));
INSERT INTO `registration_confirmations` (id, `registration_id`, event_date, `confirmation_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'confirmed' WHEN 1 THEN 'pending' WHEN 2 THEN 'declined' END FROM `registrations`;

