-- Company HR: additive practice table
USE `dm_company`;
CREATE TABLE `assignment_reviews` (id INT PRIMARY KEY, `assignment_id` INT NOT NULL, event_date DATE NOT NULL, `review_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`assignment_id`) REFERENCES `assignments`(id));
INSERT INTO `assignment_reviews` (id, `assignment_id`, event_date, `review_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rework' END FROM `assignments`;
