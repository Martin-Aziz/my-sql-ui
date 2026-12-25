-- Public transport: additive practice table
USE `dm_transport`;
CREATE TABLE `trip_checks` (id INT PRIMARY KEY, `trip_id` INT NOT NULL, event_date DATE NOT NULL, `check_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`trip_id`) REFERENCES `trips`(id));
INSERT INTO `trip_checks` (id, `trip_id`, event_date, `check_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'passed' WHEN 1 THEN 'pending' WHEN 2 THEN 'failed' END FROM `trips`;
