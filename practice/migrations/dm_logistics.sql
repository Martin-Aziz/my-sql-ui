-- Logistics: additive practice table
USE `dm_logistics`;
CREATE TABLE `shipment_inspections` (id INT PRIMARY KEY, `shipment_id` INT NOT NULL, event_date DATE NOT NULL, `inspection_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`shipment_id`) REFERENCES `shipments`(id));
INSERT INTO `shipment_inspections` (id, `shipment_id`, event_date, `inspection_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'passed' WHEN 1 THEN 'pending' WHEN 2 THEN 'failed' END FROM `shipments`;
