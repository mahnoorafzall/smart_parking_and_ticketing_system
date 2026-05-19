# Milestone 3 - Dataflow Description

Project: Smart Parking Lot Ticketing and Billing System

## Data input

Data enters the system through the parking attendant interface.

1. Attendant login data is checked against the attendants table.
2. Vehicle check-in data starts with a license plate and vehicle type.
3. The system searches parking_slots for an available slot.
4. The system creates a parking_tickets row with vehicle_id, slot_id, attendant_in_id, and entry_time.
5. The assigned slot is shown as occupied.

## Data processing inside the database

- vehicles stores license plates and vehicle type references.
- vehicle_types stores billing rates for each vehicle category.
- parking_zones groups slots by physical area and floor.
- parking_slots stores each slot and its current availability status.
- parking_tickets stores each parking session from entry to exit.
- payments stores the final paid amount after checkout.

At checkout, the system finds the OPEN ticket by license plate or ticket number. It updates exit_time and ticket_status, calculates duration from entry_time to exit_time, reads the billing rate through vehicle_type_id, and inserts one payment record.

## Data output

The system produces:

- Digital ticket at check-in.
- Receipt at checkout.
- Live dashboard of occupied and available slots.
- Daily revenue report using SUM(amount) from payments.
- Search result for parked cars by license plate.
- Audit trail showing which attendant checked a vehicle in or out.

## CSV export for milestone submission

One CSV file is exported per table:

- attendants.csv
- vehicle_types.csv
- vehicles.csv
- parking_zones.csv
- parking_slots.csv
- parking_tickets.csv
- payments.csv
