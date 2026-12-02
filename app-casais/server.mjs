import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { mkdir, readFile, realpath, rename, rm, writeFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { activities, activityFor } from './public/activities.mjs';
import { individualChallengeFor, individualChallenges } from './public/individual-challenges.mjs';
import { maxMessageLength, messageKinds } from './public/message-kinds.mjs';

const projectDir = path.dirname(fileURLToPath(import.meta.url));
const defaultDataPath = path.join(projectDir, '.data', 'state.json');
const defaultPublicDir = path.join(projectDir, 'public');
const maxBodyBytes = 32 * 1024;
const inviteAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const activityIds = new Set(activities.map(activity => activity.id));
const individualActivityIds = new Set(individualChallenges.map(activity => activity.id));
const saoPauloDate = new Intl.DateTimeFormat('pt-BR', {
  timeZone: 'America/Sao_Paulo', year: 'numeric', month: '2-digit', day: '2-digit',
});

const mimeTypes = new Map([
  ['.html', 'text/html; charset=utf-8'],
  ['.css', 'text/css; charset=utf-8'],
  ['.js', 'text/javascript; charset=utf-8'],
  ['.mjs', 'text/javascript; charset=utf-8'],
  ['.json', 'application/json; charset=utf-8'],
  ['.webmanifest', 'application/manifest+json; charset=utf-8'],
  ['.png', 'image/png'], ['.jpg', 'image/jpeg'], ['.jpeg', 'image/jpeg'],
  ['.webp', 'image/webp'], ['.avif', 'image/avif'], ['.svg', 'image/svg+xml'],
  ['.ico', 'image/x-icon'], ['.woff2', 'font/woff2'],
]);

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

async function loadData(dataPath) {
  try {
    const data = JSON.parse(await readFile(dataPath, 'utf8'));
    if (data?.version !== 1 || !Array.isArray(data.spaces)) {
      throw new Error('O formato do arquivo de dados não é reconhecido.');
    }
    return data;
  } catch (error) {
    if (error.code === 'ENOENT') return { version: 1, spaces: [] };
    throw error;
  }
}

async function saveData(dataPath, data) {
  await mkdir(path.dirname(dataPath), { recursive: true, mode: 0o700 });
  const temporaryPath = `${dataPath}.${randomUUID()}.tmp`;
  try {
    await writeFile(temporaryPath, JSON.stringify(data), { flag: 'wx', mode: 0o600, flush: true });
    await rename(temporaryPath, dataPath);
  } catch (error) {
    await rm(temporaryPath, { force: true }).catch(() => {});
    throw error;
  }
}

function makeStorage(dataPath, initialData) {
  let data = initialData;
  let queue = Promise.resolve();

  return {
    async read(read) {
      await queue;
      return read(data);
    },

    update(change) {
      const result = queue.then(async () => {
        const next = structuredClone(data);
        const value = change(next);
        await saveData(dataPath, next);
        data = next;
        return value;
      });
      queue = result.catch(() => {});
      return result;
    },
  };
}

function writeJson(response, status, body) {
  const json = JSON.stringify(body);
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(json),
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
  });
  response.end(json);
}

async function readJson(request) {
  const chunks = [];
  let size = 0;
  for await (const chunk of request.iterator({ destroyOnReturn: false })) {
    size += chunk.length;
    if (size > maxBodyBytes) {
      request.resume();
      throw new HttpError(413, 'Os dados enviados são muito grandes.');
    }
    chunks.push(chunk);
  }

  try {
    const data = JSON.parse(Buffer.concat(chunks).toString('utf8'));
    if (data === null || typeof data !== 'object' || Array.isArray(data)) throw new Error();
    return data;
  } catch {
    throw new HttpError(400, 'Envie um objeto JSON válido.');
  }
}

function inputText(value, label, max, { optional = false, multiline = false } = {}) {
  if (optional && value === undefined) return '';
  const clean = typeof value === 'string' ? value.trim() : '';
  const invalid = multiline ? /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/u : /[\u0000-\u001F\u007F]/u;
  if (typeof value !== 'string' || (!optional && !clean) || clean.length > max || invalid.test(clean)) {
    const requirement = optional ? 'pode ter até' : 'deve ter de 1 a';
    throw new HttpError(400, `${label} ${requirement} ${max} caracteres válidos.`);
  }
  return clean;
}

function inputDate(value) {
  if (typeof value === 'string' && /^\d{4}-\d{2}-\d{2}$/u.test(value)) {
    const day = new Date(`${value}T00:00:00Z`);
    if (Number.isFinite(day.getTime()) && day.toISOString().slice(0, 10) === value) return value;
  }
  throw new HttpError(400, 'Informe uma data válida.');
}

function inputTime(value) {
  if (value === undefined || value === '') return '';
  if (typeof value !== 'string' || !/^(?:[01]\d|2[0-3]):[0-5]\d$/u.test(value)) {
    throw new HttpError(400, 'Informe um horário válido.');
  }
  return value;
}

function todayInSaoPaulo(date) {
  const fields = Object.fromEntries(saoPauloDate.formatToParts(date).map(part => [part.type, part.value]));
  return `${fields.year}-${fields.month}-${fields.day}`;
}

function tokenHash(token) {
  return createHash('sha256').update(token).digest('hex');
}

function registerMember(name) {
  const token = randomBytes(32).toString('base64url');
  return { token, member: { id: randomUUID(), name, tokenHash: tokenHash(token) } };
}

function inviteFor(spaces) {
  let code;
  do {
    code = Array.from(randomBytes(8), byte => inviteAlphabet[byte & 31]).join('');
  } while (spaces.some(space => (space.usedInvite ?? space.inviteCode) === code));
  return code;
}

function authenticate(data, authorization) {
  const token = /^Bearer ([A-Za-z0-9_-]{43})$/iu.exec(authorization ?? '')?.[1];
  if (token) {
    const digest = tokenHash(token);
    for (const space of data.spaces) {
      const member = space.members.find(candidate => candidate.tokenHash === digest);
      if (member) return { space, member };
    }
  }
  throw new HttpError(401, 'Sua sessão é inválida ou expirou.');
}

function stateFor(space, member, today) {
  return {
    self: { id: member.id, name: member.name },
    members: space.members.map(({ id, name }) => ({ id, name })),
    inviteCode: space.inviteCode,
    today,
    completions: space.completions,
    individualCompletions: member.individualCompletions ?? [],
    events: [...space.events].sort((first, second) =>
      first.date.localeCompare(second.date) || first.time.localeCompare(second.time)),
    journal: space.journal.filter(entry => entry.ownerId === member.id)
      .map(({ id, text, date }) => ({ id, text, date })),
    messages: space.messages ?? [],
  };
}

async function handleApi(request, pathname, storage, clock) {
  const method = request.method;
  if (method === 'POST' && pathname === '/api/spaces') {
    const { name } = await readJson(request);
    const { member, token } = registerMember(inputText(name, 'O nome', 60));
    return storage.update(data => {
      const space = {
        members: [member], inviteCode: inviteFor(data.spaces), completions: [], events: [], journal: [], messages: [],
      };
      data.spaces.push(space);
      return { token, state: stateFor(space, member, todayInSaoPaulo(clock())) };
    });
  }

  if (method === 'POST' && pathname === '/api/join') {
    const body = await readJson(request);
    const name = inputText(body.name, 'O nome', 60);
    const code = typeof body.code === 'string' ? body.code.toUpperCase().replace(/[\s-]+/gu, '') : '';
    if (!/^[A-Z2-9]{8}$/u.test(code)) throw new HttpError(400, 'Informe um código de convite válido.');
    return storage.update(data => {
      const space = data.spaces.find(candidate => candidate.inviteCode === code);
      if (!space || space.members.length !== 1) throw new HttpError(404, 'Convite inválido ou já utilizado.');
      const { member, token } = registerMember(name);
      space.members.push(member);
      space.usedInvite = space.inviteCode;
      space.inviteCode = null;
      return { token, state: stateFor(space, member, todayInSaoPaulo(clock())) };
    });
  }

  const authorization = request.headers.authorization;
  if (method === 'GET' && pathname === '/api/state') {
    return storage.read(data => {
      const { space, member } = authenticate(data, authorization);
      return stateFor(space, member, todayInSaoPaulo(clock()));
    });
  }

  const collection = /^\/api\/(completions|individual-completions|events|journal|messages)$/u.exec(pathname)?.[1];
  const messageRead = /^\/api\/messages\/([\w-]+)\/read$/u.exec(pathname);
  const deletion = /^\/api\/(events|journal)\/([\w-]+)$/u.exec(pathname);
  if (method === 'POST' && messageRead) {
    return storage.update(data => {
      const { space, member } = authenticate(data, authorization);
      const [, id] = messageRead;
      const message = space.messages?.find(entry => entry.id === id && entry.senderId !== member.id);
      if (!message) throw new HttpError(404, 'Recado não encontrado.');
      const now = clock();
      message.readAt ??= now.toISOString();
      return stateFor(space, member, todayInSaoPaulo(now));
    });
  }

  if (method === 'POST' && collection) {
    const body = await readJson(request);
    return storage.update(data => {
      const { space, member } = authenticate(data, authorization);
      const now = clock();
      const today = todayInSaoPaulo(now);
      addRecord(space, member, today, collection, body, now);
      return stateFor(space, member, today);
    });
  }

  if (method === 'DELETE' && deletion) {
    return storage.update(data => {
      const { space, member } = authenticate(data, authorization);
      const [, records, id] = deletion;
      const index = space[records].findIndex(entry =>
        entry.id === id && (records === 'events' || entry.ownerId === member.id));
      if (index < 0) throw new HttpError(404, 'Registro não encontrado.');
      space[records].splice(index, 1);
      return stateFor(space, member, todayInSaoPaulo(clock()));
    });
  }

  throw new HttpError(404, 'Rota não encontrada.');
}

function addRecord(space, member, today, collection, body, now) {
  if (collection === 'completions') {
    if (!activityIds.has(body.activityId)) {
      throw new HttpError(400, 'Desafio não encontrado.');
    }
    completeChallenge(space.completions,
      { date: today, activityId: body.activityId, completedBy: member.id }, activityFor(today));
    return;
  }

  if (collection === 'individual-completions') {
    if (!individualActivityIds.has(body.activityId)) {
      throw new HttpError(400, 'Desafio individual não encontrado.');
    }
    completeChallenge(member.individualCompletions ??= [],
      { date: today, activityId: body.activityId }, individualChallengeFor(today));
    return;
  }

  if (collection === 'events') {
    space.events.push({
      id: randomUUID(),
      title: inputText(body.title, 'O título', 100),
      date: inputDate(body.date),
      time: inputTime(body.time),
      notes: inputText(body.notes, 'As anotações', 1000, { optional: true, multiline: true }),
      createdBy: member.id,
    });
    return;
  }

  if (collection === 'messages') {
    if (space.members.length !== 2) throw new HttpError(409, 'Conecte sua dupla antes de enviar um recado.');
    if (!messageKinds.has(body.kind)) throw new HttpError(400, 'Informe um tipo de recado válido.');
    const text = inputText(body.text, 'O recado', maxMessageLength, { multiline: true });
    (space.messages ??= []).unshift({
      id: randomUUID(),
      kind: body.kind,
      text,
      senderId: member.id,
      createdAt: now.toISOString(),
      readAt: null,
    });
    return;
  }

  space.journal.unshift({
    id: randomUUID(),
    text: inputText(body.text, 'O texto', 5000, { multiline: true }),
    date: today,
    ownerId: member.id,
  });
}

function completeChallenge(completions, completion, challenge) {
  if (completions.some(entry => entry.date === completion.date)) return;
  if (completion.activityId !== challenge.id) {
    throw new HttpError(409, 'O desafio do dia mudou. Tente novamente em instantes.');
  }
  completions.push(completion);
}

function isWithin(directory, file) {
  const relative = path.relative(directory, file);
  return relative !== '' && !relative.startsWith(`..${path.sep}`) && relative !== '..' && !path.isAbsolute(relative);
}

async function serveStatic(request, response, pathname, publicDir) {
  if (request.method !== 'GET' && request.method !== 'HEAD') {
    throw new HttpError(405, 'Método não permitido.');
  }
  const name = pathname === '/' ? '/index.html' : pathname;
  if (name.includes('\\') || name.includes('\0') || name.split('/').some(part => part.startsWith('.'))) {
    throw new HttpError(404, 'Arquivo não encontrado.');
  }

  try {
    const root = await realpath(publicDir);
    const candidate = path.resolve(root, `.${name}`);
    if (!isWithin(root, candidate)) throw new HttpError(404, 'Arquivo não encontrado.');
    const file = await realpath(candidate);
    if (!isWithin(root, file)) throw new HttpError(404, 'Arquivo não encontrado.');
    const body = await readFile(file);
    response.writeHead(200, {
      'Content-Type': mimeTypes.get(path.extname(file).toLowerCase()) ?? 'application/octet-stream',
      'Content-Length': body.length,
      'Cache-Control': 'no-cache',
      'X-Content-Type-Options': 'nosniff',
    });
    response.end(request.method === 'HEAD' ? undefined : body);
  } catch (error) {
    if (['ENOENT', 'ENOTDIR', 'EISDIR'].includes(error.code)) {
      throw new HttpError(404, 'Arquivo não encontrado.');
    }
    throw error;
  }
}

export async function createCouplesServer({
  dataPath = process.env.COUPLES_DATA_PATH || defaultDataPath,
  publicDir = defaultPublicDir,
  clock = () => new Date(),
} = {}) {
  const storagePath = path.resolve(dataPath);
  const staticRoot = path.resolve(publicDir);
  if (storagePath === staticRoot || isWithin(staticRoot, storagePath)) {
    throw new Error('O arquivo de dados precisa ficar fora da pasta pública.');
  }
  const storage = makeStorage(storagePath, await loadData(storagePath));
  return createServer(async (request, response) => {
    try {
      let pathname;
      try {
        pathname = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
      } catch {
        throw new HttpError(400, 'Endereço inválido.');
      }
      if (pathname === '/api' || pathname.startsWith('/api/')) {
        const result = await handleApi(request, pathname, storage, clock);
        writeJson(response, 200, result);
      } else {
        await serveStatic(request, response, pathname, staticRoot);
      }
    } catch (error) {
      if (error instanceof HttpError) writeJson(response, error.status, { error: error.message });
      else {
        console.error(error);
        writeJson(response, 500, { error: 'Não foi possível concluir a operação.' });
      }
    }
  });
}

if (import.meta.main) {
  const host = process.env.HOST || '127.0.0.1';
  const port = Number(process.env.PORT || 4173);
  const server = await createCouplesServer();
  server.listen(port, host, () => console.log(`Entre Nós disponível em http://${host}:${server.address().port}`));
}
