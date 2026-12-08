// Front end for the Jurassic Park DBMS project. Plain JavaScript, no framework:
// every screen fetches live data from the Express API, which queries MySQL.
const $ = s => document.querySelector(s);
const view = $('#view');
let lookups = null;

// ---------- small helpers -------------------------------------------------
async function api(url, method = 'GET', body) {
  const r = await fetch(url, { method, headers: { 'Content-Type': 'application/json' },
                               body: body ? JSON.stringify(body) : undefined });
  const data = await r.json().catch(() => ({}));
  if (!r.ok) throw new Error(data.error || r.statusText);
  return data;
}
const esc = v => String(v ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const money = n => '$' + Number(n).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
function toast(msg) { const t = $('#toast'); t.textContent = msg; t.hidden = false; setTimeout(() => t.hidden = true, 2500); }
async function ensureLookups() { if (!lookups) lookups = await api('/api/lookups'); return lookups; }
const refreshLookups = () => { lookups = null; };

const PILL = { Healthy: 'good', Operational: 'good', Completed: 'good', Resolved: 'good', Confirmed: 'good', Open: 'bad',
  'Under Treatment': 'warn', Contained: 'warn', 'Under Maintenance': 'warn', Critical: 'bad', High: 'bad',
  Deceased: 'muted', Closed: 'muted', Cancelled: 'muted', 'No Show': 'muted', Medium: 'warn', Low: 'good' };
const pill = v => `<span class="pill ${PILL[v] || 'muted'}">${esc(v)}</span>`;

// cols: [{key, label, num, render(row)}]; actions(row) returns html
function table(rows, cols, actions) {
  if (!rows.length) return '<p class="muted">No records found.</p>';
  const head = cols.map(c => `<th class="${c.num ? 'num' : ''}">${c.label}</th>`).join('') + (actions ? '<th></th>' : '');
  const body = rows.map(r => '<tr>' + cols.map(c =>
      `<td class="${c.num ? 'num' : ''}">${c.render ? c.render(r) : esc(r[c.key])}</td>`).join('') +
      (actions ? `<td>${actions(r)}</td>` : '') + '</tr>').join('');
  return `<div class="tablewrap"><table><thead><tr>${head}</tr></thead><tbody>${body}</tbody></table></div>`;
}

// Generic modal form. fields: [{name,label,type,options:[{v,t}],value,required,step}]
function openForm(title, fields, onSubmit, extraHtml = '') {
  $('#dlgTitle').textContent = title;
  $('#dlgError').hidden = true;
  $('#dlgFields').innerHTML = fields.map(f => {
    let input;
    if (f.type === 'select') {
      input = `<select name="${f.name}" ${f.required ? 'required' : ''}>` +
        (f.optional ? '<option value="">-</option>' : '') +
        f.options.map(o => `<option value="${esc(o.v)}" ${String(o.v) === String(f.value) ? 'selected' : ''}>${esc(o.t)}</option>`).join('') + '</select>';
    } else if (f.type === 'textarea') {
      input = `<textarea name="${f.name}" rows="3" ${f.required ? 'required' : ''}>${esc(f.value || '')}</textarea>`;
    } else {
      input = `<input name="${f.name}" type="${f.type || 'text'}" step="${f.step || ''}" value="${esc(f.value ?? '')}" ${f.required ? 'required' : ''}>`;
    }
    return `<div class="field"><label>${f.label}</label>${input}</div>`;
  }).join('') + extraHtml;
  const dlg = $('#dlg');
  $('#dlgForm').onsubmit = async e => {
    e.preventDefault();
    const data = Object.fromEntries(new FormData($('#dlgForm')).entries());
    try { await onSubmit(data, $('#dlgForm')); dlg.close(); }
    catch (err) { $('#dlgError').textContent = err.message; $('#dlgError').hidden = false; }
  };
  $('#dlgCancel').onclick = () => dlg.close();
  dlg.showModal();
}
const opts = (rows, v, t) => rows.map(r => ({ v: r[v], t: r[t] }));
const lit = arr => arr.map(x => ({ v: x, t: x }));

// ---------- screens -------------------------------------------------------
const screens = {};

screens.dashboard = async () => {
  const d = await api('/api/dashboard');
  const s = d.stats;
  view.innerHTML = `
    <div class="grid">
      <div class="stat"><b>${s.living_dinosaurs}</b><small>living dinosaurs</small></div>
      <div class="stat"><b>${s.species}</b><small>species</small></div>
      <div class="stat"><b>${s.needing_care}</b><small>needing veterinary care</small></div>
      <div class="stat"><b>${s.upcoming_bookings}</b><small>upcoming bookings</small></div>
      <div class="stat"><b>${s.open_incidents}</b><small>active incidents</small></div>
      <div class="stat"><b>${money(s.revenue)}</b><small>revenue (completed visits)</small></div>
    </div>
    <div class="card"><h2>Enclosure occupancy</h2>
      ${table(d.occupancy, [
        { label: 'Enclosure', key: 'name' },
        { label: 'Status', render: r => pill(r.status) },
        { label: 'Dinosaurs', num: true, render: r => `${r.current_dinosaurs} / ${r.capacity}` },
        { label: 'Occupancy', render: r => `<div class="bar ${r.occupancy_pct >= 100 ? 'full' : ''}"><i style="width:${Math.min(100, r.occupancy_pct)}%"></i></div>` }
      ])}</div>
    <div class="card"><h2>Food below reorder level</h2>
      ${d.lowStock.length ? table(d.lowStock, [
        { label: 'Food', key: 'food_name' }, { label: 'In stock (kg)', num: true, key: 'stock_kg' },
        { label: 'Reorder level (kg)', num: true, key: 'reorder_level_kg' }]) : '<p class="muted">All stock levels are fine.</p>'}
      ${d.lowStock.length ? '<div class="toolbar" style="margin-top:10px"><button id="restock">Restock to 2x reorder level</button></div>' : ''}
    </div>`;
  const rs = $('#restock');
  if (rs) rs.onclick = async () => { const r = await api('/api/restock', 'POST'); toast(`${r.restocked} items restocked`); screens.dashboard(); };
};

screens.dinosaurs = async () => {
  const L = await ensureLookups();
  view.innerHTML = `
    <div class="toolbar">
      <input id="fSearch" placeholder="Search by name…">
      <select id="fSpecies"><option value="">All species</option>${opts(L.species,'species_id','common_name').map(o=>`<option value="${o.v}">${esc(o.t)}</option>`).join('')}</select>
      <select id="fEncl"><option value="">All enclosures</option>${opts(L.enclosures,'enclosure_id','name').map(o=>`<option value="${o.v}">${esc(o.t)}</option>`).join('')}</select>
      <select id="fHealth"><option value="">Any health</option>${['Healthy','Under Treatment','Critical','Deceased'].map(x=>`<option>${x}</option>`).join('')}</select>
      <span class="spacer"></span><button id="addDino">+ Add dinosaur</button>
    </div><div id="list"></div>`;
  const load = async () => {
    const p = new URLSearchParams({ search: $('#fSearch').value, species: $('#fSpecies').value,
                                    enclosure: $('#fEncl').value, health: $('#fHealth').value });
    for (const [k, v] of [...p]) if (!v) p.delete(k);
    const rows = await api('/api/dinosaurs?' + p);
    $('#list').innerHTML = table(rows, [
      { label: 'Name', key: 'name' }, { label: 'Species', key: 'species' }, { label: 'Enclosure', key: 'enclosure' },
      { label: 'Sex', key: 'sex' }, { label: 'Born', key: 'birth_date' }, { label: 'Weight (kg)', num: true, key: 'weight_kg' },
      { label: 'Parents', render: r => esc(r.parents || '-') }, { label: 'Health', render: r => pill(r.health_status) }
    ], r => `<button class="small ghost" data-edit="${r.dino_id}">Edit</button> <button class="small danger" data-del="${r.dino_id}">Delete</button>`);
    $('#list').querySelectorAll('[data-edit]').forEach(b => b.onclick = () => editDino(rows.find(r => r.dino_id == b.dataset.edit)));
    $('#list').querySelectorAll('[data-del]').forEach(b => b.onclick = async () => {
      if (!confirm('Delete this dinosaur?')) return;
      try { await api('/api/dinosaurs/' + b.dataset.del, 'DELETE'); refreshLookups(); toast('Deleted'); load(); } catch (e) { alert(e.message); }
    });
  };
  ['fSearch', 'fSpecies', 'fEncl', 'fHealth'].forEach(id => $('#' + id).oninput = load);
  const editDino = r => openForm('Edit ' + r.name, [
    { name: 'name', label: 'Name', value: r.name, required: true },
    { name: 'enclosure_id', label: 'Enclosure', type: 'select', options: opts(L.enclosures, 'enclosure_id', 'name'), value: r.enclosure_id },
    { name: 'weight_kg', label: 'Weight (kg)', type: 'number', step: '0.01', value: r.weight_kg, required: true },
    { name: 'health_status', label: 'Health', type: 'select', options: lit(['Healthy', 'Under Treatment', 'Critical', 'Deceased']), value: r.health_status }
  ], async d => { await api('/api/dinosaurs/' + r.dino_id, 'PUT', d); toast('Updated'); load(); });
  $('#addDino').onclick = () => openForm('Add dinosaur', [
    { name: 'name', label: 'Name', required: true },
    { name: 'species_id', label: 'Species', type: 'select', options: opts(L.species, 'species_id', 'common_name') },
    { name: 'enclosure_id', label: 'Enclosure', type: 'select', options: opts(L.enclosures, 'enclosure_id', 'name') },
    { name: 'sex', label: 'Sex', type: 'select', options: lit(['Male', 'Female', 'Unknown']) },
    { name: 'birth_date', label: 'Birth date', type: 'date', required: true },
    { name: 'weight_kg', label: 'Weight (kg)', type: 'number', step: '0.01', required: true }
  ], async d => { await api('/api/dinosaurs', 'POST', d); refreshLookups(); toast('Dinosaur added'); load(); });
  load();
};

screens.enclosures = async () => {
  view.innerHTML = `<div class="toolbar"><span class="spacer"></span><button id="addEncl">+ Add enclosure</button></div><div id="list"></div>`;
  const load = async () => {
    const rows = await api('/api/enclosures');
    $('#list').innerHTML = table(rows, [
      { label: 'Name', key: 'name' }, { label: 'Type', key: 'enclosure_type' }, { label: 'Status', render: r => pill(r.status) },
      { label: 'Dinosaurs', num: true, render: r => `${r.current_dinosaurs} / ${r.capacity}` },
      { label: 'Free', num: true, key: 'free_slots' }, { label: 'Security', num: true, key: 'security_level' },
      { label: 'Area (ha)', num: true, key: 'area_hectares' }
    ], r => `<button class="small ghost" data-edit="${r.enclosure_id}">Edit</button> <button class="small danger" data-del="${r.enclosure_id}">Delete</button>`);
    $('#list').querySelectorAll('[data-edit]').forEach(b => b.onclick = () => {
      const r = rows.find(x => x.enclosure_id == b.dataset.edit);
      openForm('Edit ' + r.name, [
        { name: 'capacity', label: 'Capacity', type: 'number', value: r.capacity, required: true },
        { name: 'security_level', label: 'Security level (1-5)', type: 'number', value: r.security_level, required: true },
        { name: 'status', label: 'Status', type: 'select', options: lit(['Operational', 'Under Maintenance', 'Closed']), value: r.status }
      ], async d => { await api('/api/enclosures/' + r.enclosure_id, 'PUT', d); refreshLookups(); toast('Updated'); load(); });
    });
    $('#list').querySelectorAll('[data-del]').forEach(b => b.onclick = async () => {
      if (!confirm('Delete this enclosure?')) return;
      try { await api('/api/enclosures/' + b.dataset.del, 'DELETE'); refreshLookups(); toast('Deleted'); load(); } catch (e) { alert(e.message); }
    });
  };
  $('#addEncl').onclick = () => openForm('Add enclosure', [
    { name: 'name', label: 'Name', required: true },
    { name: 'enclosure_type', label: 'Type', type: 'select', options: lit(['Paddock', 'Aviary', 'Aquatic', 'Nursery', 'Quarantine', 'Medical Bay']) },
    { name: 'capacity', label: 'Capacity', type: 'number', required: true },
    { name: 'security_level', label: 'Security level (1-5)', type: 'number', required: true },
    { name: 'area_hectares', label: 'Area (hectares)', type: 'number', step: '0.01', required: true }
  ], async d => { await api('/api/enclosures', 'POST', d); refreshLookups(); toast('Enclosure added'); load(); });
  load();
};

screens.medical = async () => {
  const L = await ensureLookups();
  view.innerHTML = `<div class="toolbar">
      <select id="fDino"><option value="">All dinosaurs</option>${opts(L.dinosaurs, 'dino_id', 'name').map(o => `<option value="${o.v}">${esc(o.t)}</option>`).join('')}</select>
      <span class="spacer"></span><button id="addVet">+ New vet record</button></div><div id="list"></div>`;
  const load = async () => {
    const rows = await api('/api/vet-records' + ($('#fDino').value ? '?dino_id=' + $('#fDino').value : ''));
    $('#list').innerHTML = table(rows, [
      { label: 'Date', key: 'visit_date' }, { label: 'Dinosaur', key: 'dinosaur' }, { label: 'Vet', key: 'veterinarian' },
      { label: 'Diagnosis', key: 'diagnosis' }, { label: 'Treatment', key: 'treatment' }, { label: 'Severity', render: r => pill(r.severity) },
      { label: 'Outcome', key: 'outcome' }, { label: 'Cost', num: true, render: r => money(r.cost) }, { label: 'Follow-up', key: 'follow_up_date' }]);
  };
  $('#fDino').onchange = load;
  $('#addVet').onclick = () => openForm('New vet record', [
    { name: 'dino_id', label: 'Dinosaur', type: 'select', options: opts(L.dinosaurs, 'dino_id', 'name') },
    { name: 'vet_id', label: 'Veterinarian', type: 'select', options: opts(L.vets, 'staff_id', 'name') },
    { name: 'visit_date', label: 'Visit date', type: 'date', required: true, value: new Date().toISOString().slice(0, 10) },
    { name: 'diagnosis', label: 'Diagnosis', required: true },
    { name: 'treatment', label: 'Treatment', required: true },
    { name: 'severity', label: 'Severity', type: 'select', options: lit(['Routine', 'Minor', 'Serious', 'Critical']) },
    { name: 'outcome', label: 'Outcome', type: 'select', options: lit(['Recovered', 'Ongoing', 'Fatal']) },
    { name: 'cost', label: 'Cost', type: 'number', step: '0.01', value: 0 },
    { name: 'follow_up_date', label: 'Follow-up date (optional)', type: 'date' }
  ], async d => { await api('/api/vet-records', 'POST', d); refreshLookups(); toast('Record saved (health status updated by trigger)'); load(); });
  load();
};

screens.feeding = async () => {
  const rows = await api('/api/feeding');
  const total = rows.reduce((a, r) => a + r.total_cost, 0);
  view.innerHTML = `<div class="card"><h2>Daily feeding schedule <span class="muted">- estimated food cost per day: ${money(total)}</span></h2>` +
    table(rows, [
      { label: 'Time', key: 'meal_time' }, { label: 'Species', key: 'species' }, { label: 'Food', key: 'food_name' },
      { label: 'kg each', num: true, key: 'kg_per_dinosaur' }, { label: 'Dinosaurs', num: true, key: 'dinosaurs_fed' },
      { label: 'Total kg', num: true, key: 'total_kg' }, { label: 'Cost', num: true, render: r => money(r.total_cost) }]) + '</div>';
};

screens.bookings = async () => {
  const L = await ensureLookups();
  view.innerHTML = `<div class="toolbar">
      <select id="fStatus"><option value="">All bookings</option>${['Confirmed', 'Completed', 'Cancelled', 'No Show'].map(x => `<option>${x}</option>`).join('')}</select>
      <span class="spacer"></span><button id="addBooking">+ New booking</button></div><div id="list"></div>`;
  const load = async () => {
    const rows = await api('/api/bookings' + ($('#fStatus').value ? '?status=' + $('#fStatus').value : ''));
    $('#list').innerHTML = table(rows, [
      { label: '#', key: 'booking_id' }, { label: 'Visitor', key: 'visitor' }, { label: 'Visit date', key: 'visit_date' },
      { label: 'Tickets', render: r => `${r.num_tickets} × ${esc(r.ticket_type)}` }, { label: 'Total', num: true, render: r => money(r.total_amount) },
      { label: 'Attractions', render: r => esc(r.attractions || '-') }, { label: 'Status', render: r => pill(r.status) }
    ], r => `<button class="small ghost" data-st="${r.booking_id}">Status</button> <button class="small danger" data-del="${r.booking_id}">Delete</button>`);
    $('#list').querySelectorAll('[data-st]').forEach(b => b.onclick = () => {
      const r = rows.find(x => x.booking_id == b.dataset.st);
      openForm('Booking #' + r.booking_id + ' status', [{ name: 'status', label: 'Status', type: 'select', options: lit(['Confirmed', 'Completed', 'Cancelled', 'No Show']), value: r.status }],
        async d => { await api(`/api/bookings/${r.booking_id}/status`, 'PUT', d); toast('Updated'); load(); });
    });
    $('#list').querySelectorAll('[data-del]').forEach(b => b.onclick = async () => {
      if (!confirm('Delete this booking and its reservations?')) return;
      try { await api('/api/bookings/' + b.dataset.del, 'DELETE'); toast('Deleted'); load(); } catch (e) { alert(e.message); }
    });
  };
  $('#fStatus').onchange = load;
  $('#addBooking').onclick = () => {
    const attrOpts = '<option value="">- none -</option>' + L.attractions.map(a => `<option value="${a.attraction_id}">${esc(a.name)}</option>`).join('');
    const rows = [1, 2].map(i => `<div class="subrow"><select name="a${i}">${attrOpts}</select><input name="t${i}" type="time" value="1${i}:00"><input name="p${i}" type="number" min="1" placeholder="people"></div>`).join('');
    openForm('New booking', [
      { name: 'visitor_id', label: 'Visitor', type: 'select', options: opts(L.visitors, 'visitor_id', 'name') },
      { name: 'visit_date', label: 'Visit date', type: 'date', required: true },
      { name: 'ticket_type', label: 'Ticket type', type: 'select', options: lit(['Standard', 'Premium', 'VIP', 'Child', 'Senior']) },
      { name: 'num_tickets', label: 'Number of tickets (1-10)', type: 'number', value: 2, required: true }
    ], async d => {
      const attractions = [1, 2].filter(i => d['a' + i]).map(i => ({ attraction_id: d['a' + i], time: d['t' + i], participants: d['p' + i] || d.num_tickets }));
      await api('/api/bookings', 'POST', { visitor_id: d.visitor_id, visit_date: d.visit_date, ticket_type: d.ticket_type, num_tickets: d.num_tickets, attractions });
      toast('Booking saved (one transaction)'); load();
    }, `<div class="field"><label>Attractions (optional): attraction · time · participants</label>${rows}</div>`);
  };
  load();
};

screens.incidents = async () => {
  const L = await ensureLookups();
  view.innerHTML = `<div class="toolbar">
      <select id="fStatus"><option value="">All incidents</option>${['Open', 'Contained', 'Resolved'].map(x => `<option>${x}</option>`).join('')}</select>
      <span class="spacer"></span><button id="addInc">+ Report incident</button></div><div id="list"></div>`;
  const load = async () => {
    const rows = await api('/api/incidents' + ($('#fStatus').value ? '?status=' + $('#fStatus').value : ''));
    $('#list').innerHTML = table(rows, [
      { label: 'When', key: 'occurred_at' }, { label: 'Type', key: 'incident_type' }, { label: 'Severity', render: r => pill(r.severity) },
      { label: 'Enclosure', key: 'enclosure' }, { label: 'Description', key: 'description' }, { label: 'Dinosaurs', render: r => esc(r.dinosaurs || '-') },
      { label: 'Injuries', num: true, key: 'injuries' }, { label: 'Status', render: r => pill(r.status) }
    ], r => r.status === 'Resolved' ? '' : `<button class="small ghost" data-adv="${r.incident_id}">Update</button>`);
    $('#list').querySelectorAll('[data-adv]').forEach(b => b.onclick = () => openForm('Update incident status',
      [{ name: 'status', label: 'Status', type: 'select', options: lit(['Open', 'Contained', 'Resolved']) }],
      async d => { await api(`/api/incidents/${b.dataset.adv}/status`, 'PUT', d); toast('Updated'); load(); }));
  };
  $('#fStatus').onchange = load;
  $('#addInc').onclick = () => openForm('Report incident', [
    { name: 'incident_type', label: 'Type', type: 'select', options: lit(['Dinosaur Escape', 'Enclosure Breach', 'Visitor Injury', 'Staff Injury', 'Power Failure', 'Fire', 'Medical Emergency', 'Equipment Failure']) },
    { name: 'severity', label: 'Severity', type: 'select', options: lit(['Low', 'Medium', 'High', 'Critical']) },
    { name: 'occurred_at', label: 'When', type: 'datetime-local', required: true },
    { name: 'enclosure_id', label: 'Enclosure', type: 'select', options: opts(L.enclosures, 'enclosure_id', 'name') },
    { name: 'reported_by', label: 'Reported by', type: 'select', options: opts(L.staff, 'staff_id', 'name') },
    { name: 'description', label: 'Description', type: 'textarea', required: true },
    { name: 'injuries', label: 'Injuries', type: 'number', value: 0 },
    { name: 'dino_id', label: 'Dinosaur involved (optional)', type: 'select', optional: true, options: opts(L.dinosaurs, 'dino_id', 'name') },
    { name: 'involvement', label: 'Involvement', type: 'select', options: lit(['Escaped', 'Aggressor', 'Injured', 'Sedated']) }
  ], async d => { await api('/api/incidents', 'POST', d); toast('Incident recorded'); load(); });
  load();
};

screens.reports = async () => {
  const reports = [['revenue-by-month', 'Ticket revenue per month'], ['popular-attractions', 'Most popular attractions'],
    ['vet-cost-by-species', 'Medical cost per species'], ['food-stock', 'Food stock and days remaining'],
    ['incidents-by-type', 'Incidents by type'], ['family-tree', 'Family tree (breeding)']];
  view.innerHTML = `<div class="toolbar"><select id="rep">${reports.map(r => `<option value="${r[0]}">${r[1]}</option>`).join('')}</select></div><div id="list"></div>`;
  const load = async () => {
    const rows = await api('/api/reports/' + $('#rep').value);
    const cols = rows.length ? Object.keys(rows[0]).map(k => ({ label: k.replace(/_/g, ' '), key: k, num: typeof rows[0][k] === 'number' })) : [];
    $('#list').innerHTML = '<div class="card">' + table(rows, cols) + '</div>';
  };
  $('#rep').onchange = load; load();
};

// ---------- tab navigation ------------------------------------------------
async function show(tab) {
  document.querySelectorAll('#tabs button').forEach(b => b.classList.toggle('active', b.dataset.tab === tab));
  view.innerHTML = '<p class="muted">Loading…</p>';
  try { await screens[tab](); } catch (e) { view.innerHTML = `<p class="error">Could not load data: ${esc(e.message)}</p>`; }
}
$('#tabs').onclick = e => { if (e.target.dataset.tab) { location.hash = e.target.dataset.tab; } };
window.onhashchange = () => show(location.hash.slice(1) || 'dashboard');
show(location.hash.slice(1) || 'dashboard');
