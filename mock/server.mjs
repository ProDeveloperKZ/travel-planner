import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const dbPath = path.join(__dirname, 'db.json');
const port = Number(process.env.PORT ?? 3000);

function readDb() {
  return JSON.parse(fs.readFileSync(dbPath, 'utf8'));
}

function writeDb(data) {
  fs.writeFileSync(dbPath, JSON.stringify(data, null, 2) + '\n');
}

function sendJson(res, status, payload) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  });
  res.end(payload === undefined ? '' : JSON.stringify(payload, null, 2));
}

async function readBody(req) {
  const chunks = [];
  for await (const chunk of req) chunks.push(chunk);
  return chunks.length ? JSON.parse(Buffer.concat(chunks).toString('utf8')) : {};
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    sendJson(res, 204);
    return;
  }

  const url = new URL(req.url ?? '/', `http://localhost:${port}`);
  const failStatus = Number(url.searchParams.get('fail') ?? 0);
  if (failStatus >= 400) {
    sendJson(res, failStatus, { error: `Simulated HTTP ${failStatus}` });
    return;
  }

  const parts = url.pathname.split('/').filter(Boolean);
  if (parts[0] !== 'trips') {
    sendJson(res, 404, { error: 'Not found' });
    return;
  }

  const db = readDb();
  const trips = db.trips ?? [];
  const id = parts[1];

  if (req.method === 'GET' && !id) {
    sendJson(res, 200, trips);
    return;
  }
  if (req.method === 'GET' && id) {
    const trip = trips.find((t) => String(t.id) === String(id));
    if (!trip) return sendJson(res, 404, { error: `Trip ${id} not found` });
    return sendJson(res, 200, trip);
  }
  if (req.method === 'POST' && !id) {
    const body = await readBody(req);
    const nextId = String(
      trips.reduce((max, t) => Math.max(max, Number(t.id) || 0), 0) + 1,
    );
    const created = { ...body, id: nextId };
    trips.push(created);
    writeDb({ ...db, trips });
    return sendJson(res, 201, created);
  }
  if (req.method === 'PUT' && id) {
    const idx = trips.findIndex((t) => String(t.id) === String(id));
    if (idx === -1) return sendJson(res, 404, { error: `Trip ${id} not found` });
    const body = await readBody(req);
    const updated = { ...trips[idx], ...body, id: String(id) };
    trips[idx] = updated;
    writeDb({ ...db, trips });
    return sendJson(res, 200, updated);
  }
  if (req.method === 'DELETE' && id) {
    const idx = trips.findIndex((t) => String(t.id) === String(id));
    if (idx === -1) return sendJson(res, 404, { error: `Trip ${id} not found` });
    const [removed] = trips.splice(idx, 1);
    writeDb({ ...db, trips });
    return sendJson(res, 200, removed);
  }
  sendJson(res, 405, { error: 'Method not allowed' });
});

server.listen(port, '0.0.0.0', () => {
  console.log(`Travel Planner mock CRUD server listening on http://localhost:${port}`);
});
