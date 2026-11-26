# SQL Database Projects

Relational database design and MySQL programming.

> Coursework for COMP2350 (Database Systems), Macquarie University, 2026.

## 1. Clinic database: [`01-clinic-database/`](01-clinic-database)

- [`schema.sql`](01-clinic-database/schema.sql): tables for staff, patients, appointments, invoices, invoice items and payments, with primary and foreign keys and constraints, plus sample data. Includes a junction table for splitting payments across invoices.
- [`queries.sql`](01-clinic-database/queries.sql): reporting queries using multi-table joins, LEFT JOINs to keep zero-count rows, aggregation with GROUP BY, subqueries and COALESCE.

Run `schema.sql`, then `queries.sql`, in MySQL 8.

## 2. GlobalCargo shipment booking: [`02-globalcargo-bookings/`](02-globalcargo-bookings)

A team project building a freight booking system. This folder contains my part:

- **`Cancel_Shipment_Booking` stored procedure** enforcing three business rules:
  - a booking can only be cancelled while its status is `BOOKED`
  - cancelling must free the reserved capacity and update the invoice within the same procedure call
  - `DELIVERED` or `CANCELLED` shipments can't change status
- **Test suite:** repeatable test data, plus expected-vs-actual tests covering unpaid, partially paid and invalid-status cases

The base schema and seed data were supplied by the unit and aren't included.

## Tech

MySQL 8 · stored procedures · transactions · relational modelling
