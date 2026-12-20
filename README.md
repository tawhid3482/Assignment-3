# EventHive — Database Design & SQL Queries

## Project Overview

EventHive is a PostgreSQL database design for an event booking platform. It models users, events, and bookings, and includes four SQL reports for booking history, events with no booking history, available tech events, and ticket sales and revenue.

## Design Considerations

- The database has three related tables: `users`, `events`, and `bookings`.
- Users can have the `attendee` or `organizer` role. The default role is `attendee`.
- Events belong to one organizer. Attendees and organizers can book events organized by someone else; organizers cannot book their own events.
- An event must have a positive seat capacity. Available seats must remain between zero and total capacity, and new events start with all seats available.
- Ticket prices cannot be negative. A booking keeps the total price from the time it was made, even if the event price later changes.
- Confirmed bookings reserve seats. A booking is rejected when there are not enough seats. Cancelling restores seats and keeps the booking record in history.
- Booking statuses are `confirmed` or `cancelled`; the default is `confirmed`. Cancelled bookings are excluded from ticket sales and revenue reports.
- Users may book the same event more than once.
- Passwords are stored as hashes. Tables use automatically populated `created_at` and `updated_at` timestamps; `updated_at` refreshes when a row changes.

## Database Tables

### `users`

Stores attendee and organizer accounts.

| Column | Description |
|---|---|
| `id` | Auto-generated primary key. |
| `name` | User name; required. |
| `email` | Required and unique. |
| `password_hash` | Required password hash. |
| `role` | `attendee` or `organizer`; defaults to `attendee`. |
| `created_at`, `updated_at` | Record creation and update timestamps. |

### `events`

Stores event details, organizer, ticket price, and seat availability.

| Column | Description |
|---|---|
| `id` | Auto-generated primary key. |
| `title` | Required; titles do not need to be unique. |
| `description`, `category`, `location` | Required event details. |
| `starts_at` | Required event date and time. |
| `total_seats` | Required capacity greater than zero. |
| `available_seats` | Required; from zero through `total_seats`. New events start at capacity. |
| `price` | Required, nonnegative, with two decimal places. |
| `organizer_id` | Required foreign key to `users.id`. |
| `created_at`, `updated_at` | Record creation and update timestamps. |

### `bookings`

Stores ticket reservations and connects users with events.

| Column | Description |
|---|---|
| `id` | Auto-generated primary key. |
| `event_id` | Required foreign key to `events.id`. |
| `attendee_id` | Required foreign key to `users.id`. |
| `tickets_booked` | Required quantity greater than zero. |
| `total_price` | Required booking total captured at booking time. |
| `status` | `confirmed` or `cancelled`; defaults to `confirmed`. |
| `created_at`, `updated_at` | Record creation and update timestamps. |

## Table Relationships

| Relationship | Cardinality | Description |
|---|---|---|
| `users` → `events` | One-to-many | A user can organize multiple events; each event has one organizer. |
| `users` → `bookings` | One-to-many | A user can make multiple bookings; each booking belongs to one user. |
| `events` → `bookings` | One-to-many | An event can receive multiple bookings; each booking belongs to one event. |
| `users` ↔ `events` | Many-to-many | Users can attend multiple events and events can have multiple attendees; `bookings` connects them and stores booking details. |

## ERD link

[View the EventHive database design in DrawSQL](https://drawsql.app/teams/saikat-1/diagrams/eventhive-database-design)

```mermaid
erDiagram
    USERS ||--o{ EVENTS : organizes
    USERS ||--o{ BOOKINGS : makes
    EVENTS ||--o{ BOOKINGS : receives

    USERS {
        bigint id PK
        varchar name "NOT NULL"
        varchar email "NOT NULL, UNIQUE"
        text password_hash "NOT NULL"
        varchar role "attendee or organizer"
        timestamptz created_at
        timestamptz updated_at
    }
    EVENTS {
        bigint id PK
        varchar title "NOT NULL, not unique"
        text description "NOT NULL"
        varchar category "NOT NULL"
        timestamptz starts_at "NOT NULL"
        varchar location "NOT NULL"
        integer total_seats "greater than zero"
        integer available_seats "between zero and total_seats"
        numeric price "nonnegative, two decimal places"
        bigint organizer_id FK
        timestamptz created_at
        timestamptz updated_at
    }
    BOOKINGS {
        bigint id PK
        bigint event_id FK
        bigint attendee_id FK
        integer tickets_booked "greater than zero"
        numeric total_price "price at booking time"
        varchar status "confirmed or cancelled"
        timestamptz created_at
        timestamptz updated_at
    }
```

## queries.sql Explanation

All four required reports are in [`queries.sql`](queries.sql), each labeled with a SQL comment.

### Query 1: Booking History — `INNER JOIN`

Shows every booking with the attendee name, event ID and title, ticket quantity, original booking total, and status. It includes both confirmed and cancelled bookings and sorts by booking ID.

### Query 2: Events with No Booking History — `NOT EXISTS`

Finds events with no booking rows of any status. An event with cancelled bookings is still considered to have booking history.

### Query 3: Available Tech Events — `WHERE` and `AND`

Finds `tech` events with at least one available seat and a start time on or after February 1, 2027 at 09:00 Dhaka time (UTC+06:00). Results are sorted by start time and then event ID.

### Query 4: Ticket Sales and Revenue — `GROUP BY` and `HAVING`

Uses confirmed bookings only and returns events with more than two confirmed booking records. It calculates the confirmed booking count, total tickets sold, and total revenue for each event, then sorts by revenue from highest to lowest.

## Key Features

- Three-table relational design with primary and foreign keys.
- Unique email addresses and restricted user roles.
- Event capacity and available seat rules.
- Confirmed and cancelled booking states with seat reservation and restoration.
- Booking totals preserved at the time of booking.
- Booking history retained after cancellation.
- Revenue and ticket totals calculated from confirmed bookings only.
- SQL examples using `INNER JOIN`, `NOT EXISTS`, `WHERE`, `GROUP BY`, `HAVING`, `COUNT`, and `SUM`.
- Automatically populated creation and update timestamps.

## Viva Video

- [Question 1 — Viva video](https://drive.google.com/file/d/1Z8NkFMHgF7SUbWDIhozR2f7RUkniEXpA/view?usp=sharing)
- [Question 2 — Viva video](https://drive.google.com/file/d/100JIOX5PZ8hT9KTvttC3iElw7RlYgk6-/view?usp=sharing)
- [Question 3 — Viva video](https://drive.google.com/file/d/1K8M8QYK1PdeNZXA1F3Gu3ZSAeavz8_zP/view?usp=sharing)
- [Question 4 — Viva video](https://drive.google.com/file/d/1Rxsz1ieI5-3sdc9eWSDEHGqPczAO8xQh/view?usp=sharing)

## Conclusion

EventHive demonstrates a relational design for managing events and bookings while preserving seat availability and booking history. The accompanying SQL reports show how joins, existence checks, filters, and aggregate functions answer common event platform questions.
