-- Manufacturing: additive practice table
USE `dm_manufacturing`;
CREATE TABLE `purchase_approvals` (id INT PRIMARY KEY, `purchase_order_id` INT NOT NULL, event_date DATE NOT NULL, `approval_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`purchase_order_id`) REFERENCES `purchase_orders`(id));
INSERT INTO `purchase_approvals` (id, `purchase_order_id`, event_date, `approval_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'approved' WHEN 1 THEN 'pending' WHEN 2 THEN 'rejected' END FROM `purchase_orders`;
