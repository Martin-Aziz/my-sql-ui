-- Accounting: additive practice table
USE `dm_finance`;
CREATE TABLE `transaction_checks` (id INT PRIMARY KEY, `transaction_id` INT NOT NULL, event_date DATE NOT NULL, `check_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`transaction_id`) REFERENCES `transactions`(id));
INSERT INTO `transaction_checks` (id, `transaction_id`, event_date, `check_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'cleared' WHEN 1 THEN 'pending' WHEN 2 THEN 'flagged' END FROM `transactions`;
