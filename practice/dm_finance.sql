-- Accounting: fictional data for SQL practice
CREATE DATABASE `dm_finance` CHARACTER SET utf8mb4;
USE `dm_finance`;
CREATE TABLE `clients` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `accounts` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `transactions` (id INT PRIMARY KEY, `client_id` INT NOT NULL, `account_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`client_id`) REFERENCES `clients`(id), FOREIGN KEY (`account_id`) REFERENCES `accounts`(id));
CREATE TABLE `fees` (id INT PRIMARY KEY, `transaction_id` INT NOT NULL, `amount` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`transaction_id`) REFERENCES `transactions`(id));
INSERT INTO `clients` (id,name,city,joined_on) VALUES
(1, 'Client A', 'Hamburg', '2025-01-12'),
(2, 'Client B', 'Bremen', '2025-02-12'),
(3, 'Client C', 'Berlin', '2025-03-12'),
(4, 'Client D', 'Hamburg', '2025-04-12'),
(5, 'Client E', 'Bremen', '2025-05-12');
INSERT INTO `accounts` (id,name,category) VALUES
(1, 'Operating', 'B'),
(2, 'Savings', 'A'),
(3, 'Travel', 'B'),
(4, 'Reserve', 'A');
INSERT INTO `transactions` (id,`client_id`,`account_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `fees` (id,`transaction_id`,`amount`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `advisers` (id INT PRIMARY KEY, name VARCHAR(100), office VARCHAR(30));
INSERT INTO `advisers` VALUES (1, 'Adviser A','Berlin'), (2, 'Adviser B','Bremen');
CREATE TABLE `adviser_accounts` (`adviser_id` INT NOT NULL, `account_id` INT NOT NULL, PRIMARY KEY (`adviser_id`, `account_id`), FOREIGN KEY (`adviser_id`) REFERENCES `advisers`(id), FOREIGN KEY (`account_id`) REFERENCES `accounts`(id));
INSERT INTO `adviser_accounts` VALUES (1, 1), (1, 2), (2, 3);
CREATE TABLE `transaction_checks` (id INT PRIMARY KEY, `transaction_id` INT NOT NULL, event_date DATE NOT NULL, `check_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`transaction_id`) REFERENCES `transactions`(id));
INSERT INTO `transaction_checks` (id, `transaction_id`, event_date, `check_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'cleared' WHEN 1 THEN 'pending' WHEN 2 THEN 'flagged' END FROM `transactions`;

