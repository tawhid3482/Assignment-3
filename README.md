# EventHive — Database Design & SQL Queries

PostgreSQL submission for Assignment 3. Create a fresh database, then run `schema.sql`; run `queries.sql` for the four required reports.

## ERD

View the database design in [DrawSQL](https://drawsql.app/teams/saikat-1/diagrams/eventhive-database-design).

```mermaid
erDiagram
    USERS ||--o{ EVENTS : "organizes (1:N)"
    USERS ||--o{ BOOKINGS : "makes (1:N)"
    EVENTS ||--o{ BOOKINGS : "receives (1:N)"

    USERS {
        bigint id PK
        varchar name "NOT NULL"
        varchar email "NOT NULL, UNIQUE"
        text password_hash "NOT NULL"
        varchar role "NOT NULL, DEFAULT attendee, attendee|organizer"
        timestamptz created_at "NOT NULL, DEFAULT now"
        timestamptz updated_at "NOT NULL, DEFAULT now, refreshed on update"
    }
    EVENTS {
        bigint id PK
        varchar title "NOT NULL"
        text description "NOT NULL"
        varchar category "NOT NULL"
        timestamptz starts_at "NOT NULL"
        varchar location "NOT NULL"
        integer total_seats "NOT NULL, > 0"
        integer available_seats "NOT NULL, 0..total_seats, starts at total_seats"
        numeric price "NOT NULL, >= 0, 2 decimals"
        bigint organizer_id FK "NOT NULL -> users.id"
        timestamptz created_at
        timestamptz updated_at
    }
    BOOKINGS {
        bigint id PK
        bigint event_id FK "NOT NULL -> events.id"
        bigint attendee_id FK "NOT NULL -> users.id"
        integer tickets_booked "NOT NULL, > 0"
        numeric total_price "NOT NULL, price snapshot"
        varchar status "NOT NULL, DEFAULT confirmed, confirmed|cancelled"
        timestamptz created_at
        timestamptz updated_at
    }
```

The two relationships through `bookings` represent attendance as many-to-many: one user can attend many events, and one event can have many users. The organizer relationship is independent. Event titles are intentionally not unique.

## Business rules enforced

- Identity columns generate each table's primary key. Foreign keys and `NOT NULL` constraints ensure every event has an organizer and every booking has a user and event.
- A trigger initializes event availability to capacity. Reservation triggers lock the event row, reject over-capacity reservations, snapshot the current ticket price, and decrement availability atomically.
- Organizers may book other organizers' events but cannot book their own. Bookings are created as confirmed; only confirmed-to-cancelled transitions are accepted. Cancellation restores seats and retains the row. Booking facts and original totals cannot be edited.
- Timestamp triggers refresh `updated_at` on updates. Monetary fields use fixed decimal precision.

## Viva video links

- Question 1: [Watch video](https://drive.google.com/file/d/1Z8NkFMHgF7SUbWDIhozR2f7RUkniEXpA/view?usp=sharing)
- Question 2: [Watch video](https://drive.google.com/file/d/100JIOX5PZ8hT9KTvttC3iElw7RlYgk6-/view?usp=sharing)
- Question 3: [Watch video](https://drive.google.com/file/d/1K8M8QYK1PdeNZXA1F3Gu3ZSAeavz8_zP/view?usp=sharing)
- Question 4: [Watch video](https://drive.google.com/file/d/1Rxsz1ieI5-3sdc9eWSDEHGqPczAO8xQh/view?usp=sharing)

