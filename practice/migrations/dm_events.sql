-- Event management: additive practice table
USE `dm_events`;
CREATE TABLE `registration_confirmations` (id INT PRIMARY KEY, `registration_id` INT NOT NULL, event_date DATE NOT NULL, `confirmation_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`registration_id`) REFERENCES `registrations`(id));
INSERT INTO `registration_confirmations` (id, `registration_id`, event_date, `confirmation_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'confirmed' WHEN 1 THEN 'pending' WHEN 2 THEN 'declined' END FROM `registrations`;
