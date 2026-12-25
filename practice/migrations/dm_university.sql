-- University: additive practice table
USE `dm_university`;
CREATE TABLE `attendance` (id INT PRIMARY KEY, `enrollment_id` INT NOT NULL, event_date DATE NOT NULL, `attendance_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`enrollment_id`) REFERENCES `enrollments`(id));
INSERT INTO `attendance` (id, `enrollment_id`, event_date, `attendance_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'present' WHEN 1 THEN 'absent' WHEN 2 THEN 'excused' END FROM `enrollments`;
