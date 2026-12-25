-- University: fictional data for SQL practice
CREATE DATABASE `dm_university` CHARACTER SET utf8mb4;
USE `dm_university`;
CREATE TABLE `students` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, city VARCHAR(60), joined_on DATE NOT NULL);
CREATE TABLE `courses` (id INT PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE, category VARCHAR(60));
CREATE TABLE `enrollments` (id INT PRIMARY KEY, `student_id` INT NOT NULL, `course_id` INT NOT NULL, created_on DATE NOT NULL, status ENUM('open','closed','pending') NOT NULL, FOREIGN KEY (`student_id`) REFERENCES `students`(id), FOREIGN KEY (`course_id`) REFERENCES `courses`(id));
CREATE TABLE `exam_attempts` (id INT PRIMARY KEY, `enrollment_id` INT NOT NULL, `score` DECIMAL(8,2) NULL, recorded_on DATE NOT NULL, FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments`(id));
INSERT INTO `students` (id,name,city,joined_on) VALUES
(1, 'Ada Weber', 'Hamburg', '2025-01-12'),
(2, 'Emil Braun', 'Bremen', '2025-02-12'),
(3, 'Mina Koch', 'Berlin', '2025-03-12'),
(4, 'Noah Wolf', 'Hamburg', '2025-04-12'),
(5, 'Lina Roth', 'Bremen', '2025-05-12');
INSERT INTO `courses` (id,name,category) VALUES
(1, 'Databases', 'B'),
(2, 'Algebra', 'A'),
(3, 'Statistics', 'B'),
(4, 'Networks', 'A');
INSERT INTO `enrollments` (id,`student_id`,`course_id`,created_on,status) VALUES
(1, 1, 1, '2025-06-01', 'closed'),
(2, 1, 2, '2025-06-02', 'pending'),
(3, 2, 1, '2025-06-03', 'open'),
(4, 3, 2, '2025-06-04', 'closed'),
(5, 3, 3, '2025-06-05', 'pending'),
(6, 4, 1, '2025-06-06', 'open');
INSERT INTO `exam_attempts` (id,`enrollment_id`,`score`,recorded_on) VALUES
(1, 1, 72, '2025-06-01'),
(2, 1, 85, '2025-06-02'),
(3, 2, 60, '2025-06-03'),
(4, 3, 91, '2025-06-04'),
(5, 4, 45, '2025-06-05'),
(6, 4, 12.5, '2025-06-06'),
(7, 6, 30, '2025-06-07');
CREATE TABLE `lecturers` (id INT PRIMARY KEY, name VARCHAR(100), office VARCHAR(30));
INSERT INTO `lecturers` VALUES (1, 'Dr. Keller','B12'), (2, 'Prof. Meyer','C04');
CREATE TABLE `course_teachers` (`lecturer_id` INT NOT NULL, `course_id` INT NOT NULL, PRIMARY KEY (`lecturer_id`, `course_id`), FOREIGN KEY (`lecturer_id`) REFERENCES `lecturers`(id), FOREIGN KEY (`course_id`) REFERENCES `courses`(id));
INSERT INTO `course_teachers` VALUES (1, 1), (2, 2), (1, 3);
CREATE TABLE `attendance` (id INT PRIMARY KEY, `enrollment_id` INT NOT NULL, event_date DATE NOT NULL, `attendance_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments`(id));
INSERT INTO `attendance` (id, `enrollment_id`, event_date, `attendance_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'present' WHEN 1 THEN 'absent' WHEN 2 THEN 'excused' END FROM `enrollments`;

