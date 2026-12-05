-- =====================================================================
--  JURASSIC PARK MANAGEMENT SYSTEM  -  DBMS Project (Idea #4)
--  File 1 of 4 : Database creation script (schema, constraints,
--                triggers, views)
--  Target      : MySQL 8.0.16+ (also runs on MariaDB 10.5+)
--  Run with    : mysql -u root -p < 01_schema.sql
-- =====================================================================

DROP DATABASE IF EXISTS jurassic_park;
CREATE DATABASE jurassic_park
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE jurassic_park;

-- ---------------------------------------------------------------------
-- 1. SPECIES  -  one row per kind of dinosaur.
--    Holds facts that are true of the *species*, not of an individual
--    animal (diet, danger level, ...) so they are stored only once.
-- ---------------------------------------------------------------------
CREATE TABLE species (
    species_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    common_name         VARCHAR(60)  NOT NULL,
    scientific_name     VARCHAR(100) NOT NULL,
    diet_type           ENUM('Carnivore','Herbivore','Omnivore','Piscivore') NOT NULL,
    period              ENUM('Triassic','Jurassic','Cretaceous') NOT NULL,
    danger_level        TINYINT UNSIGNED NOT NULL,
    avg_adult_weight_kg DECIMAL(9,2) NOT NULL,
    avg_lifespan_years  SMALLINT UNSIGNED NOT NULL,
    CONSTRAINT uq_species_common  UNIQUE (common_name),
    CONSTRAINT uq_species_sci     UNIQUE (scientific_name),
    CONSTRAINT ck_species_danger  CHECK (danger_level BETWEEN 1 AND 5),
    CONSTRAINT ck_species_weight  CHECK (avg_adult_weight_kg > 0),
    CONSTRAINT ck_species_life    CHECK (avg_lifespan_years > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. ENCLOSURE  -  habitats / paddocks / aviaries / medical areas.
-- ---------------------------------------------------------------------
CREATE TABLE enclosure (
    enclosure_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(80) NOT NULL,
    enclosure_type ENUM('Paddock','Aviary','Aquatic','Nursery','Quarantine','Medical Bay') NOT NULL,
    capacity       SMALLINT UNSIGNED NOT NULL,
    security_level TINYINT UNSIGNED NOT NULL,
    area_hectares  DECIMAL(7,2) NOT NULL,
    status         ENUM('Operational','Under Maintenance','Closed') NOT NULL DEFAULT 'Operational',
    CONSTRAINT uq_enclosure_name  UNIQUE (name),
    CONSTRAINT ck_encl_capacity   CHECK (capacity > 0),
    CONSTRAINT ck_encl_security   CHECK (security_level BETWEEN 1 AND 5),
    CONSTRAINT ck_encl_area       CHECK (area_hectares > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. DINOSAUR  -  every individual animal in the park.
--    species (N:1), enclosure (N:1), breeding_record (N:1, optional:
--    only animals born in the park have a breeding record).
--    The breeding_id foreign key is added after breeding_record is
--    created (the two tables reference each other).
-- ---------------------------------------------------------------------
CREATE TABLE dinosaur (
    dino_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(50) NOT NULL,
    species_id    INT UNSIGNED NOT NULL,
    enclosure_id  INT UNSIGNED NOT NULL,
    breeding_id   INT UNSIGNED NULL,
    sex           ENUM('Male','Female','Unknown') NOT NULL,
    birth_date    DATE NOT NULL,
    weight_kg     DECIMAL(9,2) NOT NULL,
    health_status ENUM('Healthy','Under Treatment','Critical','Deceased') NOT NULL DEFAULT 'Healthy',
    CONSTRAINT uq_dino_name    UNIQUE (name),
    CONSTRAINT ck_dino_weight  CHECK (weight_kg > 0),
    CONSTRAINT fk_dino_species FOREIGN KEY (species_id)
        REFERENCES species(species_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_dino_encl    FOREIGN KEY (enclosure_id)
        REFERENCES enclosure(enclosure_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_dino_health (health_status)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. BREEDING_RECORD  -  one row per breeding attempt (sire x dam).
--    Offspring point back to this row through dinosaur.breeding_id, so
--    "who are the parents of X" and "who are the children of Y" are
--    both a simple join.
-- ---------------------------------------------------------------------
CREATE TABLE breeding_record (
    breeding_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sire_id       INT UNSIGNED NOT NULL,
    dam_id        INT UNSIGNED NOT NULL,
    mating_date   DATE NOT NULL,
    eggs_laid     TINYINT UNSIGNED NOT NULL DEFAULT 0,
    eggs_hatched  TINYINT UNSIGNED NOT NULL DEFAULT 0,
    hatch_date    DATE NULL,
    status        ENUM('Incubating','Hatched','Failed') NOT NULL DEFAULT 'Incubating',
    notes         VARCHAR(255) NULL,
    -- (RESTRICT, not CASCADE: MySQL forbids a CHECK on a column that has
    --  a CASCADE action, and ck_breed_parents below uses both columns)
    CONSTRAINT fk_breed_sire FOREIGN KEY (sire_id) REFERENCES dinosaur(dino_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT fk_breed_dam  FOREIGN KEY (dam_id)  REFERENCES dinosaur(dino_id)
        ON UPDATE RESTRICT ON DELETE RESTRICT,
    CONSTRAINT ck_breed_parents CHECK (sire_id <> dam_id),
    CONSTRAINT ck_breed_eggs    CHECK (eggs_hatched <= eggs_laid),
    CONSTRAINT ck_breed_hatch   CHECK (hatch_date IS NULL OR hatch_date >= mating_date)
) ENGINE=InnoDB;

ALTER TABLE dinosaur
    ADD CONSTRAINT fk_dino_breeding FOREIGN KEY (breeding_id)
        REFERENCES breeding_record(breeding_id) ON UPDATE CASCADE ON DELETE SET NULL;

-- ---------------------------------------------------------------------
-- 5. FOOD_ITEM  -  the food catalogue and current stock level.
-- ---------------------------------------------------------------------
CREATE TABLE food_item (
    food_id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    food_name        VARCHAR(60) NOT NULL,
    food_category    ENUM('Meat','Fish','Vegetation','Fruit','Live Prey','Supplement') NOT NULL,
    cost_per_kg      DECIMAL(8,2) NOT NULL,
    stock_kg         DECIMAL(10,2) NOT NULL DEFAULT 0,
    reorder_level_kg DECIMAL(10,2) NOT NULL DEFAULT 0,
    CONSTRAINT uq_food_name   UNIQUE (food_name),
    CONSTRAINT ck_food_cost   CHECK (cost_per_kg >= 0),
    CONSTRAINT ck_food_stock  CHECK (stock_kg >= 0),
    CONSTRAINT ck_food_reord  CHECK (reorder_level_kg >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. FEEDING_SCHEDULE  -  resolves the M:N between SPECIES and FOOD_ITEM.
--    Each row = "every dinosaur of this species gets X kg of this food
--    at this time of day".
-- ---------------------------------------------------------------------
CREATE TABLE feeding_schedule (
    schedule_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    species_id  INT UNSIGNED NOT NULL,
    food_id     INT UNSIGNED NOT NULL,
    meal_time   TIME NOT NULL,
    quantity_kg DECIMAL(7,2) NOT NULL,
    CONSTRAINT uq_feed_slot UNIQUE (species_id, food_id, meal_time),
    CONSTRAINT ck_feed_qty  CHECK (quantity_kg > 0),
    CONSTRAINT fk_feed_species FOREIGN KEY (species_id) REFERENCES species(species_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_feed_food    FOREIGN KEY (food_id)    REFERENCES food_item(food_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. STAFF  -  all employees (vets, keepers, security, guides, ...).
-- ---------------------------------------------------------------------
CREATE TABLE staff (
    staff_id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name         VARCHAR(40) NOT NULL,
    last_name          VARCHAR(40) NOT NULL,
    role               ENUM('Park Manager','Veterinarian','Dino Keeper','Security Officer',
                            'Park Ranger','Tour Guide','Paleontologist','Engineer') NOT NULL,
    hire_date          DATE NOT NULL,
    salary             DECIMAL(10,2) NOT NULL,
    email              VARCHAR(100) NOT NULL,
    phone              VARCHAR(20) NULL,
    security_clearance TINYINT UNSIGNED NOT NULL DEFAULT 1,
    CONSTRAINT uq_staff_email  UNIQUE (email),
    CONSTRAINT ck_staff_salary CHECK (salary > 0),
    CONSTRAINT ck_staff_clear  CHECK (security_clearance BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. STAFF_ASSIGNMENT  -  resolves the M:N between STAFF and ENCLOSURE.
--    A staff member can cover many enclosures (and different shifts /
--    duties); an enclosure is covered by many staff.
-- ---------------------------------------------------------------------
CREATE TABLE staff_assignment (
    assignment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    staff_id      INT UNSIGNED NOT NULL,
    enclosure_id  INT UNSIGNED NOT NULL,
    shift         ENUM('Morning','Afternoon','Night') NOT NULL,
    duty          ENUM('Feeding','Monitoring','Security Patrol','Maintenance','Medical Care') NOT NULL,
    start_date    DATE NOT NULL,
    end_date      DATE NULL,
    CONSTRAINT uq_assign UNIQUE (staff_id, enclosure_id, shift, duty),
    CONSTRAINT ck_assign_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT fk_assign_staff FOREIGN KEY (staff_id)     REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_assign_encl  FOREIGN KEY (enclosure_id) REFERENCES enclosure(enclosure_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 9. VET_RECORD  -  complete medical history: dinosaur x veterinarian.
-- ---------------------------------------------------------------------
CREATE TABLE vet_record (
    record_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dino_id        INT UNSIGNED NOT NULL,
    vet_id         INT UNSIGNED NOT NULL,
    visit_date     DATE NOT NULL,
    diagnosis      VARCHAR(200) NOT NULL,
    treatment      VARCHAR(300) NOT NULL,
    severity       ENUM('Routine','Minor','Serious','Critical') NOT NULL,
    outcome        ENUM('Recovered','Ongoing','Fatal') NOT NULL,
    cost           DECIMAL(10,2) NOT NULL DEFAULT 0,
    follow_up_date DATE NULL,
    CONSTRAINT ck_vet_cost CHECK (cost >= 0),
    CONSTRAINT ck_vet_followup CHECK (follow_up_date IS NULL OR follow_up_date >= visit_date),
    CONSTRAINT fk_vet_dino  FOREIGN KEY (dino_id) REFERENCES dinosaur(dino_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_vet_staff FOREIGN KEY (vet_id)  REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_vet_date (visit_date)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 10. VISITOR  -  people who book tickets.
-- ---------------------------------------------------------------------
CREATE TABLE visitor (
    visitor_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(40) NOT NULL,
    last_name     VARCHAR(40) NOT NULL,
    email         VARCHAR(100) NOT NULL,
    phone         VARCHAR(20) NULL,
    country       VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    CONSTRAINT uq_visitor_email UNIQUE (email)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 11. ATTRACTION  -  rides, shows, tours and exhibits. Most are
--     located at an enclosure (optional FK; the museum is not).
-- ---------------------------------------------------------------------
CREATE TABLE attraction (
    attraction_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name             VARCHAR(80) NOT NULL,
    description      VARCHAR(255) NULL,
    enclosure_id     INT UNSIGNED NULL,
    price            DECIMAL(8,2) NOT NULL,
    min_age          TINYINT UNSIGNED NOT NULL DEFAULT 0,
    slot_capacity    SMALLINT UNSIGNED NOT NULL,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    status           ENUM('Open','Closed','Maintenance') NOT NULL DEFAULT 'Open',
    CONSTRAINT uq_attraction_name UNIQUE (name),
    CONSTRAINT ck_attr_price CHECK (price >= 0),
    CONSTRAINT ck_attr_cap   CHECK (slot_capacity > 0),
    CONSTRAINT fk_attr_encl FOREIGN KEY (enclosure_id) REFERENCES enclosure(enclosure_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 12. BOOKING  -  one ticket purchase by one visitor for one visit date.
--     price_per_ticket is the price actually charged (prices change
--     seasonally, so it must be remembered per booking).
--     total_amount is a GENERATED column -> never stored inconsistently.
-- ---------------------------------------------------------------------
CREATE TABLE booking (
    booking_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    visitor_id       INT UNSIGNED NOT NULL,
    booked_on        DATE NOT NULL,
    visit_date       DATE NOT NULL,
    ticket_type      ENUM('Standard','Premium','VIP','Child','Senior') NOT NULL,
    num_tickets      TINYINT UNSIGNED NOT NULL,
    price_per_ticket DECIMAL(8,2) NOT NULL,
    total_amount     DECIMAL(10,2) GENERATED ALWAYS AS (num_tickets * price_per_ticket) STORED,
    status           ENUM('Confirmed','Completed','Cancelled','No Show') NOT NULL DEFAULT 'Confirmed',
    CONSTRAINT ck_book_tickets CHECK (num_tickets BETWEEN 1 AND 10),
    CONSTRAINT ck_book_price   CHECK (price_per_ticket >= 0),
    CONSTRAINT ck_book_dates   CHECK (visit_date >= booked_on),
    CONSTRAINT fk_book_visitor FOREIGN KEY (visitor_id) REFERENCES visitor(visitor_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_book_visit (visit_date)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 13. BOOKING_ATTRACTION  -  resolves the M:N between BOOKING and
--     ATTRACTION: which attraction slots a booking has reserved.
-- ---------------------------------------------------------------------
CREATE TABLE booking_attraction (
    booking_id    INT UNSIGNED NOT NULL,
    attraction_id INT UNSIGNED NOT NULL,
    slot_time     DATETIME NOT NULL,
    participants  TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (booking_id, attraction_id),
    CONSTRAINT ck_ba_participants CHECK (participants > 0),
    CONSTRAINT fk_ba_booking    FOREIGN KEY (booking_id)    REFERENCES booking(booking_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_ba_attraction FOREIGN KEY (attraction_id) REFERENCES attraction(attraction_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_ba_slot (attraction_id, slot_time)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 14. INCIDENT  -  security incidents, escapes and emergencies.
--     INCIDENT_DINOSAUR is the M:N link: one incident can involve
--     several dinosaurs and a dinosaur can be involved in many incidents.
-- ---------------------------------------------------------------------
CREATE TABLE incident (
    incident_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    incident_type ENUM('Dinosaur Escape','Enclosure Breach','Visitor Injury','Staff Injury',
                       'Power Failure','Fire','Medical Emergency','Equipment Failure') NOT NULL,
    severity      ENUM('Low','Medium','High','Critical') NOT NULL,
    occurred_at   DATETIME NOT NULL,
    enclosure_id  INT UNSIGNED NOT NULL,
    reported_by   INT UNSIGNED NOT NULL,
    description   VARCHAR(400) NOT NULL,
    injuries      SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    status        ENUM('Open','Contained','Resolved') NOT NULL DEFAULT 'Open',
    resolved_at   DATETIME NULL,
    CONSTRAINT ck_inc_resolved CHECK (resolved_at IS NULL OR resolved_at >= occurred_at),
    CONSTRAINT fk_inc_encl  FOREIGN KEY (enclosure_id) REFERENCES enclosure(enclosure_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_inc_staff FOREIGN KEY (reported_by)  REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_inc_time (occurred_at)
) ENGINE=InnoDB;

CREATE TABLE incident_dinosaur (
    incident_id INT UNSIGNED NOT NULL,
    dino_id     INT UNSIGNED NOT NULL,
    involvement ENUM('Escaped','Aggressor','Injured','Sedated') NOT NULL,
    PRIMARY KEY (incident_id, dino_id),
    CONSTRAINT fk_id_incident FOREIGN KEY (incident_id) REFERENCES incident(incident_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_id_dino     FOREIGN KEY (dino_id)     REFERENCES dinosaur(dino_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;


-- =====================================================================
--  TRIGGERS  -  business rules that a CHECK constraint cannot express
-- =====================================================================
DELIMITER $$

-- Rule 1: a living dinosaur may only be placed in an open enclosure that
--         still has room; offspring must be the same species as the parents.
CREATE TRIGGER trg_dinosaur_bi BEFORE INSERT ON dinosaur
FOR EACH ROW
BEGIN
    DECLARE v_cap INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_count INT;
    DECLARE v_parent_species INT;

    IF NEW.health_status <> 'Deceased' THEN
        SELECT capacity, status INTO v_cap, v_status
          FROM enclosure WHERE enclosure_id = NEW.enclosure_id;
        SELECT COUNT(*) INTO v_count
          FROM dinosaur
         WHERE enclosure_id = NEW.enclosure_id AND health_status <> 'Deceased';
        IF v_status = 'Closed' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot house a dinosaur in a closed enclosure';
        END IF;
        IF v_count >= v_cap THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Enclosure is at full capacity';
        END IF;
    END IF;

    IF NEW.breeding_id IS NOT NULL THEN
        SELECT d.species_id INTO v_parent_species
          FROM breeding_record b JOIN dinosaur d ON d.dino_id = b.sire_id
         WHERE b.breeding_id = NEW.breeding_id;
        IF v_parent_species <> NEW.species_id THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Offspring species must match its parents';
        END IF;
    END IF;
END$$

-- Rule 1 (continued): the same check when a dinosaur is MOVED to another
--                     enclosure (or revived from Deceased).
CREATE TRIGGER trg_dinosaur_bu BEFORE UPDATE ON dinosaur
FOR EACH ROW
BEGIN
    DECLARE v_cap INT;
    DECLARE v_status VARCHAR(20);
    DECLARE v_count INT;

    IF NEW.health_status <> 'Deceased'
       AND (NEW.enclosure_id <> OLD.enclosure_id OR OLD.health_status = 'Deceased') THEN
        SELECT capacity, status INTO v_cap, v_status
          FROM enclosure WHERE enclosure_id = NEW.enclosure_id;
        SELECT COUNT(*) INTO v_count
          FROM dinosaur
         WHERE enclosure_id = NEW.enclosure_id
           AND health_status <> 'Deceased'
           AND dino_id <> NEW.dino_id;
        IF v_status = 'Closed' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot house a dinosaur in a closed enclosure';
        END IF;
        IF v_count >= v_cap THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Enclosure is at full capacity';
        END IF;
    END IF;
END$$

-- Rule 2: a breeding pair must be one male + one female of the same species.
CREATE TRIGGER trg_breeding_bi BEFORE INSERT ON breeding_record
FOR EACH ROW
BEGIN
    DECLARE v_sire_sex VARCHAR(10);
    DECLARE v_dam_sex  VARCHAR(10);
    DECLARE v_sire_sp  INT;
    DECLARE v_dam_sp   INT;

    SELECT sex, species_id INTO v_sire_sex, v_sire_sp FROM dinosaur WHERE dino_id = NEW.sire_id;
    SELECT sex, species_id INTO v_dam_sex,  v_dam_sp  FROM dinosaur WHERE dino_id = NEW.dam_id;

    IF v_sire_sex <> 'Male' OR v_dam_sex <> 'Female' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Breeding needs a male sire and a female dam';
    END IF;
    IF v_sire_sp <> v_dam_sp THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sire and dam must be the same species';
    END IF;
END$$

-- Rule 3: only a staff member whose role is Veterinarian may sign a
--         vet record, and a treatment cannot pre-date the dinosaur's birth.
CREATE TRIGGER trg_vet_record_bi BEFORE INSERT ON vet_record
FOR EACH ROW
BEGIN
    DECLARE v_role  VARCHAR(30);
    DECLARE v_birth DATE;

    SELECT role INTO v_role FROM staff WHERE staff_id = NEW.vet_id;
    IF v_role <> 'Veterinarian' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a Veterinarian can create a vet record';
    END IF;

    SELECT birth_date INTO v_birth FROM dinosaur WHERE dino_id = NEW.dino_id;
    IF NEW.visit_date < v_birth THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Vet visit cannot be before the dinosaur was born';
    END IF;
END$$

-- Rule 4: keep dinosaur.health_status in step with the newest vet record.
CREATE TRIGGER trg_vet_record_ai AFTER INSERT ON vet_record
FOR EACH ROW
BEGIN
    DECLARE v_prev_latest DATE;

    SELECT MAX(visit_date) INTO v_prev_latest
      FROM vet_record WHERE dino_id = NEW.dino_id AND record_id <> NEW.record_id;

    IF v_prev_latest IS NULL OR NEW.visit_date >= v_prev_latest THEN
        UPDATE dinosaur
           SET health_status = CASE
                   WHEN NEW.outcome = 'Fatal'     THEN 'Deceased'
                   WHEN NEW.outcome = 'Recovered' THEN 'Healthy'
                   WHEN NEW.severity = 'Critical' THEN 'Critical'
                   ELSE 'Under Treatment'
               END
         WHERE dino_id = NEW.dino_id AND health_status <> 'Deceased';
    END IF;
END$$

-- Rule 5: attraction reservations must respect booking status, the visit
--         date, the number of tickets, and the slot capacity.
CREATE TRIGGER trg_booking_attraction_bi BEFORE INSERT ON booking_attraction
FOR EACH ROW
BEGIN
    DECLARE v_status  VARCHAR(20);
    DECLARE v_visit   DATE;
    DECLARE v_tickets INT;
    DECLARE v_attr_status VARCHAR(20);
    DECLARE v_capacity INT;
    DECLARE v_booked   INT;

    SELECT status, visit_date, num_tickets INTO v_status, v_visit, v_tickets
      FROM booking WHERE booking_id = NEW.booking_id;
    SELECT status, slot_capacity INTO v_attr_status, v_capacity
      FROM attraction WHERE attraction_id = NEW.attraction_id;

    IF v_status IN ('Cancelled','No Show') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot reserve attractions on a cancelled booking';
    END IF;
    IF v_attr_status <> 'Open' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This attraction is not open for reservations';
    END IF;
    IF DATE(NEW.slot_time) <> v_visit THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Slot must be on the booking visit date';
    END IF;
    IF NEW.participants > v_tickets THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Participants exceed the number of tickets booked';
    END IF;

    SELECT COALESCE(SUM(ba.participants), 0) INTO v_booked
      FROM booking_attraction ba
      JOIN booking b ON b.booking_id = ba.booking_id
     WHERE ba.attraction_id = NEW.attraction_id
       AND ba.slot_time     = NEW.slot_time
       AND b.status NOT IN ('Cancelled','No Show');
    IF v_booked + NEW.participants > v_capacity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attraction slot is full';
    END IF;
END$$

DELIMITER ;


-- =====================================================================
--  VIEWS  -  reusable reports
-- =====================================================================

-- Current occupancy of every enclosure (deceased animals do not count).
CREATE VIEW v_enclosure_occupancy AS
SELECT e.enclosure_id,
       e.name,
       e.enclosure_type,
       e.status,
       e.capacity,
       COUNT(d.dino_id)                 AS current_dinosaurs,
       e.capacity - COUNT(d.dino_id)    AS free_slots,
       ROUND(100 * COUNT(d.dino_id) / e.capacity, 1) AS occupancy_pct
FROM enclosure e
LEFT JOIN dinosaur d
       ON d.enclosure_id = e.enclosure_id AND d.health_status <> 'Deceased'
GROUP BY e.enclosure_id, e.name, e.enclosure_type, e.status, e.capacity;

-- Daily food requirement: (kg per dinosaur per meal) x (living dinosaurs
-- of that species), for every scheduled meal.
CREATE VIEW v_daily_food_requirement AS
SELECT s.species_id,
       s.common_name,
       f.food_id,
       f.food_name,
       fs.meal_time,
       fs.quantity_kg                                   AS kg_per_dinosaur,
       COUNT(d.dino_id)                                 AS dinosaurs_fed,
       fs.quantity_kg * COUNT(d.dino_id)                AS total_kg,
       fs.quantity_kg * COUNT(d.dino_id) * f.cost_per_kg AS total_cost
FROM feeding_schedule fs
JOIN species   s ON s.species_id = fs.species_id
JOIN food_item f ON f.food_id    = fs.food_id
LEFT JOIN dinosaur d
       ON d.species_id = s.species_id AND d.health_status <> 'Deceased'
GROUP BY s.species_id, s.common_name, f.food_id, f.food_name,
         fs.meal_time, fs.quantity_kg, f.cost_per_kg;
