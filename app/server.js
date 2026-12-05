// =====================================================================
//  Jurassic Park Management System - Express + MySQL back end
//  Every endpoint talks to the real MySQL database (no static data).
// =====================================================================
const express = require('express');
const mysql   = require('mysql2/promise');
const path    = require('path');

const pool = mysql.createPool({
  host:     process.env.DB_HOST     || 'localhost',
  port:     process.env.DB_PORT     || 3306,
  user:     process.env.DB_USER     || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME     || 'jurassic_park',
  dateStrings: true,            // return DATE / DATETIME as plain strings
  decimalNumbers: true,         // return DECIMAL as numbers
  connectionLimit: 10
});

const app = express();
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// ---- helpers ---------------------------------------------------------
// wrap async handlers so errors reach the error middleware
const h = fn => (req, res, next) => fn(req, res).catch(next);
const q = async (sql, params = []) => (await pool.query(sql, params))[0];

// ---- dashboard + lookups --------------------------------------------
app.get('/api/dashboard', h(async (req, res) => {
  const [stats] = await q(`
    SELECT (SELECT COUNT(*) FROM dinosaur WHERE health_status <> 'Deceased')               AS living_dinosaurs,
           (SELECT COUNT(*) FROM dinosaur WHERE health_status IN ('Under Treatment','Critical')) AS needing_care,
           (SELECT COUNT(*) FROM species)                                                    AS species,
           (SELECT COUNT(*) FROM booking WHERE status = 'Confirmed' AND visit_date >= CURDATE()) AS upcoming_bookings,
           (SELECT COUNT(*) FROM incident WHERE status <> 'Resolved')                        AS open_incidents,
           (SELECT COALESCE(SUM(total_amount),0) FROM booking WHERE status = 'Completed')    AS revenue`);
  const occupancy = await q(`SELECT name, capacity, current_dinosaurs, occupancy_pct, status
                               FROM v_enclosure_occupancy ORDER BY occupancy_pct DESC`);
  const lowStock  = await q(`SELECT food_name, stock_kg, reorder_level_kg FROM food_item
                              WHERE stock_kg < reorder_level_kg ORDER BY food_name`);
  res.json({ stats, occupancy, lowStock });
}));

app.get('/api/lookups', h(async (req, res) => {
  res.json({
    species:     await q('SELECT species_id, common_name FROM species ORDER BY common_name'),
    enclosures:  await q('SELECT enclosure_id, name, status FROM enclosure ORDER BY name'),
    vets:        await q("SELECT staff_id, CONCAT(first_name,' ',last_name) AS name FROM staff WHERE role='Veterinarian' ORDER BY first_name"),
    staff:       await q("SELECT staff_id, CONCAT(first_name,' ',last_name,' (',role,')') AS name FROM staff ORDER BY first_name"),
    visitors:    await q("SELECT visitor_id, CONCAT(first_name,' ',last_name) AS name FROM visitor ORDER BY first_name"),
    attractions: await q("SELECT attraction_id, name, price FROM attraction WHERE status='Open' ORDER BY name"),
    dinosaurs:   await q("SELECT dino_id, name FROM dinosaur WHERE health_status <> 'Deceased' ORDER BY name")
  });
}));

// ---- dinosaurs: full CRUD + search / filter -------------------------
app.get('/api/dinosaurs', h(async (req, res) => {
  const { search, species, enclosure, health } = req.query;
  const where = [], params = [];
  if (search)    { where.push('d.name LIKE ?');       params.push(`%${search}%`); }
  if (species)   { where.push('d.species_id = ?');    params.push(species); }
  if (enclosure) { where.push('d.enclosure_id = ?');  params.push(enclosure); }
  if (health)    { where.push('d.health_status = ?'); params.push(health); }
  res.json(await q(`
    SELECT d.dino_id, d.name, d.species_id, s.common_name AS species, d.enclosure_id,
           e.name AS enclosure, d.sex, d.birth_date, d.weight_kg, d.health_status,
           CONCAT(sire.name, ' x ', dam.name) AS parents
      FROM dinosaur d
      JOIN species   s ON s.species_id   = d.species_id
      JOIN enclosure e ON e.enclosure_id = d.enclosure_id
      LEFT JOIN breeding_record b ON b.breeding_id = d.breeding_id
      LEFT JOIN dinosaur sire ON sire.dino_id = b.sire_id
      LEFT JOIN dinosaur dam  ON dam.dino_id  = b.dam_id
     ${where.length ? 'WHERE ' + where.join(' AND ') : ''}
     ORDER BY d.name`, params));
}));

app.post('/api/dinosaurs', h(async (req, res) => {
  const b = req.body;
  const r = await q(`INSERT INTO dinosaur (name, species_id, enclosure_id, sex, birth_date, weight_kg)
                     VALUES (?,?,?,?,?,?)`,
                    [b.name, b.species_id, b.enclosure_id, b.sex, b.birth_date, b.weight_kg]);
  res.status(201).json({ dino_id: r.insertId });
}));

app.put('/api/dinosaurs/:id', h(async (req, res) => {
  const b = req.body;
  await q(`UPDATE dinosaur SET name=?, enclosure_id=?, weight_kg=?, health_status=? WHERE dino_id=?`,
          [b.name, b.enclosure_id, b.weight_kg, b.health_status, req.params.id]);
  res.json({ ok: true });
}));

app.delete('/api/dinosaurs/:id', h(async (req, res) => {
  await q('DELETE FROM dinosaur WHERE dino_id = ?', [req.params.id]);
  res.json({ ok: true });
}));

// ---- enclosures ------------------------------------------------------
app.get('/api/enclosures', h(async (req, res) => {
  res.json(await q(`SELECT o.*, e.security_level, e.area_hectares
                      FROM v_enclosure_occupancy o JOIN enclosure e USING (enclosure_id)
                     ORDER BY o.name`));
}));

app.post('/api/enclosures', h(async (req, res) => {
  const b = req.body;
  const r = await q(`INSERT INTO enclosure (name, enclosure_type, capacity, security_level, area_hectares, status)
                     VALUES (?,?,?,?,?,?)`,
                    [b.name, b.enclosure_type, b.capacity, b.security_level, b.area_hectares, b.status || 'Operational']);
  res.status(201).json({ enclosure_id: r.insertId });
}));

app.put('/api/enclosures/:id', h(async (req, res) => {
  const b = req.body;
  await q('UPDATE enclosure SET capacity=?, security_level=?, status=? WHERE enclosure_id=?',
          [b.capacity, b.security_level, b.status, req.params.id]);
  res.json({ ok: true });
}));

app.delete('/api/enclosures/:id', h(async (req, res) => {
  await q('DELETE FROM enclosure WHERE enclosure_id = ?', [req.params.id]);
  res.json({ ok: true });
}));

// ---- feeding schedule + vet records ---------------------------------
app.get('/api/feeding', h(async (req, res) => {
  res.json(await q(`SELECT common_name AS species, food_name, TIME_FORMAT(meal_time,'%H:%i') AS meal_time,
                           kg_per_dinosaur, dinosaurs_fed, total_kg, ROUND(total_cost,2) AS total_cost
                      FROM v_daily_food_requirement ORDER BY meal_time, common_name`));
}));

app.get('/api/vet-records', h(async (req, res) => {
  const params = [];
  let where = '';
  if (req.query.dino_id) { where = 'WHERE v.dino_id = ?'; params.push(req.query.dino_id); }
  res.json(await q(`
    SELECT v.record_id, d.name AS dinosaur, v.visit_date, CONCAT(s.first_name,' ',s.last_name) AS veterinarian,
           v.diagnosis, v.treatment, v.severity, v.outcome, v.cost, v.follow_up_date
      FROM vet_record v
      JOIN dinosaur d ON d.dino_id = v.dino_id
      JOIN staff    s ON s.staff_id = v.vet_id
      ${where}
     ORDER BY v.visit_date DESC, v.record_id DESC`, params));
}));

app.post('/api/vet-records', h(async (req, res) => {
  const b = req.body;
  const r = await q(`INSERT INTO vet_record (dino_id, vet_id, visit_date, diagnosis, treatment, severity, outcome, cost, follow_up_date)
                     VALUES (?,?,?,?,?,?,?,?,?)`,
                    [b.dino_id, b.vet_id, b.visit_date, b.diagnosis, b.treatment, b.severity, b.outcome,
                     b.cost || 0, b.follow_up_date || null]);
  res.status(201).json({ record_id: r.insertId });
}));

// ---- bookings (create = ONE TRANSACTION over 2 tables) ---------------
app.get('/api/bookings', h(async (req, res) => {
  const params = [];
  let where = '';
  if (req.query.status) { where = 'WHERE b.status = ?'; params.push(req.query.status); }
  res.json(await q(`
    SELECT b.booking_id, CONCAT(v.first_name,' ',v.last_name) AS visitor, b.booked_on, b.visit_date,
           b.ticket_type, b.num_tickets, b.price_per_ticket, b.total_amount, b.status,
           GROUP_CONCAT(CONCAT(a.name,' @ ',TIME_FORMAT(ba.slot_time,'%H:%i')) ORDER BY ba.slot_time SEPARATOR '; ') AS attractions
      FROM booking b
      JOIN visitor v ON v.visitor_id = b.visitor_id
      LEFT JOIN booking_attraction ba ON ba.booking_id = b.booking_id
      LEFT JOIN attraction a ON a.attraction_id = ba.attraction_id
      ${where}
     GROUP BY b.booking_id
     ORDER BY b.visit_date DESC, b.booking_id DESC`, params));
}));

const TICKET_PRICE = { Standard: 85, Premium: 125, VIP: 260, Child: 48, Senior: 65 };

app.post('/api/bookings', h(async (req, res) => {
  const b = req.body;
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();                       // START TRANSACTION
    const [r] = await conn.query(
      `INSERT INTO booking (visitor_id, booked_on, visit_date, ticket_type, num_tickets, price_per_ticket)
       VALUES (?, CURDATE(), ?, ?, ?, ?)`,
      [b.visitor_id, b.visit_date, b.ticket_type, b.num_tickets, b.price_per_ticket || TICKET_PRICE[b.ticket_type]]);
    for (const a of (b.attractions || [])) {             // triggers validate each slot
      await conn.query(
        `INSERT INTO booking_attraction (booking_id, attraction_id, slot_time, participants) VALUES (?,?,?,?)`,
        [r.insertId, a.attraction_id, `${b.visit_date} ${a.time}:00`, a.participants || b.num_tickets]);
    }
    await conn.commit();                                 // COMMIT
    res.status(201).json({ booking_id: r.insertId });
  } catch (e) {
    await conn.rollback();                               // ROLLBACK: nothing half-saved
    throw e;
  } finally {
    conn.release();
  }
}));

app.put('/api/bookings/:id/status', h(async (req, res) => {
  await q('UPDATE booking SET status = ? WHERE booking_id = ?', [req.body.status, req.params.id]);
  res.json({ ok: true });
}));

app.delete('/api/bookings/:id', h(async (req, res) => {
  await q('DELETE FROM booking WHERE booking_id = ?', [req.params.id]);   // reservations cascade
  res.json({ ok: true });
}));

// ---- incidents (create = transaction: incident + involved dinosaurs) -
app.get('/api/incidents', h(async (req, res) => {
  const params = [];
  let where = '';
  if (req.query.status) { where = 'WHERE i.status = ?'; params.push(req.query.status); }
  res.json(await q(`
    SELECT i.incident_id, i.incident_type, i.severity, i.occurred_at, e.name AS enclosure,
           CONCAT(s.first_name,' ',s.last_name) AS reported_by, i.description, i.injuries, i.status, i.resolved_at,
           GROUP_CONCAT(CONCAT(d.name,' (',idn.involvement,')') SEPARATOR ', ') AS dinosaurs
      FROM incident i
      JOIN enclosure e ON e.enclosure_id = i.enclosure_id
      JOIN staff     s ON s.staff_id     = i.reported_by
      LEFT JOIN incident_dinosaur idn ON idn.incident_id = i.incident_id
      LEFT JOIN dinosaur d ON d.dino_id = idn.dino_id
      ${where}
     GROUP BY i.incident_id
     ORDER BY i.occurred_at DESC`, params));
}));

app.post('/api/incidents', h(async (req, res) => {
  const b = req.body;
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();
    const [r] = await conn.query(
      `INSERT INTO incident (incident_type, severity, occurred_at, enclosure_id, reported_by, description, injuries)
       VALUES (?,?,?,?,?,?,?)`,
      [b.incident_type, b.severity, b.occurred_at.replace('T', ' '), b.enclosure_id, b.reported_by, b.description, b.injuries || 0]);
    if (b.dino_id) {
      await conn.query('INSERT INTO incident_dinosaur (incident_id, dino_id, involvement) VALUES (?,?,?)',
                       [r.insertId, b.dino_id, b.involvement || 'Aggressor']);
    }
    await conn.commit();
    res.status(201).json({ incident_id: r.insertId });
  } catch (e) {
    await conn.rollback();
    throw e;
  } finally {
    conn.release();
  }
}));

app.put('/api/incidents/:id/status', h(async (req, res) => {
  const resolved = req.body.status === 'Resolved';
  await q('UPDATE incident SET status = ?, resolved_at = IF(?, NOW(), NULL) WHERE incident_id = ?',
          [req.body.status, resolved, req.params.id]);
  res.json({ ok: true });
}));

// ---- reports (the same SQL as the queries file) ---------------------
const REPORTS = {
  'revenue-by-month': `SELECT DATE_FORMAT(visit_date,'%Y-%m') AS month, COUNT(*) AS bookings,
                              SUM(num_tickets) AS tickets_sold, SUM(total_amount) AS revenue
                         FROM booking WHERE status='Completed' GROUP BY month ORDER BY month`,
  'popular-attractions': `SELECT a.name AS attraction, COUNT(*) AS reservations, SUM(ba.participants) AS total_visitors
                            FROM booking_attraction ba
                            JOIN attraction a ON a.attraction_id = ba.attraction_id
                            JOIN booking b    ON b.booking_id    = ba.booking_id
                           WHERE b.status NOT IN ('Cancelled','No Show')
                           GROUP BY a.attraction_id, a.name ORDER BY total_visitors DESC`,
  'vet-cost-by-species': `SELECT s.common_name AS species, COUNT(v.record_id) AS treatments, SUM(v.cost) AS total_cost
                            FROM vet_record v
                            JOIN dinosaur d ON d.dino_id = v.dino_id
                            JOIN species  s ON s.species_id = d.species_id
                           GROUP BY s.species_id, s.common_name ORDER BY total_cost DESC`,
  'food-stock': `SELECT f.food_name, f.stock_kg, f.reorder_level_kg, SUM(r.total_kg) AS daily_need_kg,
                        ROUND(f.stock_kg / SUM(r.total_kg), 1) AS days_left,
                        IF(f.stock_kg < f.reorder_level_kg, 'REORDER NOW', 'OK') AS status
                   FROM food_item f JOIN v_daily_food_requirement r ON r.food_id = f.food_id
                  GROUP BY f.food_id, f.food_name, f.stock_kg, f.reorder_level_kg ORDER BY days_left`,
  'incidents-by-type': `SELECT incident_type, COUNT(*) AS incidents, SUM(status <> 'Resolved') AS still_active,
                               SUM(injuries) AS total_injuries
                          FROM incident GROUP BY incident_type ORDER BY incidents DESC`,
  'family-tree': `SELECT kid.name AS offspring, sp.common_name AS species, sire.name AS sire, dam.name AS dam, kid.birth_date
                    FROM dinosaur kid
                    JOIN breeding_record b ON b.breeding_id = kid.breeding_id
                    JOIN dinosaur sire ON sire.dino_id = b.sire_id
                    JOIN dinosaur dam  ON dam.dino_id  = b.dam_id
                    JOIN species sp    ON sp.species_id = kid.species_id
                   ORDER BY kid.birth_date`
};

app.get('/api/reports/:name', h(async (req, res) => {
  const sql = REPORTS[req.params.name];
  if (!sql) return res.status(404).json({ error: 'Unknown report' });
  res.json(await q(sql));
}));

app.post('/api/restock', h(async (req, res) => {     // same as query Q27, but committed
  const r = await q('UPDATE food_item SET stock_kg = reorder_level_kg * 2 WHERE stock_kg < reorder_level_kg');
  res.json({ restocked: r.affectedRows });
}));

// ---- error handling (must come AFTER all routes) ----------------------
// Turn MySQL errors into friendly HTTP responses.
// 1644 = our trigger SIGNALs (business rules), 1451/1452 = FK violations,
// 1062 = duplicate key, 3819/4025 = CHECK constraint failed.
app.use((err, req, res, next) => {            // eslint-disable-line no-unused-vars
  const code = err.errno;
  if (code === 1644)                        return res.status(400).json({ error: err.sqlMessage });
  if (code === 1451)                        return res.status(409).json({ error: 'Cannot delete: other records still refer to this row.' });
  if (code === 1452)                        return res.status(400).json({ error: 'Invalid reference: the related record does not exist.' });
  if (code === 1062)                        return res.status(409).json({ error: 'Duplicate value: ' + err.sqlMessage });
  if (code === 3819 || code === 4025)       return res.status(400).json({ error: 'A CHECK constraint failed: ' + err.sqlMessage });
  if (code === 1265 || code === 1366 || code === 1292 || code === 1048)
                                            return res.status(400).json({ error: 'Invalid or missing value: ' + err.sqlMessage });
  console.error(err);
  res.status(500).json({ error: err.sqlMessage || err.message });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Jurassic Park system running on http://localhost:${PORT}`));
