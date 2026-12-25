-- Hotel booking: fictional data for SQL practice
CREATE DATABASE `dm_hotel` CHARACTER SET utf8mb4;
USE `dm_hotel`;
CREATE TABLE `guests` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `rooms` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `bookings` (id INT PRIMARY KEY, `guest_id` INT NOT NULL, `room_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`guest_id`) REFERENCES `guests`(id), FOREIGN KEY (`room_id`) REFERENCES `rooms`(id));
CREATE TABLE `charges` (id INT PRIMARY KEY, `booking_id` INT NOT NULL, `amount` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`booking_id`) REFERENCES `bookings`(id));
INSERT INTO `guests` (id,name,city,joined_on) VALUES
(1, 'Ella Weiss', 'Hamburg', '2025-01-12'),
(2, 'Tom Lang', 'Bremen', '2025-02-12'),
(3, 'Aylin Roth', 'Berlin', '2025-03-12'),
(4, 'Oskar Bach', 'Hamburg', '2025-04-12'),
(5, 'Jana Kunz', 'Bremen', '2025-05-12');
INSERT INTO `rooms` (id,name,category) VALUES
(1, 'Room 101', 'B'),
(2, 'Room 102', 'A'),
(3, 'Room 201', 'B'),
(4, 'Room 202', 'A');
INSERT INTO `bookings` (id,`guest_id`,`room_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `charges` (id,`booking_id`,`amount`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `staff` (id INT PRIMARY KEY, name VARCHAR(100), role_name VARCHAR(30));
INSERT INTO `staff` VALUES (1, 'Staff A','Reception'), (2, 'Staff B','Housekeeping');
CREATE TABLE `staff_rooms` (`staff_id` INT NOT NULL, `room_id` INT NOT NULL, PRIMARY KEY (`staff_id`, `room_id`), FOREIGN KEY (`staff_id`) REFERENCES `staff`(id), FOREIGN KEY (`room_id`) REFERENCES `rooms`(id));
INSERT INTO `staff_rooms` VALUES (1, 1), (2, 2), (2, 3);
CREATE TABLE `booking_payments` (id INT PRIMARY KEY, `booking_id` INT NOT NULL, event_date DATE NOT NULL, `payment_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`booking_id`) REFERENCES `bookings`(id));
INSERT INTO `booking_payments` (id, `booking_id`, event_date, `payment_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'paid' WHEN 1 THEN 'pending' WHEN 2 THEN 'refunded' END FROM `bookings`;

