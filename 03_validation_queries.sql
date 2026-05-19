-- Smart Parking Lot Ticketing & Billing System
-- Milestone 5: Validation queries and expected outputs

USE smart_parking_db;

-- 1. Row count checks. Expected row counts are shown in comments.
SELECT 'attendants' AS table_name, COUNT(*) AS row_count FROM attendants;          -- expected: 50
SELECT 'vehicle_types' AS table_name, COUNT(*) AS row_count FROM vehicle_types;    -- expected: 6
SELECT 'parking_zones' AS table_name, COUNT(*) AS row_count FROM parking_zones;    -- expected: 5
SELECT 'parking_slots' AS table_name, COUNT(*) AS row_count FROM parking_slots;    -- expected: 100
SELECT 'vehicles' AS table_name, COUNT(*) AS row_count FROM vehicles;              -- expected: 100
SELECT 'parking_tickets' AS table_name, COUNT(*) AS row_count FROM parking_tickets;-- expected: 100
SELECT 'payments' AS table_name, COUNT(*) AS row_count FROM payments;              -- expected: 75

-- 2. NULL checks on key columns. Each query should return 0.
SELECT COUNT(*) AS null_attendant_keys FROM attendants WHERE attendant_id IS NULL OR username IS NULL;
SELECT COUNT(*) AS null_vehicle_type_keys FROM vehicle_types WHERE vehicle_type_id IS NULL OR type_name IS NULL;
SELECT COUNT(*) AS null_zone_keys FROM parking_zones WHERE zone_id IS NULL OR zone_name IS NULL;
SELECT COUNT(*) AS null_slot_keys FROM parking_slots WHERE slot_id IS NULL OR zone_id IS NULL OR slot_number IS NULL;
SELECT COUNT(*) AS null_vehicle_keys FROM vehicles WHERE vehicle_id IS NULL OR license_plate IS NULL OR vehicle_type_id IS NULL;
SELECT COUNT(*) AS null_ticket_keys FROM parking_tickets WHERE ticket_id IS NULL OR vehicle_id IS NULL OR slot_id IS NULL OR attendant_in_id IS NULL OR entry_time IS NULL;
SELECT COUNT(*) AS null_payment_keys FROM payments WHERE payment_id IS NULL OR ticket_id IS NULL OR cashier_attendant_id IS NULL OR payment_time IS NULL;

-- 3. JOIN-based foreign key integrity checks. Each query should return 0.
SELECT COUNT(*) AS orphan_vehicle_types
FROM vehicles v
LEFT JOIN vehicle_types vt ON vt.vehicle_type_id = v.vehicle_type_id
WHERE vt.vehicle_type_id IS NULL;

SELECT COUNT(*) AS orphan_slot_zones
FROM parking_slots ps
LEFT JOIN parking_zones pz ON pz.zone_id = ps.zone_id
WHERE pz.zone_id IS NULL;

SELECT COUNT(*) AS orphan_ticket_vehicles
FROM parking_tickets pt
LEFT JOIN vehicles v ON v.vehicle_id = pt.vehicle_id
WHERE v.vehicle_id IS NULL;

SELECT COUNT(*) AS orphan_ticket_slots
FROM parking_tickets pt
LEFT JOIN parking_slots ps ON ps.slot_id = pt.slot_id
WHERE ps.slot_id IS NULL;

SELECT COUNT(*) AS orphan_ticket_attendants
FROM parking_tickets pt
LEFT JOIN attendants ai ON ai.attendant_id = pt.attendant_in_id
LEFT JOIN attendants ao ON ao.attendant_id = pt.attendant_out_id
WHERE ai.attendant_id IS NULL OR (pt.attendant_out_id IS NOT NULL AND ao.attendant_id IS NULL);

SELECT COUNT(*) AS orphan_payment_tickets
FROM payments p
LEFT JOIN parking_tickets pt ON pt.ticket_id = p.ticket_id
WHERE pt.ticket_id IS NULL;

-- 4. Business validation examples.
SELECT COUNT(*) AS open_tickets_without_exit_time
FROM parking_tickets
WHERE ticket_status = 'OPEN' AND exit_time IS NULL; -- expected: 25

SELECT COUNT(*) AS paid_closed_ticket_matches
FROM payments p
JOIN parking_tickets pt ON pt.ticket_id = p.ticket_id
WHERE pt.ticket_status = 'CLOSED' AND p.payment_status = 'PAID'; -- expected: 75

SELECT ps.slot_status, COUNT(*) AS total_slots
FROM parking_slots ps
GROUP BY ps.slot_status;
