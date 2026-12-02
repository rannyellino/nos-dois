import { activities, activityFor } from './activities.mjs';
import { individualChallengeFor } from './individual-challenges.mjs';
import { maxMessageLength, messageKinds } from './message-kinds.mjs';

const timeZone = 'America/Sao_Paulo';
const dayInMilliseconds = 86_400_000;
const storageKey = 'entre-nos-token';
const dateFormatter = new Intl.DateTimeFormat('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' });
const longDateFormatter = new Intl.DateTimeFormat('pt-BR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' });
const localDateFormatter = new Intl.DateTimeFormat('sv-SE', { timeZone, year: 'numeric', month: '2-digit', day: '2-digit' });
const messageDateFormatter = new Intl.DateTimeFormat('pt-BR', { timeZone, dateStyle: 'short', timeStyle: 'short' });
const $ = (selector) => document.querySelector(selector);

let token;
try { token = localStorage.getItem(storageKey); } catch { token = null; }
let state = null;
let activeView = 'home';
let mutationPending = false;
let syncPending = false;
let stateVersion = 0;
let noticeTimer;
let inviteSyncTimer;
let unreadMessageIds = new Set();

function today() {
  return state?.today ?? localDateFormatter.format(new Date());
}

function shiftDate(date, days) {
  return new Date(Date.parse(date) + days * dayInMilliseconds).toISOString().slice(0, 10);
}

function formatDate(date, formatter = dateFormatter) {
  const parsed = new Date(date);
  return Number.isNaN(parsed.getTime()) ? '' : formatter.format(parsed);
}

function element(tag, className, text) {
  const item = document.createElement(tag);
  if (className) item.className = className;
  if (text) item.textContent = text;
  return item;
}

function notify(text) {
  const notice = $('#notice');
  clearTimeout(noticeTimer);
  notice.textContent = text;
  notice.hidden = false;
  noticeTimer = setTimeout(() => { notice.hidden = true; }, 5500);
}

async function request(path, method = 'GET', data) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (data) headers['Content-Type'] = 'application/json';
  const response = await fetch(`/api${path}`, {
    method, headers, body: data ? JSON.stringify(data) : undefined,
  });
  const result = await response.json();
  if (!response.ok) {
    const error = new Error(result.error || 'Não foi possível concluir a ação.');
    error.status = response.status;
    throw error;
  }
  return result;
}

function saveSession(session) {
  token = session.token;
  state = session.state;
  try { localStorage.setItem(storageKey, token); } catch { /* Session remains available in this tab. */ }
}

function clearSession() {
  token = null;
  state = null;
  $('#message-form').reset();
  $('#message-dialog').close();
  try { localStorage.removeItem(storageKey); } catch { /* Storage may be disabled. */ }
}

function showView(name) {
  if (!['home', 'agenda', 'messages', 'journal'].includes(name)) return;
  activeView = name;
  for (const screen of document.querySelectorAll('[data-screen]')) screen.hidden = screen.dataset.screen !== name;
  for (const tab of document.querySelectorAll('[data-view]')) {
    if (tab.dataset.view === name) tab.setAttribute('aria-current', 'page');
    else tab.removeAttribute('aria-current');
  }
}

function render() {
  const date = today();
  const activity = activityFor(date);
  const completedDates = new Set((state?.completions ?? []).map(completion => completion.date));
  const completedToday = completedDates.has(date);
  const partner = state?.members.find(member => member.id !== state.self.id);
  const greeting = state ? `Olá, ${state.self.name}.` : 'Um tempo para vocês.';
  $('#greeting').textContent = greeting;
  $('#date-label').textContent = formatDate(date, longDateFormatter);
  $('#activity-title').textContent = activity.title;
  $('#activity-description').textContent = activity.description;
  $('#activity-duration').textContent = activity.duration;
  const complete = $('#complete-activity');
  complete.querySelector('[data-completion-label]').textContent = completedToday ? 'Desafio concluído' : 'Concluir em dupla';
  complete.disabled = completedToday;
  $('#diamond-count').textContent = (completedDates.size * 10).toLocaleString('pt-BR');
  $('#streak-count').textContent = String(streak(completedDates, date));
  renderPairing(partner);
  renderWeek(completedDates, date);
  renderIndividualChallenge(date);
  renderMessages(partner);
  renderEvents(date);
  renderJournal();
}

function renderIndividualChallenge(date) {
  const challenge = individualChallengeFor(date);
  const completedDates = new Set((state?.individualCompletions ?? []).map(completion => completion.date));
  const completed = completedDates.has(date);
  const days = streak(completedDates, date);
  $('#individual-title').textContent = challenge.title;
  $('#individual-description').textContent = challenge.description;
  $('#individual-duration').textContent = challenge.duration;
  const button = $('#complete-individual');
  button.querySelector('[data-completion-label]').textContent = completed ? 'Meu desafio concluído' : 'Concluir meu desafio';
  button.disabled = completed;
  const progress = $('#individual-streak');
  progress.textContent = days === 1 ? 'Sua sequência: 1 dia' : `Sua sequência: ${days} dias`;
  progress.hidden = !state;
}

function renderPairing(partner) {
  const inviteCode = state?.inviteCode;
  $('#pairing-status').textContent = partner ? `Com ${partner.name}` : state ? 'Convite pendente' : '';
  $('#open-auth').hidden = Boolean(state);
  $('#invite-trigger').hidden = !inviteCode;
  $('#invite-code').textContent = inviteCode ?? '';

  if (inviteCode) {
    inviteSyncTimer ??= setInterval(() => { void sync(); }, 2_000);
  } else if (inviteSyncTimer !== undefined) {
    clearInterval(inviteSyncTimer);
    inviteSyncTimer = undefined;
    $('#invite-dialog').close();
    if (partner) notify('Vocês estão conectados.');
  }
}

function streak(dates, date) {
  let cursor = dates.has(date) ? date : shiftDate(date, -1);
  let run = 0;
  while (dates.has(cursor)) {
    run++;
    cursor = shiftDate(cursor, -1);
  }
  return run;
}

function renderWeek(dates, date) {
  const monday = shiftDate(date, -((new Date(date).getUTCDay() + 6) % 7));
  const labels = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  $('#week-list').replaceChildren(...labels.map((label, index) => {
    const day = shiftDate(monday, index);
    const done = dates.has(day);
    const item = element('li', 'week-day');
    item.classList.toggle('is-today', day === date);
    item.classList.toggle('is-complete', done);
    item.setAttribute('aria-label', `${formatDate(day, longDateFormatter)}${done ? ', concluído' : ''}`);
    item.append(element('span', 'week-day-mark', done ? '✓' : String(Number(day.slice(-2)))), element('span', 'week-day-label', label));
    return item;
  }));
}

function emptyState(title, description) {
  const empty = element('li', 'empty-state');
  empty.append(element('p', 'empty-state-title', title), element('p', 'empty-state-description', description));
  return empty;
}

function listRow(icon, title, detail) {
  const row = element('li', 'list-row');
  const marker = element('span', 'list-row-icon', icon);
  marker.setAttribute('aria-hidden', 'true');
  const content = element('div', 'list-row-main');
  content.append(element('p', 'list-row-title', title), element('p', 'list-row-detail', detail));
  row.append(marker, content);
  return row;
}

function addRemoval(row, label, path, message) {
  const remove = element('button', 'list-row-action', 'Excluir');
  remove.type = 'button';
  remove.setAttribute('aria-label', label);
  remove.addEventListener('click', () => {
    if (window.confirm(`${label}?`)) mutate(() => request(path, 'DELETE'), message, remove);
  });
  row.append(remove);
}

function eventRow(event, editable) {
  const detail = [formatDate(event.date), event.time && `às ${event.time}`, event.notes].filter(Boolean).join(' · ');
  const row = listRow(event.date.slice(-2), event.title, detail);
  if (editable) addRemoval(row, `Excluir o compromisso ${event.title}`, `/events/${encodeURIComponent(event.id)}`, 'Compromisso excluído.');
  return row;
}

function renderEvents(date) {
  const events = [...(state?.events ?? [])].sort((left, right) =>
    `${left.date} ${left.time || ''}`.localeCompare(`${right.date} ${right.time || ''}`));
  const next = events.filter(event => event.date >= date).slice(0, 3);
  const upcoming = $('#upcoming-events');
  const all = $('#events-list');
  upcoming.replaceChildren(...(next.length ? next.map(event => eventRow(event, false)) :
    [emptyState('Nada marcado por enquanto.', 'Os próximos compromissos de vocês aparecem aqui.')]));
  all.replaceChildren(...(events.length ? events.map(event => eventRow(event, true)) :
    [emptyState('A agenda está vazia.', 'Usem este espaço para combinar tarefas e compromissos.')]));
}

function renderJournal() {
  const entries = [...(state?.journal ?? [])].reverse();
  $('#journal-list').replaceChildren(...(entries.length ? entries.map(entry => {
    const row = listRow('✎', formatDate(entry.date), entry.text);
    addRemoval(row, 'Excluir esta anotação', `/journal/${encodeURIComponent(entry.id)}`, 'Anotação excluída.');
    return row;
  }) : [emptyState('Ainda sem anotações.', 'Comece com algo que você queira guardar sobre o seu dia.') ]));
}

function messageRow(message, self, partner) {
  const incoming = message.senderId !== self.id;
  const unread = incoming && !message.readAt;
  const row = element('li', 'list-row message-row');
  row.classList.toggle('message-row--unread', unread);
  const content = element('div', 'list-row-main');
  const meta = element('div', 'message-meta');
  const sentAt = element('time', null, formatDate(message.createdAt, messageDateFormatter));
  sentAt.dateTime = message.createdAt;
  const sender = incoming ? partner.name : 'Você';
  meta.append(element('p', 'list-row-title', `${sender} · ${messageKinds.get(message.kind)}`), sentAt);
  content.append(meta, element('p', 'message-text', message.text));
  row.append(content);
  if (unread) {
    const read = element('button', 'list-row-action', 'Marcar como lido');
    read.type = 'button';
    read.addEventListener('click', () => {
      void mutate(() => request(`/messages/${encodeURIComponent(message.id)}/read`, 'POST'), null, read);
    });
    row.append(read);
  }
  return row;
}

function renderMessages(partner) {
  const messages = state?.messages ?? [];
  const unread = messages.filter(message => message.senderId === partner?.id && !message.readAt);
  const newlyReceived = unread.filter(message => !unreadMessageIds.has(message.id));
  unreadMessageIds = new Set(unread.map(message => message.id));
  for (const badge of document.querySelectorAll('[data-unread-messages]')) {
    badge.textContent = unread.length > 99 ? '99+' : String(unread.length);
    badge.hidden = unread.length === 0;
    const label = unread.length === 1 ? '1 recado não lido' : `${unread.length} recados não lidos`;
    badge.closest('button').setAttribute('aria-label', unread.length ? `Recados, ${label}` : 'Recados');
  }

  $('#new-message').hidden = !partner;
  $('#message-history').hidden = !partner;
  $('#messages-unavailable').hidden = Boolean(partner);
  const rows = partner && messages.length
    ? messages.map(message => messageRow(message, state.self, partner))
    : [emptyState('Ainda sem recados.', 'As mensagens enviadas e recebidas aparecem aqui.')];
  $('#messages-list').replaceChildren(...rows);
  if (newlyReceived.length) {
    const announcement = newlyReceived.length === 1 ? 'enviou um recado' : `enviou ${newlyReceived.length} recados`;
    notify(`${partner.name} ${announcement}. ${newlyReceived[0].text}`);
  }
}

function openDialog(selector) {
  const dialog = $(selector);
  if (!dialog.open) dialog.showModal();
}

function requireSession(action) {
  if (state) action();
  else openDialog('#auth-dialog');
}

async function mutate(operation, message, button, handle = (updated) => { state = updated; }) {
  if (mutationPending) return;
  mutationPending = true;
  stateVersion++;
  const form = button?.closest('form');
  form?.querySelector('.form-error')?.remove();
  if (button) button.disabled = true;
  let changed = false;
  try {
    handle(await operation());
    changed = true;
  } catch (error) {
    if (error.status === 401 && token) { clearSession(); render(); }
    if (form?.closest('dialog')?.open) {
      const inline = element('p', 'form-error', error.message);
      inline.setAttribute('role', 'alert');
      form.append(inline);
    } else {
      notify(error.message);
    }
  } finally {
    mutationPending = false;
    if (button?.isConnected) button.disabled = false;
  }
  if (!changed) return;
  render();
  if (message) notify(message);
}

async function sync(showErrors = false) {
  if (!token || mutationPending || syncPending) return;
  syncPending = true;
  const version = ++stateVersion;
  try {
    const updated = await request('/state');
    if (version !== stateVersion) return;
    if (JSON.stringify(state) === JSON.stringify(updated)) return;
    state = updated;
    render();
  } catch (error) {
    if (version !== stateVersion) return;
    if (error.status === 401) { clearSession(); render(); }
    if (showErrors) notify(error.message);
  } finally {
    syncPending = false;
  }
}

for (const tab of document.querySelectorAll('[data-view]')) {
  tab.addEventListener('click', () => {
    if (activeView === tab.dataset.view) return;
    showView(tab.dataset.view);
    if (window.scrollY > 0) window.scrollTo(0, 0);
  });
}
for (const trigger of document.querySelectorAll('[data-close-dialog]')) {
  trigger.addEventListener('click', () => trigger.closest('dialog')?.close());
}

$('#open-auth').addEventListener('click', () => openDialog('#auth-dialog'));
$('#invite-trigger').addEventListener('click', () => openDialog('#invite-dialog'));
$('#copy-code').addEventListener('click', async () => {
  const code = state?.inviteCode;
  if (!code) return;
  const description = $('#invite-description');
  try {
    await navigator.clipboard.writeText(code);
    if (description) description.textContent = 'Código copiado. Envie para a outra pessoa.';
    else notify('Código copiado.');
  } catch {
    const range = document.createRange();
    range.selectNodeContents($('#invite-code'));
    const selection = window.getSelection();
    selection?.removeAllRanges();
    selection?.addRange(range);
    if (description) description.textContent = 'O código está selecionado. Use a opção de copiar do seu dispositivo.';
  }
});

for (const [selector, path, message] of [
  ['#auth-create', '/spaces', 'Espaço criado.'],
  ['#auth-join', '/join', 'Vocês estão conectados.'],
]) {
  $(selector).addEventListener('submit', (event) => {
    event.preventDefault();
    const form = event.currentTarget;
    const values = Object.fromEntries(new FormData(form));
    mutate(() => request(path, 'POST', values), message, event.submitter, (session) => {
      saveSession(session);
      form.reset();
      $('#auth-dialog').close();
      if (session.state.inviteCode) openDialog('#invite-dialog');
    });
  });
}

$('#complete-activity').addEventListener('click', () => requireSession(() => {
  const activity = activityFor(today());
  mutate(() => request('/completions', 'POST', { activityId: activity.id }), 'Desafio concluído. +10 diamantes!', $('#complete-activity'));
}));

$('#complete-individual').addEventListener('click', () => requireSession(() => {
  const challenge = individualChallengeFor(today());
  void mutate(() => request('/individual-completions', 'POST', { activityId: challenge.id }),
    'Seu desafio individual foi concluído.', $('#complete-individual'));
}));

$('#new-event').addEventListener('click', () => requireSession(() => {
  const dateInput = $('#event-form [name="date"]');
  if (!dateInput.value) dateInput.value = today();
  openDialog('#event-dialog');
}));
$('#new-note').addEventListener('click', () => requireSession(() => openDialog('#journal-dialog')));
$('#new-message').addEventListener('click', () => openDialog('#message-dialog'));

for (const [selector, dialog, path, message] of [
  ['#event-form', '#event-dialog', '/events', 'Compromisso adicionado à agenda.'],
  ['#journal-form', '#journal-dialog', '/journal', 'Anotação salva no seu diário.'],
  ['#message-form', '#message-dialog', '/messages', 'Recado enviado.'],
]) {
  $(selector).addEventListener('submit', (event) => {
    event.preventDefault();
    const form = event.currentTarget;
    const values = Object.fromEntries(new FormData(form));
    mutate(() => request(path, 'POST', values), message, event.submitter, (updated) => {
      state = updated;
      form.reset();
      $(dialog).close();
    });
  });
}

const messageKindSelect = $('#message-form [name="kind"]');
for (const [kind, label] of messageKinds) {
  const option = element('option', null, label);
  option.value = kind;
  messageKindSelect.append(option);
}
$('#message-form [name="text"]').maxLength = maxMessageLength;
$('#duo-library-title').textContent = `Ver os ${activities.length} desafios em dupla`;
$('#duo-challenge-list').replaceChildren(...activities.map(challenge => {
  const row = element('li', 'list-row');
  const content = element('div', 'list-row-main');
  content.append(element('p', 'list-row-title', challenge.title), element('p', 'list-row-detail', challenge.description));
  row.append(content, element('span', 'challenge-duration', challenge.duration));
  return row;
}));

showView('home');
render();
void sync(true);
window.addEventListener('focus', () => { void sync(); });
setInterval(() => {
  if (document.visibilityState === 'visible' && !state?.inviteCode) {
    if (token) void sync();
    else render();
  }
}, 4_000);
