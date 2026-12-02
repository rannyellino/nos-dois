import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { once } from 'node:events';
import { mkdir, mkdtemp, readFile, rm, rmdir, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { test } from 'node:test';
import { createCouplesServer } from './server.mjs';

async function start(options) {
  const server = await createCouplesServer(options);
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  const origin = `http://127.0.0.1:${server.address().port}`;
  return {
    origin,
    close: () => new Promise((resolve, reject) => {
      server.close(error => error ? reject(error) : resolve());
    }),
    async request(route, { method = 'GET', token, body } = {}) {
      const headers = {};
      if (token) headers.Authorization = `Bearer ${token}`;
      if (body !== undefined) headers['Content-Type'] = 'application/json';
      const response = await fetch(`${origin}${route}`, { method, headers, body: JSON.stringify(body) });
      return { status: response.status, data: await response.json() };
    },
  };
}

test('pareia o casal e mantém calendário, desafio diário e diário pessoal com o acesso correto', async context => {
  const folder = await mkdtemp(path.join(tmpdir(), 'entre-nos-teste-'));
  context.after(() => rm(folder, { recursive: true, force: true }));
  const dataPath = path.join(folder, 'data', 'private.json');
  const publicDir = path.join(folder, 'public');
  await mkdir(publicDir);
  await writeFile(path.join(publicDir, 'index.html'), '<title>Entre Nós</title>');
  await assert.rejects(createCouplesServer({ dataPath: path.join(publicDir, 'state.json'), publicDir }),
    /fora da pasta pública/u);
  let now = new Date('2026-12-02T02:15:00.000Z');
  const options = { dataPath, publicDir, clock: () => now };
  let app = await start(options);
  context.after(() => app.close());

  const page = await fetch(app.origin);
  assert.equal(page.status, 200);
  assert.equal(await page.text(), '<title>Entre Nós</title>');
  assert.equal((await app.request('/private.json')).status, 404);
  assert.equal((await app.request('/%2e%2e%2fdata%2fprivate.json')).status, 404);

  assert.equal((await app.request('/api/state')).status, 401);
  assert.equal((await app.request('/api/events', { method: 'POST', body: {} })).status, 401);
  assert.equal((await app.request('/api/individual-completions', {
    method: 'POST', body: { activityId: 'individual-1' },
  })).status, 401);
  assert.equal((await app.request('/api/spaces', { method: 'POST', body: { name: '  ' } })).status, 400);

  const created = await app.request('/api/spaces', { method: 'POST', body: { name: '  Júlia  ' } });
  assert.equal(created.status, 200);
  const { token: julia, state: juliaState } = created.data;
  const { id: juliaId } = juliaState.self;
  assert.equal(juliaState.self.name, 'Júlia');
  assert.equal(juliaState.today, '2026-12-01');
  assert.deepEqual(juliaState.members, [juliaState.self]);
  assert.match(juliaState.inviteCode, /^[A-Z2-9]{8}$/u);

  const completeIndividual = (token, activityId) =>
    app.request('/api/individual-completions', { method: 'POST', token, body: { activityId } });
  assert.deepEqual(juliaState.individualCompletions, []);
  assert.equal((await completeIndividual(julia, 'activity-1')).status, 400);
  assert.equal((await completeIndividual(julia, 'individual-2')).status, 409);
  const juliaIndividual = await completeIndividual(julia, 'individual-1');
  assert.equal(juliaIndividual.status, 200);
  assert.deepEqual(juliaIndividual.data.individualCompletions, [{ date: '2026-12-01', activityId: 'individual-1' }]);
  assert.deepEqual(juliaIndividual.data.completions, []);
  const duplicateIndividual = await completeIndividual(julia, 'individual-1');
  assert.deepEqual(duplicateIndividual.data.individualCompletions, juliaIndividual.data.individualCompletions);

  const attempts = await Promise.all(['Cris', 'Léo'].map(name => app.request('/api/join', {
    method: 'POST', body: { name, code: juliaState.inviteCode.toLowerCase() },
  })));
  assert.deepEqual(attempts.map(result => result.status).sort(), [200, 404]);
  const { token: partner, state: partnerState } = attempts.find(result => result.status === 200).data;
  assert.notEqual(partner, julia);
  assert.notEqual(partnerState.self.id, juliaId);
  assert.equal(partnerState.inviteCode, null);
  assert.deepEqual(partnerState.individualCompletions, []);
  assert.deepEqual(Object.keys(partnerState.members[0]).sort(), ['id', 'name']);
  const joined = await app.request('/api/state', { token: julia });
  assert.equal(joined.data.inviteCode, null);
  assert.deepEqual(joined.data.members, [juliaState.self, partnerState.self]);
  assert.deepEqual(joined.data.individualCompletions, juliaIndividual.data.individualCompletions);
  const partnerIndividual = await completeIndividual(partner, 'individual-1');
  assert.equal(partnerIndividual.status, 200);
  assert.deepEqual(partnerIndividual.data.individualCompletions, [{ date: '2026-12-01', activityId: 'individual-1' }]);
  assert.deepEqual(partnerIndividual.data.completions, []);

  assert.equal((await app.request('/api/completions', { method: 'POST', token: julia, body: { activityId: 'activity-2' } })).status, 409);
  const done = await app.request('/api/completions', { method: 'POST', token: julia, body: { activityId: 'activity-1' } });
  const duplicate = await app.request('/api/completions', { method: 'POST', token: partner, body: { activityId: 'activity-1' } });
  assert.deepEqual(done.data.completions, [{ date: '2026-12-01', activityId: 'activity-1', completedBy: juliaId }]);
  assert.deepEqual(duplicate.data.completions, done.data.completions);
  assert.equal((await app.request('/api/completions', { method: 'POST', token: julia, body: { activityId: 'activity-999' } })).status, 400);

  const invalidEvent = await app.request('/api/events', {
    method: 'POST', token: julia, body: { title: 'Jantar', date: '2026-02-30' },
  });
  assert.equal(invalidEvent.status, 400);
  const event = await app.request('/api/events', {
    method: 'POST', token: julia, body: { title: 'Jantar', date: '2026-12-10', time: '19:30', notes: 'Reservar mesa' },
  });
  const partnerWithEvent = await app.request('/api/state', { token: partner });
  assert.deepEqual(partnerWithEvent.data.events, event.data.events);
  assert.equal(event.data.events[0].createdBy, juliaId);

  const entry = await app.request('/api/journal', { method: 'POST', token: julia, body: { text: 'Meu diário' } });
  const [savedEntry] = entry.data.journal;
  assert.deepEqual(savedEntry, { id: savedEntry.id, text: 'Meu diário', date: '2026-12-01' });
  const partnerEntry = await app.request('/api/journal', { method: 'POST', token: partner, body: { text: 'Registro particular' } });
  assert.deepEqual(partnerEntry.data.journal.map(row => row.text), ['Registro particular']);
  assert.equal((await app.request(`/api/journal/${savedEntry.id}`, { method: 'DELETE', token: partner })).status, 404);
  assert.deepEqual((await app.request('/api/state', { token: julia })).data.journal, [savedEntry]);

  assert.ok(!(await readFile(dataPath, 'utf8')).includes(julia), 'o token em texto puro não deve ser gravado');
  await app.close();
  app = await start(options);
  const afterRestart = await app.request('/api/state', { token: julia });
  assert.deepEqual(afterRestart.data.journal, [savedEntry]);
  assert.deepEqual(afterRestart.data.events, event.data.events);
  assert.deepEqual(afterRestart.data.completions, done.data.completions);
  assert.deepEqual(afterRestart.data.individualCompletions, juliaIndividual.data.individualCompletions);

  now = new Date('2026-12-02T03:05:00.000Z');
  const nextDay = await app.request('/api/completions', { method: 'POST', token: partner, body: { activityId: 'activity-2' } });
  assert.equal(nextDay.data.today, '2026-12-02');
  assert.equal(nextDay.data.completions.length, 2);
  assert.deepEqual(nextDay.data.completions[1],
    { date: '2026-12-02', activityId: 'activity-2', completedBy: partnerState.self.id });
  const nextIndividual = await completeIndividual(partner, 'individual-2');
  assert.deepEqual(nextIndividual.data.individualCompletions, [
    { date: '2026-12-01', activityId: 'individual-1' },
    { date: '2026-12-02', activityId: 'individual-2' },
  ]);
  assert.deepEqual(nextIndividual.data.completions, nextDay.data.completions);
  assert.deepEqual((await app.request('/api/state', { token: julia })).data.individualCompletions,
    juliaIndividual.data.individualCompletions);

  now = new Date('2026-12-08T03:05:00.000Z');
  const laterChallenge = await app.request('/api/completions', { method: 'POST', token: partner, body: { activityId: 'activity-8' } });
  assert.equal(laterChallenge.status, 200);
  assert.deepEqual(laterChallenge.data.completions[2],
    { date: '2026-12-08', activityId: 'activity-8', completedBy: partnerState.self.id });
  const afterEventRemoval = await app.request(`/api/events/${event.data.events[0].id}`, { method: 'DELETE', token: partner });
  assert.deepEqual(afterEventRemoval.data.events, []);
  const afterDiaryRemoval = await app.request(`/api/journal/${savedEntry.id}`, { method: 'DELETE', token: julia });
  assert.deepEqual(afterDiaryRemoval.data.journal, []);
});

test('entrega recados somente à dupla e preserva a confirmação de leitura', async context => {
  const folder = await mkdtemp(path.join(tmpdir(), 'entre-nos-recados-'));
  const dataPath = path.join(folder, 'state.json');
  const sender = 'a'.repeat(43);
  const recipient = 'b'.repeat(43);
  const members = [
    { id: 'lia', name: 'Lia', tokenHash: createHash('sha256').update(sender).digest('hex') },
    { id: 'rafa', name: 'Rafa', tokenHash: createHash('sha256').update(recipient).digest('hex') },
  ];
  await writeFile(dataPath, JSON.stringify({
    version: 1,
    spaces: [{ members, inviteCode: null, completions: [], events: [], journal: [] }],
  }));

  let now = new Date('2026-12-02T02:15:00.000Z');
  const options = { dataPath, clock: () => now };
  let app = await start(options);
  context.after(async () => {
    await app?.close();
    await rm(dataPath, { force: true });
    await rmdir(folder);
  });

  const legacyState = await app.request('/api/state', { token: sender });
  assert.equal(legacyState.status, 200);
  assert.deepEqual(legacyState.data.messages, []);
  assert.deepEqual(legacyState.data.individualCompletions, []);

  const outsider = await app.request('/api/spaces', { method: 'POST', body: { name: 'Outro perfil' } });
  const outsiderToken = outsider.data.token;
  const note = { kind: 'affection', text: '  Adoro estar com você.\nVamos passear?  ' };
  assert.equal((await app.request('/api/messages', { method: 'POST', body: note })).status, 401);
  assert.equal((await app.request('/api/messages', { method: 'POST', token: outsiderToken, body: note })).status, 409);
  for (const invalid of [
    { ...note, kind: 'unknown' },
    { ...note, text: '   ' },
    { ...note, text: 'a'.repeat(281) },
  ]) {
    assert.equal((await app.request('/api/messages', { method: 'POST', token: sender, body: invalid })).status, 400);
  }

  const sent = await app.request('/api/messages', { method: 'POST', token: sender, body: note });
  assert.equal(sent.status, 200);
  const [message] = sent.data.messages;
  assert.deepEqual(message, {
    id: message.id,
    kind: 'affection',
    text: 'Adoro estar com você.\nVamos passear?',
    senderId: members[0].id,
    createdAt: now.toISOString(),
    readAt: null,
  });
  const received = await app.request('/api/state', { token: recipient });
  assert.deepEqual(received.data.messages, [message]);
  assert.deepEqual((await app.request('/api/state', { token: outsiderToken })).data.messages, []);

  const readRoute = `/api/messages/${message.id}/read`;
  assert.equal((await app.request(readRoute, { method: 'POST' })).status, 401);
  assert.equal((await app.request(readRoute, { method: 'POST', token: sender })).status, 404);
  assert.equal((await app.request(readRoute, { method: 'POST', token: outsiderToken })).status, 404);
  now = new Date('2026-12-02T02:16:00.000Z');
  const read = await app.request(readRoute, { method: 'POST', token: recipient });
  assert.equal(read.status, 200);
  assert.equal(read.data.messages[0].readAt, now.toISOString());
  now = new Date('2026-12-02T02:17:00.000Z');
  const repeated = await app.request(readRoute, { method: 'POST', token: recipient });
  assert.deepEqual(repeated.data.messages, read.data.messages);

  const reply = await app.request('/api/messages', {
    method: 'POST', token: recipient, body: { kind: 'encouragement', text: 'a'.repeat(280) },
  });
  assert.equal(reply.status, 200);
  assert.deepEqual(reply.data.messages.map(entry => entry.senderId), [members[1].id, members[0].id]);
  await app.close();
  app = undefined;
  app = await start(options);
  const afterRestart = await app.request('/api/state', { token: sender });
  assert.deepEqual(afterRestart.data.messages, reply.data.messages);
});
