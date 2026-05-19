# Milestone 2 - ERD Design and Normalization

Project: Smart Parking Lot Ticketing and Billing System  
Group: Mahnoor Khattak and Kanwal Ayaz

## Final normalized tables

1. attendants
2. vehicle_types
3. vehicles
4. parking_zones
5. parking_slots
6. parking_tickets
7. payments

## 1NF justification

1NF requires atomic columns, no repeating groups, and each row must be uniquely identifiable.

- attendants: Each staff member has one row. Name, username, role, phone, email, and status are stored as single atomic values. No repeating login records are stored in the same row.
- vehicle_types: Each row describes one vehicle category with one rate. Hourly rate and max daily rate are atomic numeric values.
- vehicles: Each vehicle has one license plate and one vehicle type. Owner name and phone are atomic values.
- parking_zones: Each row describes one logical zone/floor area. Zone name, description, and floor level are atomic.
- parking_slots: Each row stores one physical parking slot. Slot number, slot type, and slot status are not stored as lists.
- parking_tickets: Each ticket records one vehicle parking session. Entry time, exit time, status, and attendant references are atomic.
- payments: Each payment row records one payment for one finalized ticket. Amount, duration, method, and status are atomic.

Changes made for 1NF:

- Payment details were not stored inside parking_tickets as repeated billing columns.
- Vehicle type values were not repeated as text inside vehicles or tickets.
- Zone/floor information was not repeated inside every parking slot as free text.

## 2NF justification

2NF requires 1NF plus no partial dependency on part of a composite key. The final design mainly uses single-column primary keys, so non-key attributes depend on the full primary key of each table.

- attendants: full_name, username, role, status, phone, email, and password_hash depend on attendant_id.
- vehicle_types: type_name, description, hourly_rate, and max_daily_rate depend on vehicle_type_id.
- vehicles: license_plate, vehicle_type_id, owner_name, and owner_phone depend on vehicle_id.
- parking_zones: zone_name, description, and floor_level depend on zone_id.
- parking_slots: zone_id, slot_number, slot_type, slot_status, and is_active depend on slot_id.
- parking_tickets: vehicle_id, slot_id, attendant_in_id, attendant_out_id, entry_time, exit_time, and ticket_status depend on ticket_id.
- payments: ticket_id, cashier_attendant_id, payment_time, duration_minutes, amount, payment_method, and payment_status depend on payment_id.

Changes made for 2NF:

- Slot location details were moved from tickets into parking_slots and parking_zones.
- Vehicle details were moved from tickets into vehicles.
- Attendant details were moved from tickets/payments into attendants.

## 3NF justification

3NF requires 2NF plus no transitive dependencies. Non-key columns must not depend on other non-key columns.

- attendants: username, role, and status depend directly on attendant_id, not on each other.
- vehicle_types: hourly_rate and max_daily_rate depend on vehicle_type_id. They are not repeated in tickets or payments.
- vehicles: license_plate depends on vehicle_id. The vehicle type name and rates are not stored here; only vehicle_type_id is stored.
- parking_zones: floor_level and description depend on zone_id.
- parking_slots: zone details are not stored in parking_slots; only zone_id is stored.
- parking_tickets: no vehicle owner, vehicle type, slot zone, attendant name, or payment amount is repeated here. Those values are reached through foreign keys.
- payments: amount and duration are stored with the payment transaction, while ticket details remain in parking_tickets.

Changes made for 3NF:

- Vehicle type and rate data were separated into vehicle_types.
- Zone/floor details were separated into parking_zones.
- Staff data was separated into attendants.
- Payment information was separated into payments with a one-to-one relationship to closed tickets.

## Duplicate removal summary

- Repeated vehicle type text was replaced by vehicle_type_id.
- Repeated hourly rate information was kept only in vehicle_types.
- Repeated slot area/floor details were replaced by zone_id.
- Repeated attendant names were replaced by attendant_id references.
- Payment details were separated from parking_tickets.

## Integrity rules added

- Primary keys on all tables.
- Foreign keys between tickets, vehicles, slots, attendants, and payments.
- Unique constraints on username, email, license_plate, ticket_number, and one payment per ticket.
- Check constraints for non-negative rates and payment amounts.
- Generated unique columns in parking_tickets to prevent two OPEN tickets for the same slot or same vehicle.
