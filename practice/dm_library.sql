-- Library: fictional data for SQL practice
CREATE DATABASE `dm_library` CHARACTER SET utf8mb4;
USE `dm_library`;
CREATE TABLE `members` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `books` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `loans` (id INT PRIMARY KEY, `member_id` INT NOT NULL, `book_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`member_id`) REFERENCES `members`(id), FOREIGN KEY (`book_id`) REFERENCES `books`(id));
CREATE TABLE `loan_events` (id INT PRIMARY KEY, `loan_id` INT NOT NULL, `days` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`loan_id`) REFERENCES `loans`(id));
INSERT INTO `members` (id,name,city,joined_on) VALUES
(1, 'Marie Keller', 'Hamburg', '2025-01-12'),
(2, 'Finn Koch', 'Bremen', '2025-02-12'),
(3, 'Amir Wolf', 'Berlin', '2025-03-12'),
(4, 'Clara Beck', 'Hamburg', '2025-04-12'),
(5, 'Ben Stahl', 'Bremen', '2025-05-12');
INSERT INTO `books` (id,name,category) VALUES
(1, 'SQL Basics', 'B'),
(2, 'Data Models', 'A'),
(3, 'Networks', 'B'),
(4, 'Algorithms', 'A');
INSERT INTO `loans` (id,`member_id`,`book_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `loan_events` (id,`loan_id`,`days`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `authors` (id INT PRIMARY KEY, name VARCHAR(100), country VARCHAR(30));
INSERT INTO `authors` VALUES (1, 'A. Meyer','DE'), (2, 'B. Klein','AT');
CREATE TABLE `book_authors` (`author_id` INT NOT NULL, `book_id` INT NOT NULL, PRIMARY KEY (`author_id`, `book_id`), FOREIGN KEY (`author_id`) REFERENCES `authors`(id), FOREIGN KEY (`book_id`) REFERENCES `books`(id));
INSERT INTO `book_authors` VALUES (1, 1), (1, 2), (2, 3);
CREATE TABLE `loan_reminders` (id INT PRIMARY KEY, `loan_id` INT NOT NULL, event_date DATE NOT NULL, `delivery_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`loan_id`) REFERENCES `loans`(id));
INSERT INTO `loan_reminders` (id, `loan_id`, event_date, `delivery_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'sent' WHEN 1 THEN 'pending' WHEN 2 THEN 'failed' END FROM `loans`;

