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

## Viva preparation

Use these as speaking notes, then explain each in your own words. The assignment requires each recorded answer to be 2–4 minutes; expand the examples and reasoning naturally to meet that time. Keep your face visible and do not share your screen.

### 1. Primary keys

A primary key is the column, or set of columns, that uniquely identifies every row in a table. It must be unique and cannot be NULL. A table has one primary key constraint, though that key can contain more than one column. Here, each table uses an automatically generated `id`.

Uniqueness matters because two rows must never be confused when the application looks up, edits, or deletes a record. The non-NULL rule matters because every row needs an identity. A stable key also lets other tables refer to a row reliably. For example, `bookings.event_id` refers to `events.id`, while `bookings.attendee_id` refers to `users.id`. Using generated IDs avoids relying on values such as names or titles, which can change or repeat. Event titles are not unique in this design, so a title cannot safely identify an event. A primary key also gives the database an efficient index for finding individual rows and helps keep relationships precise.

### 2. Foreign keys

A foreign key is a column, or group of columns, whose values must match a key in another table. It represents a relationship and enforces referential integrity. In this design, `events.organizer_id` refers to a user, and each booking refers both to an event and to a user.

The database will reject a booking whose event or user does not exist. It will also prevent deleting a referenced user or event while related records remain, because the schema uses `ON DELETE RESTRICT`. This protects booking history and prevents orphan rows. The foreign key does not by itself determine the user's role or enforce seat availability; those business rules need additional checks and triggers. A user may have no events or bookings, which is why the one-to-many relationships allow zero related rows on the many side. Each event still requires exactly one organizer, and each booking requires exactly one event and attendee because those foreign-key columns are also `NOT NULL`.

### 3. WHERE and HAVING

`WHERE` filters individual input rows before grouping and aggregation. `HAVING` filters the groups after `GROUP BY` has formed them and aggregate values have been calculated. In the sales query, `WHERE status = 'confirmed'` removes cancelled bookings before totals are computed. The `GROUP BY` creates one result per event, while `HAVING COUNT(b.id) > 2` keeps only events with more than two confirmed booking records.

This order matters. If cancelled bookings were included before grouping, the booking count, ticket total, or revenue could be wrong. An aggregate such as `COUNT` is generally not used in `WHERE` because the groups do not exist yet at that stage. `HAVING` is designed for conditions on aggregate results. Ordinary conditions that do not depend on aggregates should normally go in `WHERE`, which makes the input to grouping clear and avoids aggregating rows that will not contribute to the answer.

### 4. INNER JOIN and LEFT JOIN

`INNER JOIN` returns rows only when the join condition finds a matching row on both sides. `LEFT JOIN` returns every row from the left table, plus matching values from the right table when they exist. If there is no right-side match, the right-side columns are returned as NULL.

For example, an inner join between events and bookings omits events that have never been booked. A left join starting from events keeps those events and shows NULL booking columns for them. That is useful when a report must include all events, even events with no booking history. A condition on right-side columns placed in the `WHERE` clause can remove those NULL rows and make a left join behave like an inner join, so the placement of conditions matters. The required booking-history report uses inner joins because every booking must have both a matching attendee and event.
