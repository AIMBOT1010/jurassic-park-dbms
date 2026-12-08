-- =====================================================================
--  JURASSIC PARK MANAGEMENT SYSTEM  -  File 2 of 4 : Sample data
--  Run after 01_schema.sql :  mysql -u root -p jurassic_park < 02_sample_data.sql
--  (Insert order respects foreign keys and the business-rule triggers.)
-- =====================================================================
USE jurassic_park;

-- ---------------------------------------------------------------- species
INSERT INTO species (species_id, common_name, scientific_name, diet_type, period, danger_level, avg_adult_weight_kg, avg_lifespan_years) VALUES
(1,  'Tyrannosaurus',   'Tyrannosaurus rex',          'Carnivore', 'Cretaceous', 5,  8000.00, 28),
(2,  'Velociraptor',    'Velociraptor mongoliensis',  'Carnivore', 'Cretaceous', 4,    20.00, 15),
(3,  'Triceratops',     'Triceratops horridus',       'Herbivore', 'Cretaceous', 3,  6000.00, 35),
(4,  'Brachiosaurus',   'Brachiosaurus altithorax',   'Herbivore', 'Jurassic',   2, 35000.00, 60),
(5,  'Stegosaurus',     'Stegosaurus stenops',        'Herbivore', 'Jurassic',   2,  5000.00, 50),
(6,  'Spinosaurus',     'Spinosaurus aegyptiacus',    'Piscivore', 'Cretaceous', 5,  7400.00, 30),
(7,  'Pteranodon',      'Pteranodon longiceps',       'Piscivore', 'Cretaceous', 2,    25.00, 20),
(8,  'Mosasaurus',      'Mosasaurus hoffmannii',      'Carnivore', 'Cretaceous', 5, 15000.00, 40),
(9,  'Parasaurolophus', 'Parasaurolophus walkeri',    'Herbivore', 'Cretaceous', 1,  2500.00, 30),
(10, 'Ankylosaurus',    'Ankylosaurus magniventris',  'Herbivore', 'Cretaceous', 2,  6000.00, 35),
(11, 'Dilophosaurus',   'Dilophosaurus wetherilli',   'Carnivore', 'Jurassic',   3,   400.00, 20),
(12, 'Gallimimus',      'Gallimimus bullatus',        'Omnivore',  'Cretaceous', 1,   450.00, 15),
(13, 'Allosaurus',      'Allosaurus fragilis',        'Carnivore', 'Jurassic',   4,  2300.00, 28);

-- -------------------------------------------------------------- enclosure
INSERT INTO enclosure (enclosure_id, name, enclosure_type, capacity, security_level, area_hectares, status) VALUES
(1,  'Tyrant Valley',        'Paddock',     2,  5, 12.50, 'Operational'),
(2,  'Raptor Ridge',         'Paddock',     8,  5,  4.00, 'Operational'),
(3,  'Gentle Giants Plain',  'Paddock',    10,  2, 40.00, 'Operational'),
(4,  'Horned Hollow',        'Paddock',     6,  3, 15.00, 'Operational'),
(5,  'Skyward Aviary',       'Aviary',     12,  3,  2.00, 'Operational'),
(6,  'Lagoon of Titans',     'Aquatic',     3,  5,  6.00, 'Operational'),
(7,  'Delta Marsh',          'Aquatic',     2,  5,  8.00, 'Operational'),
(8,  'Predator Pass',        'Paddock',     3,  4,  9.00, 'Operational'),
(9,  'Spitter''s Grove',     'Paddock',     5,  3,  3.00, 'Operational'),
(10, 'Meadow Run',           'Paddock',    12,  2, 25.00, 'Operational'),
(11, 'Hatchery Nursery',     'Nursery',    15,  4,  0.50, 'Operational'),
(12, 'Quarantine Wing',      'Quarantine',  4,  4,  0.30, 'Operational'),
(13, 'Medical Bay',          'Medical Bay', 2,  4,  0.20, 'Operational'),
(14, 'Old Fossil Pen',       'Paddock',     4,  3,  2.50, 'Closed');

-- ------------------------------------------------------------------ staff
INSERT INTO staff (staff_id, first_name, last_name, role, hire_date, salary, email, phone, security_clearance) VALUES
(1,  'Eleanor', 'Whitfield', 'Park Manager',     '2015-01-12', 145000.00, 'eleanor.whitfield@jurassicpark.example', '+1-555-0101', 5),
(2,  'Marcus',  'Chen',      'Veterinarian',     '2016-03-07',  98000.00, 'marcus.chen@jurassicpark.example',      '+1-555-0102', 4),
(3,  'Priya',   'Nair',      'Veterinarian',     '2018-08-20',  94000.00, 'priya.nair@jurassicpark.example',       '+1-555-0103', 4),
(4,  'Samuel',  'Okafor',    'Veterinarian',     '2021-02-15',  88000.00, 'samuel.okafor@jurassicpark.example',    '+1-555-0104', 3),
(5,  'Rafael',  'Mendoza',   'Dino Keeper',      '2017-05-01',  62000.00, 'rafael.mendoza@jurassicpark.example',   '+1-555-0105', 4),
(6,  'Hannah',  'Brooks',    'Dino Keeper',      '2019-09-09',  58000.00, 'hannah.brooks@jurassicpark.example',    '+1-555-0106', 3),
(7,  'Kenji',   'Tanaka',    'Dino Keeper',      '2020-06-22',  57000.00, 'kenji.tanaka@jurassicpark.example',     '+1-555-0107', 3),
(8,  'Aisha',   'Rahman',    'Dino Keeper',      '2022-01-17',  54000.00, 'aisha.rahman@jurassicpark.example',     '+1-555-0108', 3),
(9,  'Viktor',  'Petrov',    'Security Officer', '2016-11-03',  67000.00, 'viktor.petrov@jurassicpark.example',    '+1-555-0109', 4),
(10, 'Laura',   'Jimenez',   'Security Officer', '2018-04-30',  64000.00, 'laura.jimenez@jurassicpark.example',    '+1-555-0110', 4),
(11, 'Tom',     'Gallagher', 'Park Ranger',      '2019-07-15',  56000.00, 'tom.gallagher@jurassicpark.example',    '+1-555-0111', 2),
(12, 'Sofia',   'Rossi',     'Tour Guide',       '2021-03-01',  45000.00, 'sofia.rossi@jurassicpark.example',      '+1-555-0112', 2),
(13, 'Arjun',   'Mehta',     'Tour Guide',       '2022-05-16',  44000.00, 'arjun.mehta@jurassicpark.example',      '+1-555-0113', 2),
(14, 'Grace',   'Holloway',  'Paleontologist',   '2017-10-02',  91000.00, 'grace.holloway@jurassicpark.example',   '+1-555-0114', 4),
(15, 'Ben',     'Carter',    'Engineer',         '2018-01-22',  72000.00, 'ben.carter@jurassicpark.example',       '+1-555-0115', 3);

-- ------------------------------------------------------ dinosaurs (adults)
-- (animals born in the park are inserted after the breeding records)
INSERT INTO dinosaur (dino_id, name, species_id, enclosure_id, breeding_id, sex, birth_date, weight_kg, health_status) VALUES
(1,  'Titan',      1,  1, NULL, 'Male',   '2011-04-12',  7600.00, 'Healthy'),
(2,  'Empress',    1,  1, NULL, 'Female', '2012-06-03',  8200.00, 'Healthy'),
(5,  'Slash',      2,  2, NULL, 'Male',   '2019-03-14',    22.50, 'Healthy'),
(6,  'Dart',       2,  2, NULL, 'Female', '2019-03-14',    19.80, 'Healthy'),
(7,  'Talon',      2,  2, NULL, 'Male',   '2020-05-02',    21.00, 'Healthy'),
(8,  'Shade',      2,  2, NULL, 'Female', '2020-05-02',    18.90, 'Healthy'),
(9,  'Flick',      2,  2, NULL, 'Female', '2021-09-18',    17.60, 'Healthy'),
(13, 'Bulwark',    3,  4, NULL, 'Male',   '2014-05-20',  5900.00, 'Healthy'),
(14, 'Rhea',       3,  4, NULL, 'Female', '2015-07-11',  5400.00, 'Healthy'),
(15, 'Colossus',   4,  3, NULL, 'Male',   '2008-02-02', 38000.00, 'Under Treatment'),
(16, 'Willow',     4,  3, NULL, 'Female', '2009-09-09', 34000.00, 'Healthy'),
(17, 'Moss',       4,  3, NULL, 'Female', '2013-03-30', 31000.00, 'Healthy'),
(18, 'Plates',     5,  4, NULL, 'Male',   '2016-08-08',  4800.00, 'Healthy'),
(19, 'Fern',       5,  4, NULL, 'Female', '2017-01-25',  4300.00, 'Healthy'),
(20, 'Sobek',      6,  7, NULL, 'Male',   '2015-11-11',  7200.00, 'Healthy'),
(21, 'Zephyr',     7,  5, NULL, 'Male',   '2020-04-04',    24.00, 'Healthy'),
(22, 'Gale',       7,  5, NULL, 'Female', '2020-04-04',    22.50, 'Healthy'),
(23, 'Breeze',     7,  5, NULL, 'Female', '2021-06-15',    21.80, 'Healthy'),
(24, 'Gust',       7, 12, NULL, 'Male',   '2022-02-20',    23.10, 'Under Treatment'),
(25, 'Leviathan',  8,  6, NULL, 'Female', '2010-12-01', 14500.00, 'Healthy'),
(26, 'Horn',       9, 10, NULL, 'Male',   '2018-05-05',  2300.00, 'Healthy'),
(27, 'Echo',       9, 10, NULL, 'Female', '2018-06-14',  2150.00, 'Healthy'),
(28, 'Chorus',     9, 10, NULL, 'Female', '2019-02-27',  2100.00, 'Healthy'),
(29, 'Tank',      10,  4, NULL, 'Male',   '2017-10-10',  5800.00, 'Healthy'),
(30, 'Venom',     11,  9, NULL, 'Male',   '2021-03-03',   390.00, 'Healthy'),
(31, 'Frill',     11, 13, NULL, 'Female', '2021-03-03',   360.00, 'Under Treatment'),
(32, 'Dash',      12, 10, NULL, 'Male',   '2022-07-19',   430.00, 'Healthy'),
(33, 'Sprint',    12, 10, NULL, 'Female', '2022-07-19',   405.00, 'Healthy'),
(34, 'Glide',     12, 10, NULL, 'Male',   '2023-04-08',   415.00, 'Healthy'),
(35, 'Reaper',    13,  8, NULL, 'Male',   '2016-06-06',  2250.00, 'Healthy'),
(36, 'Fang',      13,  8, NULL, 'Female', '2017-09-21',  2100.00, 'Healthy'),
(37, 'Spike',      5,  4, NULL, 'Male',   '2010-01-18',  4600.00, 'Deceased');

-- -------------------------------------------------------- breeding_record
INSERT INTO breeding_record (breeding_id, sire_id, dam_id, mating_date, eggs_laid, eggs_hatched, hatch_date, status, notes) VALUES
(1, 1,  2,  '2025-02-10', 3, 2, '2025-06-20', 'Hatched',    'First successful T-rex hatch in the park; one egg infertile.'),
(2, 5,  6,  '2025-08-05', 4, 3, '2025-10-14', 'Hatched',    'Raptor clutch incubated at 37.5C; three chicks survived.'),
(3, 13, 14, '2024-04-02', 2, 1, '2024-09-10', 'Hatched',    'Triceratops calf hatched after a 160-day incubation.'),
(4, 15, 16, '2025-05-15', 1, 0, NULL,         'Failed',     'Egg failed to develop; brachiosaurus breeding paused.'),
(5, 21, 22, '2026-03-01', 2, 0, NULL,         'Incubating', 'Two Pteranodon eggs in the nursery incubators.');

-- ------------------------------------------- dinosaurs (born in the park)
INSERT INTO dinosaur (dino_id, name, species_id, enclosure_id, breeding_id, sex, birth_date, weight_kg, health_status) VALUES
(3,  'Ember',  1, 11, 1, 'Female', '2025-06-20', 420.00, 'Healthy'),
(4,  'Cinder', 1, 11, 1, 'Male',   '2025-06-21', 465.00, 'Healthy'),
(10, 'Sprout', 2, 11, 2, 'Male',   '2025-10-14',   8.50, 'Healthy'),
(11, 'Pip',    2, 11, 2, 'Female', '2025-10-14',   7.90, 'Healthy'),
(12, 'Zip',    2, 11, 2, 'Male',   '2025-10-15',   8.10, 'Critical'),
(38, 'Nub',    3,  4, 3, 'Female', '2024-09-10', 900.00, 'Healthy');

-- ------------------------------------------------------------- food_item
INSERT INTO food_item (food_id, food_name, food_category, cost_per_kg, stock_kg, reorder_level_kg) VALUES
(1,  'Beef Carcass',        'Meat',       6.50,  5200.00, 1500.00),
(2,  'Live Goat',           'Live Prey',  9.00,   180.00,  250.00),
(3,  'Atlantic Salmon',     'Fish',      12.00,   220.00,  300.00),
(4,  'Mackerel',            'Fish',       4.80,  1500.00,  400.00),
(5,  'Hay Bales',           'Vegetation', 0.60, 20000.00, 5000.00),
(6,  'Cycad Fronds',        'Vegetation', 1.20,  9000.00, 3000.00),
(7,  'Ferns and Horsetails','Vegetation', 1.00,  7000.00, 2500.00),
(8,  'Mixed Fruit',         'Fruit',      2.50,  2000.00,  600.00),
(9,  'Chicken',             'Meat',       5.40,  1200.00,  500.00),
(10, 'Mineral Supplement',  'Supplement',15.00,   300.00,  100.00),
(11, 'Insect Mix',          'Live Prey', 20.00,    90.00,   60.00);

-- ------------------------------------------------------ feeding_schedule
INSERT INTO feeding_schedule (species_id, food_id, meal_time, quantity_kg) VALUES
(1,  1,  '08:00:00',  80.00),   -- Tyrannosaurus : beef
(1,  2,  '18:00:00',  40.00),   --                 live goat
(2,  9,  '09:00:00',   2.50),   -- Velociraptor  : chicken
(2,  2,  '17:30:00',   4.00),   --                 live goat
(3,  5,  '07:00:00',  45.00),   -- Triceratops   : hay
(3,  6,  '15:00:00',  30.00),   --                 cycads
(3,  10, '07:00:00',   0.20),   --                 mineral supplement
(4,  6,  '06:30:00', 120.00),   -- Brachiosaurus : cycads
(4,  7,  '14:00:00', 100.00),   --                 ferns
(5,  7,  '07:30:00',  35.00),   -- Stegosaurus   : ferns
(5,  5,  '16:00:00',  30.00),   --                 hay
(6,  3,  '08:30:00',  40.00),   -- Spinosaurus   : salmon
(6,  1,  '17:00:00',  30.00),   --                 beef
(7,  4,  '07:00:00',   3.00),   -- Pteranodon    : mackerel
(7,  3,  '15:00:00',   2.00),   --                 salmon
(8,  3,  '09:30:00',  90.00),   -- Mosasaurus    : salmon
(8,  1,  '16:30:00', 100.00),   --                 beef
(9,  5,  '07:00:00',  25.00),   -- Parasaurolophus: hay
(9,  8,  '15:00:00',   6.00),   --                 fruit
(10, 7,  '07:30:00',  30.00),   -- Ankylosaurus  : ferns
(10, 5,  '16:00:00',  25.00),   --                 hay
(11, 9,  '10:00:00',   4.00),   -- Dilophosaurus : chicken
(11, 2,  '18:30:00',   5.00),   --                 live goat
(12, 8,  '08:00:00',   5.00),   -- Gallimimus    : fruit
(12, 11, '14:00:00',   2.00),   --                 insects
(13, 1,  '09:00:00',  35.00),   -- Allosaurus    : beef
(13, 2,  '17:00:00',  20.00);   --                 live goat

-- ------------------------------------------------------ staff_assignment
INSERT INTO staff_assignment (staff_id, enclosure_id, shift, duty, start_date, end_date) VALUES
(5,  1,  'Morning',   'Feeding',         '2024-01-08', NULL),
(5,  2,  'Morning',   'Feeding',         '2024-01-08', NULL),
(5,  8,  'Morning',   'Monitoring',      '2024-03-01', NULL),
(6,  3,  'Morning',   'Feeding',         '2024-01-08', NULL),
(6,  4,  'Morning',   'Feeding',         '2024-01-08', NULL),
(6,  10, 'Afternoon', 'Feeding',         '2024-06-17', NULL),
(7,  5,  'Morning',   'Feeding',         '2024-01-08', NULL),
(7,  6,  'Afternoon', 'Feeding',         '2024-01-08', NULL),
(7,  7,  'Afternoon', 'Feeding',         '2024-04-22', NULL),
(8,  11, 'Morning',   'Feeding',         '2024-02-05', NULL),
(8,  11, 'Afternoon', 'Monitoring',      '2024-02-05', NULL),
(8,  9,  'Afternoon', 'Feeding',         '2024-05-13', NULL),
(9,  1,  'Night',     'Security Patrol', '2024-01-08', NULL),
(9,  2,  'Night',     'Security Patrol', '2024-01-08', NULL),
(9,  8,  'Night',     'Security Patrol', '2024-01-08', NULL),
(10, 6,  'Night',     'Security Patrol', '2024-01-08', NULL),
(10, 7,  'Night',     'Security Patrol', '2024-01-08', NULL),
(10, 9,  'Night',     'Security Patrol', '2024-01-08', NULL),
(11, 3,  'Afternoon', 'Monitoring',      '2024-01-08', NULL),
(11, 4,  'Afternoon', 'Monitoring',      '2024-01-08', '2026-08-31'),
(11, 10, 'Morning',   'Monitoring',      '2024-01-08', NULL),
(2,  13, 'Morning',   'Medical Care',    '2024-01-08', NULL),
(2,  12, 'Morning',   'Medical Care',    '2024-01-08', NULL),
(3,  13, 'Afternoon', 'Medical Care',    '2024-01-08', NULL),
(3,  11, 'Afternoon', 'Medical Care',    '2024-01-08', NULL),
(4,  12, 'Afternoon', 'Medical Care',    '2024-01-08', NULL),
(15, 14, 'Morning',   'Maintenance',     '2026-09-01', NULL),
(15, 2,  'Afternoon', 'Maintenance',     '2025-07-28', NULL),
(14, 11, 'Morning',   'Monitoring',      '2024-01-08', NULL);

-- ------------------------------------------------------------ vet_record
-- (inserted in date order: trigger trg_vet_record_ai keeps the
--  dinosaur.health_status column in step with the latest record)
INSERT INTO vet_record (record_id, dino_id, vet_id, visit_date, diagnosis, treatment, severity, outcome, cost, follow_up_date) VALUES
(1,  38, 2, '2024-09-11', 'Newborn health check',                'Weighing, vaccination schedule started',          'Routine',  'Recovered',   500.00, NULL),
(2,  1,  2, '2025-01-15', 'Annual health examination',           'Blood panel and dental check',                    'Routine',  'Recovered',  1800.00, NULL),
(3,  2,  2, '2025-01-16', 'Annual health examination',           'Blood panel and dental check',                    'Routine',  'Recovered',  1800.00, NULL),
(4,  5,  3, '2025-03-10', 'Laceration on flank (territorial fight)', 'Sutures and antibiotics',                     'Minor',    'Recovered',  1200.00, NULL),
(5,  13, 2, '2025-04-20', 'Fractured horn',                      'Surgical stabilisation of the horn',              'Serious',  'Recovered',  8500.00, '2025-06-01'),
(6,  3,  3, '2025-06-22', 'Newborn health check',                'Weighing and vaccination schedule started',       'Routine',  'Recovered',   450.00, NULL),
(7,  4,  3, '2025-06-22', 'Umbilical infection',                 'Course of antibiotics',                           'Minor',    'Recovered',   900.00, NULL),
(8,  15, 2, '2025-07-02', 'Arthritis in left forelimb',          'Anti-inflammatory therapy',                       'Minor',    'Ongoing',    3200.00, '2026-01-15'),
(9,  6,  3, '2025-08-20', 'Pre-breeding assessment',             'Ultrasound and hormone panel',                    'Routine',  'Recovered',   900.00, NULL),
(10, 20, 4, '2025-09-09', 'Fungal skin infection',               'Antifungal baths for two weeks',                  'Minor',    'Recovered',  2100.00, NULL),
(11, 25, 2, '2025-10-03', 'Intestinal parasites',                'Antiparasitic treatment',                         'Serious',  'Recovered',  7600.00, NULL),
(12, 10, 3, '2025-10-16', 'Hatchling health check',              'Weighing and vitamin supplement',                 'Routine',  'Recovered',   350.00, NULL),
(13, 1,  2, '2026-01-12', 'Annual health examination',           'Blood panel and dental check',                    'Routine',  'Recovered',  1900.00, NULL),
(14, 2,  2, '2026-01-13', 'Annual health examination',           'Blood panel and dental check',                    'Routine',  'Recovered',  1900.00, NULL),
(15, 15, 2, '2026-01-15', 'Arthritis follow-up',                 'Increased anti-inflammatory dose',                'Minor',    'Ongoing',    3200.00, '2026-07-15'),
(16, 35, 4, '2026-02-14', 'Tooth abscess',                       'Tooth extraction under sedation',                 'Serious',  'Recovered',  5400.00, NULL),
(17, 36, 4, '2026-02-15', 'Routine health examination',          'Blood panel and weight check',                    'Routine',  'Recovered',  2200.00, NULL),
(18, 37, 2, '2026-03-05', 'Age-related heart failure',           'Palliative care, humane euthanasia',              'Critical', 'Fatal',      6200.00, NULL),
(19, 29, 3, '2026-05-18', 'Eye infection',                       'Antibiotic eye drops',                            'Minor',    'Recovered',  1100.00, NULL),
(20, 26, 4, '2026-06-10', 'Routine health examination',          'Weight check and vaccination booster',            'Routine',  'Recovered',   700.00, NULL),
(21, 30, 3, '2026-08-02', 'Venom gland blockage',                'Surgical drainage',                               'Serious',  'Recovered',  3100.00, NULL),
(22, 18, 2, '2026-09-14', 'Abscess at base of a back plate',     'Drainage and antibiotics',                        'Minor',    'Recovered',  1500.00, NULL),
(23, 16, 3, '2026-10-08', 'Respiratory infection',               'Nebulised antibiotics',                           'Minor',    'Recovered',  2400.00, NULL),
(24, 24, 4, '2026-11-20', 'Torn wing membrane',                  'Membrane surgery and quarantine',                 'Serious',  'Ongoing',    4200.00, '2026-12-10'),
(25, 31, 3, '2026-11-28', 'Bacterial infection of hind leg',     'IV antibiotics in the medical bay',               'Serious',  'Ongoing',    2600.00, '2026-12-05'),
(26, 12, 2, '2026-11-30', 'Acute respiratory distress',          'Oxygen therapy and intensive monitoring',         'Critical', 'Ongoing',    3800.00, '2026-12-03');

-- --------------------------------------------------------------- visitor
INSERT INTO visitor (visitor_id, first_name, last_name, email, phone, country, date_of_birth) VALUES
(1,  'Aarav',   'Sharma',      'aarav.sharma@mail.example',     '+91-98100-11111', 'India',     '1990-05-14'),
(2,  'Emily',   'Johnson',     'emily.johnson@mail.example',    '+1-212-555-0142', 'USA',       '1985-11-02'),
(3,  'Liam',    'O''Connor',   'liam.oconnor@mail.example',     '+353-1-555-0177', 'Ireland',   '1992-03-21'),
(4,  'Sakura',  'Yamamoto',   'sakura.yamamoto@mail.example',  '+81-3-5555-0123', 'Japan',     '1998-07-30'),
(5,  'Carlos',  'Hernandez',   'carlos.hernandez@mail.example', '+52-55-5555-0131','Mexico',    '1979-01-09'),
(6,  'Fatima',  'Al-Mansouri', 'fatima.almansouri@mail.example','+971-4-555-0166', 'UAE',       '1958-09-25'),
(7,  'Oliver',  'Smith',       'oliver.smith@mail.example',     '+44-20-5555-0188','UK',        '2001-12-12'),
(8,  'Mia',     'Mueller',     'mia.mueller@mail.example',      '+49-30-5555-0155','Germany',   '1995-04-17'),
(9,  'Noah',    'Williams',    'noah.williams@mail.example',    NULL,              'Canada',    '2010-06-05'),
(10, 'Isabella','Rossi',       'isabella.rossi@mail.example',   '+39-06-5555-0199','Italy',     '1955-08-19'),
(11, 'Rohan',   'Verma',       'rohan.verma@mail.example',      '+91-98200-22222', 'India',     '1994-02-28'),
(12, 'Chloe',   'Dubois',      'chloe.dubois@mail.example',     '+33-1-5555-0112', 'France',    '1990-10-10'),
(13, 'Ethan',   'Brown',       'ethan.brown@mail.example',      '+61-2-5555-0145', 'Australia', '1976-12-30'),
(14, 'Zara',    'Ahmed',       'zara.ahmed@mail.example',       '+44-161-555-0121','UK',        '1999-06-06'),
(15, 'Lucas',   'Silva',       'lucas.silva@mail.example',      '+55-11-5555-0133','Brazil',    '1987-03-03'),
(16, 'Ananya',  'Iyer',        'ananya.iyer@mail.example',      '+91-98300-33333', 'India',     '2000-09-09');

-- ------------------------------------------------------------ attraction
INSERT INTO attraction (attraction_id, name, description, enclosure_id, price, min_age, slot_capacity, duration_minutes, status) VALUES
(1, 'T-Rex Kingdom Viewing Deck',  'Elevated deck overlooking Tyrant Valley',            1,    25.00,  0,  60,  30, 'Open'),
(2, 'Raptor Encounter Show',       'Trainer-led demonstration behind safety glass',      2,    45.00,  8,  25,  40, 'Open'),
(3, 'Gentle Giants Safari',        'Guided electric-jeep tour through the herbivore plain', 3, 35.00,  0,  40,  60, 'Open'),
(4, 'Lagoon Feeding Show',         'Watch the Mosasaurus feeding from the tank gallery', 6,    40.00,  0, 120,  35, 'Open'),
(5, 'Skyward Aviary Walk',         'Walk-through aviary with Pteranodon flights',        5,    20.00,  0,  50,  45, 'Open'),
(6, 'Hatchery Tour',               'Behind-the-scenes look at eggs and hatchlings',     11,    30.00,  5,  20,  40, 'Open'),
(7, 'Delta Marsh River Cruise',    'Boat cruise through the Spinosaurus marsh',          7,    50.00,  6,  18,  50, 'Open'),
(8, 'Predator Pass Jeep Expedition','Armoured jeep drive through Predator Pass',         8,    60.00, 12,  12,  75, 'Maintenance'),
(9, 'Dino Discovery Museum',       'Fossils, interactive exhibits and the DNA lab',   NULL,    15.00,  0, 200,  90, 'Open');

-- --------------------------------------------------------------- booking
-- Bookings 11 and 13 are inserted as 'Confirmed' so their attraction slots
-- can be added, then switched to Cancelled / No Show further below.
INSERT INTO booking (booking_id, visitor_id, booked_on, visit_date, ticket_type, num_tickets, price_per_ticket, status) VALUES
(1,  1,  '2026-10-01', '2026-10-10', 'Standard', 4,  80.00, 'Completed'),
(2,  2,  '2026-10-03', '2026-10-12', 'Premium',  2, 120.00, 'Completed'),
(3,  3,  '2026-10-05', '2026-10-14', 'VIP',      1, 250.00, 'Completed'),
(4,  4,  '2026-10-08', '2026-10-18', 'Standard', 3,  80.00, 'Completed'),
(5,  5,  '2026-10-12', '2026-10-25', 'Premium',  5, 120.00, 'Completed'),
(6,  6,  '2026-10-15', '2026-10-30', 'VIP',      2, 250.00, 'Completed'),
(7,  7,  '2026-10-20', '2026-11-02', 'Child',    2,  45.00, 'Completed'),
(8,  8,  '2026-10-22', '2026-11-05', 'Standard', 2,  80.00, 'Completed'),
(9,  10, '2026-10-28', '2026-11-09', 'Senior',   2,  60.00, 'Completed'),
(10, 11, '2026-11-01', '2026-11-14', 'Standard', 6,  80.00, 'Completed'),
(11, 12, '2026-11-03', '2026-11-15', 'Premium',  3, 120.00, 'Confirmed'),
(12, 1,  '2026-11-06', '2026-11-20', 'VIP',      2, 250.00, 'Completed'),
(13, 13, '2026-11-10', '2026-11-22', 'Standard', 4,  80.00, 'Confirmed'),
(14, 14, '2026-11-12', '2026-11-28', 'Premium',  2, 120.00, 'Completed'),
(15, 15, '2026-11-18', '2026-12-05', 'Standard', 5,  85.00, 'Confirmed'),
(16, 16, '2026-11-20', '2026-12-06', 'VIP',      2, 260.00, 'Confirmed'),
(17, 2,  '2026-11-22', '2026-12-12', 'Premium',  4, 125.00, 'Confirmed'),
(18, 3,  '2026-11-25', '2026-12-19', 'Standard', 3,  85.00, 'Confirmed'),
(19, 6,  '2026-11-28', '2026-12-20', 'Senior',   2,  65.00, 'Confirmed'),
(20, 4,  '2026-11-30', '2026-12-25', 'Premium',  6, 125.00, 'Confirmed'),
(21, 11, '2026-12-01', '2026-12-26', 'Child',    3,  48.00, 'Confirmed');

-- ---------------------------------------------------- booking_attraction
INSERT INTO booking_attraction (booking_id, attraction_id, slot_time, participants) VALUES
(1,  1, '2026-10-10 10:00:00', 4), (1,  3, '2026-10-10 13:00:00', 4),
(2,  2, '2026-10-12 11:00:00', 2), (2,  4, '2026-10-12 14:00:00', 2),
(3,  1, '2026-10-14 09:30:00', 1), (3,  7, '2026-10-14 11:30:00', 1),
(4,  5, '2026-10-18 10:00:00', 3), (4,  9, '2026-10-18 12:00:00', 3),
(5,  2, '2026-10-25 10:30:00', 5), (5,  4, '2026-10-25 13:30:00', 5), (5, 1, '2026-10-25 15:00:00', 5),
(6,  7, '2026-10-30 11:00:00', 2), (6,  2, '2026-10-30 14:00:00', 2),
(7,  6, '2026-11-02 10:00:00', 2), (7,  5, '2026-11-02 12:00:00', 2),
(8,  3, '2026-11-05 09:00:00', 2), (8,  9, '2026-11-05 13:00:00', 2),
(9,  9, '2026-11-09 11:00:00', 2), (9,  5, '2026-11-09 14:00:00', 2),
(10, 1, '2026-11-14 10:00:00', 6), (10, 4, '2026-11-14 12:00:00', 6), (10, 3, '2026-11-14 14:00:00', 6),
(11, 1, '2026-11-15 10:00:00', 3),
(12, 2, '2026-11-20 10:00:00', 2), (12, 7, '2026-11-20 12:00:00', 2), (12, 6, '2026-11-20 14:30:00', 2),
(13, 3, '2026-11-22 10:00:00', 4),
(14, 1, '2026-11-28 11:00:00', 2), (14, 4, '2026-11-28 13:00:00', 2),
(15, 3, '2026-12-05 10:00:00', 5), (15, 5, '2026-12-05 12:00:00', 5),
(16, 2, '2026-12-06 10:00:00', 2), (16, 7, '2026-12-06 12:30:00', 2),
(17, 1, '2026-12-12 11:00:00', 4), (17, 6, '2026-12-12 13:00:00', 4),
(18, 4, '2026-12-19 10:00:00', 3), (18, 9, '2026-12-19 12:00:00', 3),
(19, 5, '2026-12-20 10:00:00', 2),
(20, 1, '2026-12-25 10:00:00', 6), (20, 4, '2026-12-25 12:00:00', 6), (20, 2, '2026-12-25 14:00:00', 6),
(21, 6, '2026-12-26 10:30:00', 3);

UPDATE booking SET status = 'Cancelled' WHERE booking_id = 11;
UPDATE booking SET status = 'No Show'   WHERE booking_id = 13;

-- -------------------------------------------------------------- incident
INSERT INTO incident (incident_id, incident_type, severity, occurred_at, enclosure_id, reported_by, description, injuries, status, resolved_at) VALUES
(1,  'Enclosure Breach',  'High',     '2025-02-18 03:40:00', 2,  9,  'Motion sensors triggered; a raptor tested a weak section of the electrified fence.',                 0, 'Resolved',  '2025-02-18 06:15:00'),
(2,  'Power Failure',     'High',     '2025-07-26 21:55:00', 2,  9,  'Storm knocked out the grid feeding Raptor Ridge; backup generator started late.',                     0, 'Resolved',  '2025-07-27 05:00:00'),
(3,  'Dinosaur Escape',   'Critical', '2025-07-26 22:10:00', 2,  9,  'Two raptors escaped through the service gate during the power failure; recaptured by the response team.', 2, 'Resolved',  '2025-07-27 02:30:00'),
(4,  'Visitor Injury',    'Medium',   '2025-10-21 14:20:00', 3,  12, 'Visitor slipped boarding a safari jeep and sprained an ankle.',                                       1, 'Resolved',  '2025-10-21 15:30:00'),
(5,  'Dinosaur Escape',   'Medium',   '2026-04-09 16:30:00', 10, 11, 'A Gallimimus jumped a low fence section onto the service road; herded back.',                         0, 'Resolved',  '2026-04-09 17:10:00'),
(6,  'Enclosure Breach',  'Critical', '2026-06-14 02:15:00', 1,  9,  'Tyrannosaurus rammed the outer fence post; gate held but post was bent.',                                0, 'Resolved',  '2026-06-14 05:45:00'),
(7,  'Medical Emergency', 'High',     '2026-08-02 11:00:00', 9,  4,  'Dilophosaurus collapsed with a blocked venom gland; emergency surgery performed.',                   0, 'Resolved',  '2026-08-02 14:30:00'),
(8,  'Staff Injury',      'High',     '2026-09-03 08:45:00', 4,  6,  'Keeper knocked down by an agitated Ankylosaurus tail during feeding.',                                1, 'Resolved',  '2026-09-03 10:00:00'),
(9,  'Equipment Failure', 'Medium',   '2026-10-15 10:20:00', 6,  7,  'Water filtration pump failure in the Lagoon of Titans; temporary pump installed.',                    0, 'Contained', NULL),
(10, 'Fire',              'Medium',   '2026-11-05 15:00:00', 14, 15, 'Electrical fire in the maintenance shed near Old Fossil Pen; extinguished by on-site crew.',          0, 'Resolved',  '2026-11-05 15:50:00'),
(11, 'Enclosure Breach',  'Medium',   '2026-11-26 23:30:00', 7,  10, 'Spinosaurus damaged part of the underwater barrier; inspection pending.',                            0, 'Open',      NULL);

INSERT INTO incident_dinosaur (incident_id, dino_id, involvement) VALUES
(1,  7,  'Aggressor'),
(3,  7,  'Escaped'),
(3,  8,  'Escaped'),
(3,  5,  'Sedated'),
(5,  32, 'Escaped'),
(6,  1,  'Aggressor'),
(6,  2,  'Sedated'),
(7,  30, 'Injured'),
(8,  29, 'Aggressor'),
(11, 20, 'Aggressor');
