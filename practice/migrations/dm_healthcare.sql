-- Clinic: additive practice table
USE `dm_healthcare`;
CREATE TABLE `appointment_followups` (id INT PRIMARY KEY, `appointment_id` INT NOT NULL, event_date DATE NOT NULL, `followup_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`appointment_id`) REFERENCES `appointments`(id));
INSERT INTO `appointment_followups` (id, `appointment_id`, event_date, `followup_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'scheduled' WHEN 1 THEN 'pending' WHEN 2 THEN 'complete' END FROM `appointments`;
