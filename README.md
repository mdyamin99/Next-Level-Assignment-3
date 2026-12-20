# EventHive — Event Booking Database

## Project Overview

EventHive is a PostgreSQL database project for an event ticketing platform.
It stores users, events and bookings, and answers practical questions such as which events have never received a booking, which tech events still have seats, and how much each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations

- The database has three tables: `users`, `events` and `bookings`.

- Roles (`attendee` / `organizer`) and booking statuses (`confirmed` / `cancelled`) use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.

- An organizer can only book tickets for events run by someone else, so the `bookings` table never points at the organizer of that event.

- A booking keeps its `total_price` as it was at the time of booking. A later change to an event's price does not change old bookings.

- `available_seats` always stays between zero and `total_seats`, inclusive, and `total_seats` must be positive.

- The price can be zero but never negative, and monetary amounts are stored with two decimal places.

- Cancelling a booking restores its seats and keeps the row, so booking history is never deleted — cancelled bookings are simply excluded from sales and revenue.

- Passwords are stored as hashes, never as plain text.

- Every table has `created_at` and `updated_at` timestamps that fill in automatically.

- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

---

## Database Tables

### Users Table

Stores everyone who uses EventHive — attendees and organizers.

Attributes:

- id (Primary Key, auto-generated)

- name (required)

- email (Unique, required)

- password (required, hashed)

- role (`attendee` or `organizer`, default `attendee`)

- created_at, updated_at

---

### Events Table

Stores the events that organizers run.

Attributes:

- id (Primary Key, auto-generated)

- title (required, not unique because two events can share a title)

- description (required)

- category (required)

- date (date and time of the event, required)

- location (required)

- total_seats (greater than 0)

- available_seats (between 0 and total_seats)

- price (0 or more, two decimal places)

- organizer_id (Foreign Key referencing Users)

- created_at, updated_at

---

### Bookings Table

Stores every ticket reservation. It links users and events.

Attributes:

- id (Primary Key, auto-generated)

- event_id (Foreign Key referencing Events)

- attendee_id (Foreign Key referencing Users)

- tickets_booked (at least 1)

- total_price (tickets_booked × price at the time of booking, 0 or more)

- status (`confirmed` or `cancelled`, default `confirmed`)

- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
| --- | --- | --- | --- |
| User → Events | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The `bookings` table sits in the middle and holds the extra data such as tickets, price and status. |

---

## ERD

[EventHive ERD](https://drawsql.app/teams/md-yamin/diagrams/assignment-3)

---

## queries.sql Explanation

All four queries are written in the `queries.sql` file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN

Requirement:
Return the booking ID, attendee's name, event ID, event title, ticket quantity, original booking total, and status for every booking, including cancelled ones, ordered by booking ID ascending.

Explanation:
The `bookings` table is joined to `users` through `attendee_id` and to `events` through `event_id`, both with INNER JOIN.
Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.
No filter is placed on `status`, so cancelled bookings appear too, and ORDER BY booking ID gives the required order.

---

### Query 2: NOT EXISTS

Requirement:
Find events that have never received a booking.

Explanation:
For each event, the inner SELECT looks for any row in `bookings` that points to it.
NOT EXISTS keeps the event only when that search finds nothing.
An event whose only bookings were cancelled still has booking history, so it is not listed.

---

### Query 3: WHERE

Requirement:
List `tech` events with at least one available seat that start on or after 2027-02-01 09:00 Dhaka time.

Explanation:
Three conditions are joined with AND: the category is `tech`, `available_seats` is at least 1, and the start time is on or after the fixed cutoff `2027-02-01 09:00:00+06`.
The cutoff is written as a fixed timestamp, so the result does not change depending on the day the query is run.
The result is sorted by start time, then by event ID.

---

### Query 4: GROUP BY and HAVING

Requirement:
Find events with more than two confirmed bookings and show the confirmed booking count, total tickets sold, and revenue.

Explanation:
WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows — and cancelled bookings must not count towards sales or revenue.
GROUP BY event ID makes one group per event, which keeps two events with the same title separate.
HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.
The result is sorted by revenue (highest first), then by event ID so equal revenues break ties with the smaller ID.

---

## Key Features

- Clean three-table design with proper keys and constraints

- Price snapshot stored at booking time, so old totals never change

- Seat counts restored on cancellation while keeping booking history

- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM

- Queries written in PostgreSQL to match the sample data and expected results

---

## Viva Video

[Viva video link](https://drive.google.com/drive/folders/1_wlQ6CKWisQ4oIwQsukt_d6_EFTgtOhg?usp=sharing)

---

## Conclusion

EventHive shows how a simple event ticketing platform can be modelled with three related tables — users, events and bookings — and queried with joins, existence checks, filters and grouped reports, while respecting business rules such as seat availability, cancellation handling and price snapshots.
