-- Hotel booking: additive practice table
USE `dm_hotel`;
CREATE TABLE `booking_payments` (id INT PRIMARY KEY, `booking_id` INT NOT NULL, event_date DATE NOT NULL, `payment_status` VARCHAR(30) NOT NULL, FOREIGN KEY (`booking_id`) REFERENCES `bookings`(id));
INSERT INTO `booking_payments` (id, `booking_id`, event_date, `payment_status`)
SELECT id, id, DATE_ADD(created_on, INTERVAL 1 DAY), CASE MOD(id, 3) WHEN 0 THEN 'paid' WHEN 1 THEN 'pending' WHEN 2 THEN 'refunded' END FROM `bookings`;
