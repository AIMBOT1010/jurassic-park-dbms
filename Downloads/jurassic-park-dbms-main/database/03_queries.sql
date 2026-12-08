-- =====================================================================
--  JURASSIC PARK MANAGEMENT SYSTEM  -  File 3 of 4 : SQL queries
--  30 queries.  Each block starts with a "-- Q<n> [category]: title"
--  line; the matching output is in docs/queries_output.md
--  Queries 27 to 29 (UPDATE / DELETE) run inside a transaction and are rolled
--  back at the end so the sample data stays intact for the next run.
-- =====================================================================
USE jurassic_park;

-- Q1 [Basic SELECT]: List every species with its diet and danger level
SELECT species_id, common_name, scientific_name, diet_type, danger_level
FROM species;

-- Q2 [WHERE + ORDER BY]: Dangerous carnivores (danger level 4 or 5), most dangerous first
SELECT common_name, diet_type, danger_level, avg_adult_weight_kg
FROM species
WHERE diet_type = 'Carnivore' AND danger_level >= 4
ORDER BY danger_level DESC, avg_adult_weight_kg DESC;

-- Q3 [DISTINCT]: Which countries do our visitors come from?
SELECT DISTINCT country
FROM visitor
ORDER BY country;

-- Q4 [WHERE + AND + BETWEEN]: Dinosaurs born in 2020 or later whose name falls alphabetically between 'D' and 'T'
SELECT name, birth_date, weight_kg, health_status
FROM dinosaur
WHERE birth_date >= '2020-01-01'
  AND name BETWEEN 'D' AND 'T'
ORDER BY name;

-- Q5 [COUNT + GROUP BY]: Number of living dinosaurs of each species
SELECT s.common_name, COUNT(d.dino_id) AS living_dinosaurs
FROM species s
LEFT JOIN dinosaur d ON d.species_id = s.species_id AND d.health_status <> 'Deceased'
GROUP BY s.species_id, s.common_name
ORDER BY living_dinosaurs DESC, s.common_name;

-- Q6 [AVG + MIN + MAX + HAVING]: Weight statistics for species that have at least 2 living dinosaurs
SELECT s.common_name,
       COUNT(*)                  AS dinosaurs,
       ROUND(AVG(d.weight_kg),1) AS avg_weight_kg,
       MIN(d.weight_kg)          AS lightest_kg,
       MAX(d.weight_kg)          AS heaviest_kg
FROM dinosaur d
JOIN species s ON s.species_id = d.species_id
WHERE d.health_status <> 'Deceased'
GROUP BY s.species_id, s.common_name
HAVING COUNT(*) >= 2
ORDER BY avg_weight_kg DESC;

-- Q7 [INNER JOIN]: Where does every living dinosaur live? (dinosaur + species + enclosure)
SELECT d.name AS dinosaur, s.common_name AS species, e.name AS enclosure, d.health_status
FROM dinosaur d
INNER JOIN species   s ON s.species_id   = d.species_id
INNER JOIN enclosure e ON e.enclosure_id = d.enclosure_id
WHERE d.health_status <> 'Deceased'
ORDER BY e.name, d.name;

-- Q8 [VIEW]: Enclosure occupancy report (uses view v_enclosure_occupancy)
SELECT name, enclosure_type, status, capacity, current_dinosaurs, free_slots, occupancy_pct
FROM v_enclosure_occupancy
ORDER BY occupancy_pct DESC;

-- Q9 [LEFT JOIN + IS NULL]: Enclosures that currently hold no living dinosaur
SELECT e.name, e.enclosure_type, e.status
FROM enclosure e
LEFT JOIN dinosaur d ON d.enclosure_id = e.enclosure_id AND d.health_status <> 'Deceased'
WHERE d.dino_id IS NULL;

-- Q10 [Self-join x3]: Family tree - every park-born dinosaur with its sire and dam
SELECT kid.name      AS offspring,
       sp.common_name AS species,
       sire.name     AS sire,
       dam.name      AS dam,
       kid.birth_date
FROM dinosaur kid
JOIN breeding_record b ON b.breeding_id = kid.breeding_id
JOIN dinosaur sire     ON sire.dino_id  = b.sire_id
JOIN dinosaur dam      ON dam.dino_id   = b.dam_id
JOIN species sp        ON sp.species_id = kid.species_id
ORDER BY kid.birth_date;

-- Q11 [GROUP BY + SUM]: Breeding success per species (eggs laid vs hatched)
SELECT s.common_name,
       COUNT(*)              AS attempts,
       SUM(b.eggs_laid)      AS eggs_laid,
       SUM(b.eggs_hatched)   AS eggs_hatched,
       ROUND(100 * SUM(b.eggs_hatched) / SUM(b.eggs_laid), 1) AS hatch_rate_pct
FROM breeding_record b
JOIN dinosaur sire ON sire.dino_id = b.sire_id
JOIN species s     ON s.species_id = sire.species_id
GROUP BY s.species_id, s.common_name
ORDER BY hatch_rate_pct DESC;

-- Q12 [Multi-table JOIN]: Full veterinary history of the Brachiosaurus herd
SELECT d.name AS dinosaur, v.visit_date, CONCAT(st.first_name,' ',st.last_name) AS veterinarian,
       v.diagnosis, v.severity, v.outcome, v.cost
FROM vet_record v
JOIN dinosaur d ON d.dino_id = v.dino_id
JOIN species  s ON s.species_id = d.species_id
JOIN staff   st ON st.staff_id = v.vet_id
WHERE s.common_name = 'Brachiosaurus'
ORDER BY d.name, v.visit_date;

-- Q13 [SUM + GROUP BY + HAVING]: Total medical spending per species (only species costing more than 5,000)
SELECT s.common_name, COUNT(v.record_id) AS treatments, SUM(v.cost) AS total_cost
FROM vet_record v
JOIN dinosaur d ON d.dino_id = v.dino_id
JOIN species  s ON s.species_id = d.species_id
GROUP BY s.species_id, s.common_name
HAVING SUM(v.cost) > 5000
ORDER BY total_cost DESC;

-- Q14 [Subquery - correlated]: Latest vet record of each dinosaur that is currently not healthy
SELECT d.name, d.health_status, v.visit_date, v.diagnosis, v.follow_up_date
FROM dinosaur d
JOIN vet_record v ON v.dino_id = d.dino_id
WHERE d.health_status IN ('Under Treatment','Critical')
  AND v.visit_date = (SELECT MAX(v2.visit_date) FROM vet_record v2 WHERE v2.dino_id = d.dino_id)
ORDER BY d.health_status DESC, d.name;

-- Q15 [Subquery - NOT EXISTS]: Living dinosaurs that have never been seen by a vet
SELECT d.name, s.common_name, d.birth_date
FROM dinosaur d
JOIN species s ON s.species_id = d.species_id
WHERE d.health_status <> 'Deceased'
  AND NOT EXISTS (SELECT 1 FROM vet_record v WHERE v.dino_id = d.dino_id)
ORDER BY d.name;

-- Q16 [Subquery - scalar]: Dinosaurs heavier than the average weight of all living dinosaurs
SELECT name, weight_kg
FROM dinosaur
WHERE health_status <> 'Deceased'
  AND weight_kg > (SELECT AVG(weight_kg) FROM dinosaur WHERE health_status <> 'Deceased')
ORDER BY weight_kg DESC;

-- Q17 [Subquery - IN]: Veterinarians who have treated a Critical case
SELECT staff_id, first_name, last_name
FROM staff
WHERE staff_id IN (SELECT vet_id FROM vet_record WHERE severity = 'Critical');

-- Q18 [VIEW + SUM]: Daily food requirement and cost per food item (uses view v_daily_food_requirement)
SELECT food_name,
       SUM(total_kg)            AS kg_needed_per_day,
       ROUND(SUM(total_cost),2) AS cost_per_day
FROM v_daily_food_requirement
GROUP BY food_id, food_name
ORDER BY cost_per_day DESC;

-- Q19 [JOIN + calculation]: Days of food left in stock (stock / daily need), lowest first
SELECT f.food_name, f.stock_kg, f.reorder_level_kg, SUM(r.total_kg) AS daily_need_kg,
       ROUND(f.stock_kg / SUM(r.total_kg), 1) AS days_of_stock_left,
       CASE WHEN f.stock_kg < f.reorder_level_kg THEN 'REORDER NOW' ELSE 'OK' END AS stock_status
FROM food_item f
JOIN v_daily_food_requirement r ON r.food_id = f.food_id
GROUP BY f.food_id, f.food_name, f.stock_kg, f.reorder_level_kg
ORDER BY days_of_stock_left;

-- Q20 [GROUP BY + AVG]: Staff headcount and average salary per role
SELECT role, COUNT(*) AS headcount, ROUND(AVG(salary),2) AS avg_salary,
       MIN(hire_date) AS earliest_hire
FROM staff
GROUP BY role
ORDER BY avg_salary DESC;

-- Q21 [Multi-table JOIN]: Who is responsible for which enclosure right now? (active assignments only)
SELECT e.name AS enclosure, CONCAT(st.first_name,' ',st.last_name) AS staff_member,
       st.role, a.shift, a.duty
FROM staff_assignment a
JOIN staff     st ON st.staff_id     = a.staff_id
JOIN enclosure e  ON e.enclosure_id  = a.enclosure_id
WHERE a.end_date IS NULL
  AND e.name IN ('Tyrant Valley','Raptor Ridge','Lagoon of Titans')
ORDER BY e.name, FIELD(a.shift,'Morning','Afternoon','Night');

-- Q22 [GROUP BY + SUM]: Ticket revenue per month (completed bookings only)
SELECT DATE_FORMAT(visit_date,'%Y-%m') AS month,
       COUNT(*)           AS bookings,
       SUM(num_tickets)   AS tickets_sold,
       SUM(total_amount)  AS revenue
FROM booking
WHERE status = 'Completed'
GROUP BY DATE_FORMAT(visit_date,'%Y-%m')
ORDER BY month;

-- Q23 [JOIN + GROUP BY + HAVING]: Most popular attractions (visitors per attraction, excluding cancelled / no-show)
SELECT a.name AS attraction, COUNT(*) AS reservations, SUM(ba.participants) AS total_visitors
FROM booking_attraction ba
JOIN attraction a ON a.attraction_id = ba.attraction_id
JOIN booking    b ON b.booking_id    = ba.booking_id
WHERE b.status NOT IN ('Cancelled','No Show')
GROUP BY a.attraction_id, a.name
HAVING SUM(ba.participants) >= 10
ORDER BY total_visitors DESC;

-- Q24 [JOIN + SUM + HAVING]: Top spending visitors (more than 500 spent on completed visits)
SELECT CONCAT(v.first_name,' ',v.last_name) AS visitor, v.country,
       COUNT(b.booking_id) AS visits, SUM(b.total_amount) AS total_spent
FROM visitor v
JOIN booking b ON b.visitor_id = v.visitor_id
WHERE b.status = 'Completed'
GROUP BY v.visitor_id, v.first_name, v.last_name, v.country
HAVING SUM(b.total_amount) > 500
ORDER BY total_spent DESC;

-- Q25 [LEFT JOIN + IS NULL]: Visitors who have never made a booking
SELECT v.visitor_id, CONCAT(v.first_name,' ',v.last_name) AS visitor, v.email
FROM visitor v
LEFT JOIN booking b ON b.visitor_id = v.visitor_id
WHERE b.booking_id IS NULL;

-- Q26 [GROUP BY + conditional aggregation]: Incidents by type with open/resolved counts and total injuries
SELECT incident_type,
       COUNT(*)                         AS incidents,
       SUM(status = 'Resolved')         AS resolved,
       SUM(status <> 'Resolved')        AS still_active,
       SUM(injuries)                    AS total_injuries,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, occurred_at, resolved_at))) AS avg_minutes_to_resolve
FROM incident
GROUP BY incident_type
ORDER BY incidents DESC, incident_type;

-- Q27 [UPDATE]: Restock - top up every food item below its reorder level to twice the reorder level
START TRANSACTION;
SELECT food_name, stock_kg, reorder_level_kg FROM food_item WHERE stock_kg < reorder_level_kg;   -- before
UPDATE food_item
SET    stock_kg = reorder_level_kg * 2
WHERE  stock_kg < reorder_level_kg;
SELECT food_name, stock_kg, reorder_level_kg FROM food_item WHERE food_name IN ('Live Goat','Atlantic Salmon');  -- after
ROLLBACK;

-- Q28 [UPDATE with subquery]: Give a 5% bonus raise to every veterinarian who has signed 7 or more vet records
START TRANSACTION;
SELECT staff_id, first_name, last_name, salary FROM staff WHERE role = 'Veterinarian';            -- before
UPDATE staff
SET    salary = ROUND(salary * 1.05, 2)
WHERE  role = 'Veterinarian'
  AND  staff_id IN (SELECT vet_id FROM vet_record GROUP BY vet_id HAVING COUNT(*) >= 7);
SELECT staff_id, first_name, last_name, salary FROM staff WHERE role = 'Veterinarian';            -- after
ROLLBACK;

-- Q29 [DELETE]: Remove cancelled bookings (their attraction reservations go too via ON DELETE CASCADE)
START TRANSACTION;
SELECT (SELECT COUNT(*) FROM booking WHERE status = 'Cancelled') AS cancelled_bookings_before,
       (SELECT COUNT(*) FROM booking_attraction WHERE booking_id IN (SELECT booking_id FROM booking WHERE status = 'Cancelled')) AS their_reservations_before;
DELETE FROM booking WHERE status = 'Cancelled';
SELECT (SELECT COUNT(*) FROM booking WHERE status = 'Cancelled') AS cancelled_bookings_after,
       (SELECT COUNT(*) FROM booking_attraction) AS total_reservations_after;
ROLLBACK;

-- Q30 [Window function]: Rank the dinosaurs of each species by weight (RANK() OVER PARTITION BY)
SELECT species, dinosaur, weight_kg, weight_rank
FROM (
    SELECT s.common_name AS species, d.name AS dinosaur, d.weight_kg,
           RANK() OVER (PARTITION BY s.species_id ORDER BY d.weight_kg DESC) AS weight_rank
    FROM dinosaur d
    JOIN species s ON s.species_id = d.species_id
    WHERE d.health_status <> 'Deceased'
) ranked
WHERE species IN ('Velociraptor','Tyrannosaurus','Brachiosaurus','Gallimimus')
ORDER BY species, weight_rank;
