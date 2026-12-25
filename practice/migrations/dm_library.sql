-- Library: additive practice table
USE `dm_library`;
CREATE TABLE `loan_reminders` (id INT PRIMARY KEY, `loan_id` INT NOT NULL, event_date DATE NOT NULL, `delivery_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`loan_id`) REFERENCES `loans`(id));
INSERT INTO `loan_reminders` (id, `loan_id`, event_date, `delivery_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'sent' WHEN 1 THEN 'pending' WHEN 2 THEN 'failed' END FROM `loans`;
