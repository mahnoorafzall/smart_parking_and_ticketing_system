-- Smart Parking Lot Ticketing & Billing System
-- Milestone 4: MySQL DDL script
-- Target: MySQL 8.x / MySQL Workbench

CREATE DATABASE IF NOT EXISTS smart_parking_db;
USE smart_parking_db;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS parking_tickets;
DROP TABLE IF EXISTS parking_slots;
DROP TABLE IF EXISTS vehicles;
DROP TABLE IF EXISTS parking_zones;
DROP TABLE IF EXISTS vehicle_types;
DROP TABLE IF EXISTS attendants;

CREATE TABLE attendants (
    attendant_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('ATTENDANT','MANAGER','ADMIN') NOT NULL DEFAULT 'ATTENDANT',
    status ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    phone VARCHAR(20),
    email VARCHAR(120),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_attendants_username UNIQUE (username),
    CONSTRAINT uq_attendants_email UNIQUE (email),
    CONSTRAINT chk_attendants_email CHECK (email IS NULL OR email LIKE '%@%')
);

CREATE TABLE vehicle_types (
    vehicle_type_id INT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    hourly_rate DECIMAL(10,2) NOT NULL,
    max_daily_rate DECIMAL(10,2) NOT NULL,
    CONSTRAINT uq_vehicle_types_name UNIQUE (type_name),
    CONSTRAINT chk_vehicle_types_rate CHECK (hourly_rate >= 0 AND max_daily_rate >= hourly_rate)
);

CREATE TABLE parking_zones (
    zone_id INT PRIMARY KEY,
    zone_name VARCHAR(30) NOT NULL,
    description VARCHAR(255),
    floor_level INT NOT NULL,
    CONSTRAINT uq_parking_zones_name UNIQUE (zone_name)
);

CREATE TABLE vehicles (
    vehicle_id INT PRIMARY KEY,
    license_plate VARCHAR(30) NOT NULL,
    vehicle_type_id INT NOT NULL,
    owner_name VARCHAR(100),
    owner_phone VARCHAR(20),
    CONSTRAINT uq_vehicles_license_plate UNIQUE (license_plate),
    CONSTRAINT fk_vehicles_vehicle_type
        FOREIGN KEY (vehicle_type_id) REFERENCES vehicle_types(vehicle_type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_vehicles_vehicle_type_id (vehicle_type_id),
    INDEX idx_vehicles_license_plate (license_plate)
);

CREATE TABLE parking_slots (
    slot_id INT PRIMARY KEY,
    zone_id INT NOT NULL,
    slot_number VARCHAR(20) NOT NULL,
    slot_type ENUM('STANDARD','COMPACT','DISABLED','EV') NOT NULL DEFAULT 'STANDARD',
    slot_status ENUM('AVAILABLE','OCCUPIED','MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_parking_slots_zone_slot UNIQUE (zone_id, slot_number),
    CONSTRAINT fk_parking_slots_zone
        FOREIGN KEY (zone_id) REFERENCES parking_zones(zone_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_parking_slots_zone_id (zone_id),
    INDEX idx_parking_slots_status (slot_status)
);

CREATE TABLE parking_tickets (
    ticket_id INT PRIMARY KEY,
    ticket_number VARCHAR(30) NOT NULL,
    vehicle_id INT NOT NULL,
    slot_id INT NOT NULL,
    attendant_in_id INT NOT NULL,
    attendant_out_id INT NULL,
    entry_time DATETIME NOT NULL,
    exit_time DATETIME NULL,
    ticket_status ENUM('OPEN','CLOSED','CANCELLED') NOT NULL DEFAULT 'OPEN',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    active_slot_id INT GENERATED ALWAYS AS (CASE WHEN ticket_status = 'OPEN' THEN slot_id ELSE NULL END) STORED,
    active_vehicle_id INT GENERATED ALWAYS AS (CASE WHEN ticket_status = 'OPEN' THEN vehicle_id ELSE NULL END) STORED,
    CONSTRAINT uq_parking_tickets_ticket_number UNIQUE (ticket_number),
    CONSTRAINT uq_parking_tickets_active_slot UNIQUE (active_slot_id),
    CONSTRAINT uq_parking_tickets_active_vehicle UNIQUE (active_vehicle_id),
    CONSTRAINT chk_parking_tickets_exit_after_entry CHECK (exit_time IS NULL OR exit_time >= entry_time),
    CONSTRAINT fk_parking_tickets_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_parking_tickets_slot
        FOREIGN KEY (slot_id) REFERENCES parking_slots(slot_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_parking_tickets_attendant_in
        FOREIGN KEY (attendant_in_id) REFERENCES attendants(attendant_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_parking_tickets_attendant_out
        FOREIGN KEY (attendant_out_id) REFERENCES attendants(attendant_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_parking_tickets_vehicle_id (vehicle_id),
    INDEX idx_parking_tickets_slot_id (slot_id),
    INDEX idx_parking_tickets_attendant_in_id (attendant_in_id),
    INDEX idx_parking_tickets_attendant_out_id (attendant_out_id),
    INDEX idx_parking_tickets_status (ticket_status),
    INDEX idx_parking_tickets_entry_time (entry_time)
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    ticket_id INT NOT NULL,
    cashier_attendant_id INT NOT NULL,
    payment_time DATETIME NOT NULL,
    duration_minutes INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('CASH','CARD','EASYPAISA','JAZZCASH') NOT NULL,
    payment_status ENUM('PAID','REFUNDED','VOID') NOT NULL DEFAULT 'PAID',
    CONSTRAINT uq_payments_ticket UNIQUE (ticket_id),
    CONSTRAINT chk_payments_duration CHECK (duration_minutes > 0),
    CONSTRAINT chk_payments_amount CHECK (amount >= 0),
    CONSTRAINT fk_payments_ticket
        FOREIGN KEY (ticket_id) REFERENCES parking_tickets(ticket_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_payments_cashier
        FOREIGN KEY (cashier_attendant_id) REFERENCES attendants(attendant_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_payments_ticket_id (ticket_id),
    INDEX idx_payments_cashier_attendant_id (cashier_attendant_id),
    INDEX idx_payments_payment_time (payment_time)
);
