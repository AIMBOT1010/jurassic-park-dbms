-- =====================================================================
--  JURASSIC PARK MANAGEMENT SYSTEM  -  File 4 of 4 : Transactions
--  Each block is "-- T<n>: title" followed by the statements.
--  Run it with the helper script (docs/run_queries.py) or paste each
--  block into MySQL Workbench.
-- =====================================================================
USE jurassic_park;

-- T1: Successful booking transaction (ACID - all steps commit together)
--     A visitor buys 3 Standard tickets for 2026-12-30 and reserves two attractions.
--     Booking row + 2 reservation rows are one unit of work.
START TRANSACTION;

INSERT INTO booking (visitor_id, booked_on, visit_date, ticket_type, num_tickets, price_per_ticket)
VALUES (9, '2026-12-02', '2026-12-30', 'Standard', 3, 85.00);

SET @new_booking = LAST_INSERT_ID();

INSERT INTO booking_attraction (booking_id, attraction_id, slot_time, participants)
VALUES (@new_booking, 5, '2026-12-30 10:00:00', 3),
       (@new_booking, 9, '2026-12-30 12:00:00', 3);

COMMIT;

SELECT b.booking_id, b.visit_date, b.num_tickets, b.total_amount, a.name AS attraction, ba.slot_time, ba.participants
FROM booking b
JOIN booking_attraction ba ON ba.booking_id = b.booking_id
JOIN attraction a          ON a.attraction_id = ba.attraction_id
WHERE b.booking_id = @new_booking;

-- T2: Failed transaction rolled back (ATOMICITY)
--     A booking for 2 tickets tries to reserve the Raptor Encounter for 6 participants.
--     The trigger raises an error, so the whole booking is undone with ROLLBACK and
--     nothing is left half-saved.  (Run with `mysql --force` so the script continues
--     after the error.)
START TRANSACTION;

INSERT INTO booking (visitor_id, booked_on, visit_date, ticket_type, num_tickets, price_per_ticket)
VALUES (5, '2026-12-02', '2026-12-31', 'Premium', 2, 125.00);

SET @bad_booking = LAST_INSERT_ID();

INSERT INTO booking_attraction (booking_id, attraction_id, slot_time, participants)
VALUES (@bad_booking, 2, '2026-12-31 10:00:00', 6);   -- 6 participants but only 2 tickets -> ERROR

ROLLBACK;

SELECT COUNT(*) AS bookings_for_2026_12_31_after_rollback FROM booking WHERE visit_date = '2026-12-31';

-- T3: Moving a dinosaur between enclosures (CONSISTENCY via trigger)
--     Valid move: the quarantined Pteranodon Gust is healed and goes back to the aviary.
START TRANSACTION;
UPDATE dinosaur SET enclosure_id = 5 WHERE name = 'Gust';
SELECT d.name, e.name AS enclosure FROM dinosaur d JOIN enclosure e ON e.enclosure_id = d.enclosure_id WHERE d.name = 'Gust';
ROLLBACK;

-- T4: Invalid move rejected by the capacity trigger (Tyrant Valley is full: 2 of 2)
START TRANSACTION;
UPDATE dinosaur SET enclosure_id = 1 WHERE name = 'Ember';      -- ERROR: Enclosure is at full capacity
ROLLBACK;

-- T5: Clean up the demo booking created by T1 so the sample data is unchanged
DELETE FROM booking WHERE visit_date = '2026-12-30' AND visitor_id = 9;
SELECT COUNT(*) AS bookings_total FROM booking;
