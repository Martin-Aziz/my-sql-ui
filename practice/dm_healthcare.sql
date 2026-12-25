-- Clinic: fictional data for SQL practice
CREATE DATABASE `dm_healthcare` CHARACTER SET utf8mb4;
USE `dm_healthcare`;
CREATE TABLE `patients` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `clinicians` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `appointments` (id INT PRIMARY KEY, `patient_id` INT NOT NULL, `clinician_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`patient_id`) REFERENCES `patients`(id), FOREIGN KEY (`clinician_id`) REFERENCES `clinicians`(id));
CREATE TABLE `services` (id INT PRIMARY KEY, `appointment_id` INT NOT NULL, `minutes` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`appointment_id`) REFERENCES `appointments`(id));
INSERT INTO `patients` (id,name,city,joined_on) VALUES
(1, 'Patient A', 'Hamburg', '2025-01-12'),
(2, 'Patient B', 'Bremen', '2025-02-12'),
(3, 'Patient C', 'Berlin', '2025-03-12'),
(4, 'Patient D', 'Hamburg', '2025-04-12'),
(5, 'Patient E', 'Bremen', '2025-05-12');
INSERT INTO `clinicians` (id,name,category) VALUES
(1, 'Doctor A', 'B'),
(2, 'Doctor B', 'A'),
(3, 'Doctor C', 'B'),
(4, 'Doctor D', 'A');
INSERT INTO `appointments` (id,`patient_id`,`clinician_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `services` (id,`appointment_id`,`minutes`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `specialties` (id INT PRIMARY KEY, name VARCHAR(100), wing VARCHAR(30));
INSERT INTO `specialties` VALUES (1, 'General','A'), (2, 'Dermatology','B');
CREATE TABLE `specialty_clinicians` (`specialty_id` INT NOT NULL, `clinician_id` INT NOT NULL, PRIMARY KEY (`specialty_id`, `clinician_id`), FOREIGN KEY (`specialty_id`) REFERENCES `specialties`(id), FOREIGN KEY (`clinician_id`) REFERENCES `clinicians`(id));
INSERT INTO `specialty_clinicians` VALUES (1, 1), (1, 2), (2, 3);
CREATE TABLE `appointment_followups` (id INT PRIMARY KEY, `appointment_id` INT NOT NULL, event_date DATE NOT NULL, `followup_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`appointment_id`) REFERENCES `appointments`(id));
INSERT INTO `appointment_followups` (id, `appointment_id`, event_date, `followup_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'scheduled' WHEN 1 THEN 'pending' WHEN 2 THEN 'complete' END FROM `appointments`;

