-- Sports club: additive practice table
USE `dm_sports`;
CREATE TABLE `roster_checks` (id INT PRIMARY KEY, `roster_entry_id` INT NOT NULL, event_date DATE NOT NULL, `check_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`roster_entry_id`) REFERENCES `roster_entries`(id));
INSERT INTO `roster_checks` (id, `roster_entry_id`, event_date, `check_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'eligible' WHEN 1 THEN 'pending' WHEN 2 THEN 'review' END FROM `roster_entries`;
