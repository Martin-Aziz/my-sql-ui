-- Work projects: additive practice table
USE `dm_projects`;
CREATE TABLE `allocation_reviews` (id INT PRIMARY KEY, `allocation_id` INT NOT NULL, event_date DATE NOT NULL, `review_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`allocation_id`) REFERENCES `allocations`(id));
INSERT INTO `allocation_reviews` (id, `allocation_id`, event_date, `review_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rework' END FROM `allocations`;
