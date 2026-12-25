-- Public administration: additive practice table
USE `dm_public`;
CREATE TABLE `case_decisions` (id INT PRIMARY KEY, `case_id` INT NOT NULL, event_date DATE NOT NULL, `decision_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`case_id`) REFERENCES `cases`(id));
INSERT INTO `case_decisions` (id, `case_id`, event_date, `decision_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rejected' END FROM `cases`;
