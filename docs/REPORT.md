# Jurassic World – Dinosaur Park Management System
DBMS Project (Idea #4) · MySQL · Node.js / Express

## 1. Project description and objectives

A dinosaur theme park must keep its animals, its visitors and its staff safe. This database stores everything the park's operations team needs:

| Requirement from the brief | Where it lives |
|---|---|
| Dinosaurs and their species | `species`, `dinosaur` |
| Habitats and enclosures | `enclosure` |
| Feeding schedules and food requirements | `food_item`, `feeding_schedule`, view `v_daily_food_requirement` |
| Veterinary records and treatments | `vet_record` |
| Visitors and ticket bookings | `visitor`, `booking`, `booking_attraction` |
| Staff and their responsibilities | `staff`, `staff_assignment` |
| Breeding and offspring | `breeding_record` (+ `dinosaur.breeding_id`) |
| Attractions and visitor activities | `attraction`, `booking_attraction` |
| Incidents, escapes, emergencies | `incident`, `incident_dinosaur` |

**Objectives:** (1) a 3NF relational design with meaningful keys; (2) consistency enforced by the database itself (constraints and triggers), not only by the application; (3) answer the park's real questions in SQL — which dinosaur lives where, what was its medical history, how much food is needed today, what is the revenue, which incidents are open.

## 2. ER diagram

`docs/er_diagram.png` / `.svg` (source: `er_diagram.mmd`).

> **Note on MySQL Workbench:** the brief asks for the diagram to be made in MySQL Workbench. I could not run Workbench here, so the diagram above is generated from the same schema. To produce the Workbench version in two minutes: *File → New Model → File → Import → Reverse Engineer MySQL Create Script…* → pick `database/01_schema.sql` → *Add Diagram*. (Or *Database → Reverse Engineer* against the live database.) Then export with *File → Export → Export as PNG*.

### Relationships

| Relationship | Type | Implemented by |
|---|---|---|
| species – dinosaur | 1 : N | `dinosaur.species_id` |
| enclosure – dinosaur | 1 : N | `dinosaur.enclosure_id` |
| breeding_record – dinosaur (offspring) | 1 : N (optional) | `dinosaur.breeding_id` (NULL for animals not born in the park) |
| dinosaur – breeding_record (sire, dam) | 1 : N, twice | `breeding_record.sire_id`, `dam_id` (two FKs to the same table) |
| species – food_item | **M : N** | `feeding_schedule` |
| staff – enclosure | **M : N** | `staff_assignment` |
| dinosaur – staff (vet) | **M : N** with attributes | `vet_record` |
| booking – attraction | **M : N** | `booking_attraction` |
| incident – dinosaur | **M : N** | `incident_dinosaur` |
| visitor – booking | 1 : N | `booking.visitor_id` |
| enclosure – attraction | 1 : N (optional) | `attraction.enclosure_id` |
| enclosure – incident; staff – incident | 1 : N | `incident.enclosure_id`, `reported_by` |

There is no genuine 1 : 1 relationship in this domain; I did not invent one just to tick the box. (The closest is a hatched dinosaur ↔ its breeding record, which is N : 1 because a clutch can hatch several animals.)

## 3. Why each table exists (14 tables)

The brief suggests 8–10 tables. This design has 14 because nine core entities are needed to cover all nine requested areas, and **five of the 14 are junction tables that exist only because a many-to-many relationship cannot be stored in one column** (`feeding_schedule`, `staff_assignment`, `booking_attraction`, `incident_dinosaur`, plus `vet_record` which is also a junction with its own facts). None is padding.

| Table | Purpose / why separate |
|---|---|
| `species` | Facts about a *kind* of dinosaur (diet, danger level) stored once, not repeated for every animal. |
| `enclosure` | A habitat with its capacity, security level and status. |
| `dinosaur` | Each individual animal; links to species, enclosure and (optionally) its breeding record. |
| `breeding_record` | A breeding attempt (sire × dam, eggs, outcome). Needed because offspring have *two* parents and a clutch can have several eggs. |
| `food_item` | Food catalogue with cost and stock. |
| `feeding_schedule` | M:N species ↔ food with *time* and *quantity* – the quantity belongs to the pair, not to either side. |
| `staff` | Every employee; role decides what they may do (e.g. only a Veterinarian can sign a vet record). |
| `staff_assignment` | M:N staff ↔ enclosure with shift and duty. |
| `vet_record` | Medical history: one row per visit (many per dinosaur). |
| `visitor` | Customer details, stored once however many bookings they make. |
| `attraction` | Tours/shows/exhibits with price, minimum age, slot capacity. |
| `booking` | One ticket purchase. |
| `booking_attraction` | M:N booking ↔ attraction: which slots a booking reserved and for how many people. |
| `incident` / `incident_dinosaur` | An emergency (one row) and the animals involved (0..N rows). |

## 4. Normalization (up to 3NF)

### 4.1 Starting point (unnormalized)
Imagine the park's first spreadsheet: one wide row per vet visit.

`Visit(dino_name, species_name, scientific_name, diet, danger_level, enclosure_name, enclosure_capacity, enclosure_status, vet_name, vet_role, vet_salary, visit_date, diagnosis, cost, food_list…, parents…)`

Problems: species data repeated for every animal and every visit (**update anomaly** – change a danger level in 40 rows); an enclosure with no animals or a vet with no visit cannot be stored (**insertion anomaly**); deleting a dinosaur's only visit loses the species/enclosure facts (**deletion anomaly**); `food_list` holds several values in one cell (breaks 1NF).

### 4.2 Step by step
* **1NF** – every column is atomic; repeating groups (foods per species, attractions per booking, dinosaurs per incident) moved into their own rows/tables (`feeding_schedule`, `booking_attraction`, `incident_dinosaur`). Every table has a primary key.
* **2NF** – no partial dependency on part of a composite key. Where a key is composite (`booking_attraction(booking_id, attraction_id)`, `incident_dinosaur(incident_id, dino_id)`) the non-key columns (`slot_time`, `participants`, `involvement`) describe the *pair*, not either half. Species facts depend only on `species_id` so they sit in `species`, not in `dinosaur`.
* **3NF** – no non-key column depends on another non-key column. Example: in `dinosaur`, `enclosure_name` would depend on `enclosure_id` (a non-key), so only `enclosure_id` is stored. Same for species, vet name, visitor name, attraction price (`attraction`), etc.

### 4.3 Functional dependencies per table
(Every determinant is a candidate key ⇒ the table is in 3NF, indeed BCNF.)

| Table | Functional dependencies |
|---|---|
| species | `species_id → all columns`; `common_name → all` ; `scientific_name → all` |
| enclosure | `enclosure_id → name, type, capacity, security_level, area, status`; `name → enclosure_id` |
| dinosaur | `dino_id → name, species_id, enclosure_id, breeding_id, sex, birth_date, weight_kg, health_status`; `name → dino_id` |
| breeding_record | `breeding_id → sire_id, dam_id, mating_date, eggs_laid, eggs_hatched, hatch_date, status, notes` |
| food_item | `food_id → name, category, cost_per_kg, stock_kg, reorder_level_kg`; `food_name → food_id` |
| feeding_schedule | `schedule_id → species_id, food_id, meal_time, quantity_kg`; `(species_id, food_id, meal_time) → quantity_kg, schedule_id` |
| staff | `staff_id → all`; `email → staff_id` |
| staff_assignment | `assignment_id → all`; `(staff_id, enclosure_id, shift, duty) → start_date, end_date` |
| vet_record | `record_id → dino_id, vet_id, visit_date, diagnosis, treatment, severity, outcome, cost, follow_up_date` |
| visitor | `visitor_id → all`; `email → visitor_id` |
| attraction | `attraction_id → all`; `name → attraction_id` |
| booking | `booking_id → visitor_id, booked_on, visit_date, ticket_type, num_tickets, price_per_ticket, status`; `total_amount = num_tickets × price_per_ticket` is a *generated* column, so it can never disagree with its inputs |
| booking_attraction | `(booking_id, attraction_id) → slot_time, participants` |
| incident | `incident_id → type, severity, occurred_at, enclosure_id, reported_by, description, injuries, status, resolved_at` |
| incident_dinosaur | `(incident_id, dino_id) → involvement` |

### 4.4 Deliberate design decisions to be ready to defend in the viva
1. **`booking.price_per_ticket`** looks like it could be derived from `ticket_type`. It is not: prices change seasonally (Oct–Nov Standard = 80, Dec = 85), so the price *paid* is a fact about the booking, not about the type. Storing it keeps historical revenue correct.
2. **`dinosaur.health_status`** is *derived* from the newest `vet_record`. That is controlled redundancy: a trigger (`trg_vet_record_ai`) keeps it in step so the "who needs care" query is a cheap filter. It could be removed and computed with a join if strict normalization is preferred.
3. **`dinosaur.species_id` for park-born animals** could be inferred from the parents. It is kept so every animal has the same structure (imported animals have no parents) and a trigger checks it matches the parents.
4. **Circular foreign keys** (`dinosaur` ⇄ `breeding_record`): `breeding_record` is created first without the link, then `dinosaur.breeding_id` is added with `ALTER TABLE`; parents are inserted before offspring.
5. **Surrogate keys** (`*_id`) are used everywhere because natural keys (names) can change.

## 5. Constraints and business rules enforced by the database

* **PK / FK / UNIQUE** on all tables; FK actions: `CASCADE` for pure dependants (reservations, feeding rows, incident links), `RESTRICT` where history must be kept (you cannot delete a dinosaur that has vet records, nor an enclosure that still has animals).
* **CHECK constraints**: danger level 1–5, capacity > 0, `eggs_hatched ≤ eggs_laid`, `sire ≠ dam`, tickets 1–10, `resolved_at ≥ occurred_at`, costs ≥ 0 …
* **Generated column**: `booking.total_amount`.
* **Triggers** (rules a CHECK cannot express):
  1. `trg_dinosaur_bi / _bu` – no living dinosaur may be placed in a full or closed enclosure; offspring species must match parents.
  2. `trg_breeding_bi` – sire must be male, dam female, same species.
  3. `trg_vet_record_bi` – only a Veterinarian can sign a record; no treatment before birth.
  4. `trg_vet_record_ai` – updates `health_status` from the newest record (Recovered→Healthy, Ongoing→Under Treatment/Critical, Fatal→Deceased).
  5. `trg_booking_attraction_bi` – booking not cancelled, attraction open, slot on the visit date, participants ≤ tickets, slot capacity not exceeded.
* **Views**: `v_enclosure_occupancy`, `v_daily_food_requirement`.

## 6. Files and how to run

```
database/01_schema.sql          create database, tables, triggers, views
database/02_sample_data.sql     realistic sample data (38 dinosaurs, 13 species, 21 bookings …)
database/03_queries.sql         30 queries (SELECT, JOIN, GROUP BY/HAVING, subqueries, UPDATE, DELETE, window function)
database/04_transaction_demo.sql  commit, rollback and trigger-rejection demonstrations
docs/queries_output.md          every query and transaction with its real output
docs/run_queries.py             regenerates queries_output.md
docs/er_diagram.png|svg|mmd     ER diagram
app/                            Express + MySQL web application
```

```bash
# 1. database (MySQL 8.0.16+; also tested on MariaDB 10.11)
mysql -u root -p < database/01_schema.sql
mysql -u root -p < database/02_sample_data.sql

# 2. web app
cd app
npm install
export DB_USER=root DB_PASSWORD=your_password      # Windows PowerShell: $env:DB_PASSWORD="..."
npm start                                           # http://localhost:3000
```

## 7. Query checklist (docs/queries_output.md)

| Requirement | Queries |
|---|---|
| Basic SELECT | Q1 |
| WHERE, ORDER BY, DISTINCT | Q2, Q3, Q4 |
| COUNT / SUM / AVG / MIN / MAX | Q5, Q6, Q11, Q13, Q22 |
| GROUP BY + HAVING | Q6, Q13, Q23, Q24 |
| INNER / LEFT joins, multi-table | Q7, Q9, Q10, Q12, Q21, Q25 |
| Subqueries (scalar, IN, correlated, NOT EXISTS) | Q14, Q15, Q16, Q17 |
| Views | Q8, Q18, Q19 |
| UPDATE | Q27, Q28 |
| DELETE | Q29 |
| Window function (bonus) | Q30 |
| Transactions | T1 (commit), T2 (rollback), T3/T4 (trigger), and the app's booking and incident forms |

UPDATE/DELETE queries run inside `START TRANSACTION … ROLLBACK` so the sample data survives repeated runs; change `ROLLBACK` to `COMMIT` to keep the changes.

## 8. Application

A single-page UI (plain HTML/CSS/JS) over an Express REST API, all reading and writing MySQL: dashboard; dinosaurs (add / edit / delete / search / filter); enclosures (add / edit / delete); medical records (add, filter); feeding schedule; bookings (create as one transaction, change status, delete); incidents (report as one transaction, update status); six report pages. Database rule violations (full enclosure, non-vet signing a record, slot full…) are shown to the user as readable messages.
