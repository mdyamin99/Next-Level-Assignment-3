-- EventHive · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1
-- Booking history: every booking with the attendee's name and the event title.
-- INNER JOIN across all three tables, booking ID from lowest to highest.
-- Cancelled bookings are included because the join does not filter on status.
select
  b.id as booking_id,
  u.name as attendee_name,
  e.id as event_id,
  e.title as event_title,
  b.tickets_booked as tickets_booked,
  b.total_price as total_price,
  b.status as status
from
  bookings as b
  inner join users as u on b.attendee_id = u.id
  inner join events as e on b.event_id = e.id
order by
  b.id asc;

-- Query 2
-- Events that have never received a booking (no row at all in bookings).
-- NOT EXISTS keeps an event out of the result if even one booking points to it,
-- so an event whose only bookings were cancelled still counts as having history.
select
  e.id as event_id,
  e.title as title,
  e.category as category
from
  events as e
where
  not exists (
    select
      *
    from
      bookings as b
    where
      b.event_id = e.id
  )
order by
  e.id asc;

-- Query 3
-- Available tech events starting on or after 2027-02-01 09:00 Dhaka time.
-- The cutoff is a fixed timestamp, so the result does not depend on the run date.
-- Three conditions are joined with AND; sorted by start time, then event ID.
select
  id as event_id,
  title,
  available_seats,
  price
from
  events
where
  category = 'tech'
  and available_seats >= 1
  and date >= timestamptz '2027-02-01 09:00:00+06'
order by
  date asc,
  id asc;

-- Query 4
-- Ticket sales and revenue for events with more than two confirmed bookings.
-- WHERE removes cancelled bookings BEFORE grouping, because cancelled bookings
-- must not count towards sales or revenue.
-- HAVING then keeps only the groups with more than two confirmed bookings.
-- Grouping by event ID keeps two events with the same title separate.
select
  e.id as event_id,
  e.title,
  count(b.id) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue
from
  events as e
  join bookings as b on b.event_id = e.id
where
  b.status = 'confirmed'
group by
  e.id,
  e.title
having
  count(b.id) > 2
order by
  revenue desc,
  e.id asc;
