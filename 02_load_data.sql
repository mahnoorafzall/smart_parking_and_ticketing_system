-- Smart Parking Lot Ticketing & Billing System
-- Milestone 5: Load synthetic CSV data using LOAD DATA LOCAL INFILE
-- Before running, update @csv_dir to the absolute folder containing the CSV files.

USE smart_parking_db;
SET @csv_dir = 'C:/path/to/repository/data/';

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE payments;
TRUNCATE TABLE parking_tickets;
TRUNCATE TABLE parking_slots;
TRUNCATE TABLE vehicles;
TRUNCATE TABLE parking_zones;
TRUNCATE TABLE vehicle_types;
TRUNCATE TABLE attendants;
SET FOREIGN_KEY_CHECKS = 1;

SET @sql = CONCAT("LOAD DATA LOCAL INFILE '", @csv_dir, "attendants.csv' INTO TABLE attendants FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (attendant_id, full_name, username, password_hash, role, status, phone, email, created_at)");
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = CONCAT("LOAD DATA LOCAL INFILE '", @csv_dir, "vehicle_types.csv' INTO TABLE vehicle_types FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (vehicle_type_id, type_name, description, hourly_rate, max_daily_rate)");
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = CONCAT("LOAD DATA LOCAL INFILE '", @csv_dir, "parking_zones.csv' INTO TABLE parking_zones FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (zone_id, zone_name, description, floor_level)");
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = CONCAT("LOAD DATA LOCAL INFILE '", @csv_dir, "vehicles.csv' INTO TABLE vehicles FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (vehicle_id, license_plate, vehicle_type_id, owner_name, owner_phone)");
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = CONCAT("LOAD DATA LOCAL INFILE '", @csv_dir, "parking_slots.csv' INTO TABLE parking_slots FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (slot_id, zone_id, slot_number, slot_type, slot_status, is_active)");
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = CONCAT("LOAD DATA LOCAL INFILE '", @csv_dir, "parking_tickets.csv' INTO TABLE parking_tickets FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (ticket_id, ticket_number, vehicle_id, slot_id, attendant_in_id, @attendant_out_id, entry_time, @exit_time, ticket_status, created_at) SET attendant_out_id = NULLIF(@attendant_out_id, ''), exit_time = NULLIF(@exit_time, '')");
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = CONCAT("LOAD DATA LOCAL INFILE '", @csv_dir, "payments.csv' INTO TABLE payments FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' IGNORE 1 ROWS (payment_id, ticket_id, cashier_attendant_id, payment_time, duration_minutes, amount, payment_method, payment_status)");
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Required UPDATE demonstration with WHERE condition.
INSERT INTO vehicles (vehicle_id, license_plate, vehicle_type_id, owner_name, owner_phone)
VALUES (9999, 'TEST-9999', 2, 'Demo User', '03000000000');

UPDATE vehicles
SET owner_phone = '03111111111'
WHERE vehicle_id = 9999;

-- Required DELETE demonstration with WHERE condition.
DELETE FROM vehicles
WHERE vehicle_id = 9999;
