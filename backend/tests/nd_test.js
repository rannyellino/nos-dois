// Testes das funções puras de pb_hooks/lib/nd.js. Uso (de backend/): node --test tests/
const test = require("node:test");
const assert = require("node:assert");
const nd = require("../pb_hooks/lib/nd.js");

// 2026-12-01 é terça-feira.
const TODAY = "2026-12-01";

test("casal novo: 0 diamantes, 0 dias, semana sem marca", () => {
  const r = nd.rhythmFrom([], TODAY);
  assert.strictEqual(r.diamonds, 0);
  assert.strictEqual(r.streak, 0);
  assert.ok(r.week.every((d) => !d.done));
});

test("primeiro dia concluído vale 10", () => {
  assert.strictEqual(nd.rhythmFrom([TODAY], TODAY).diamonds, 10);
});

test("o mesmo dia não conta duas vezes", () => {
  assert.strictEqual(nd.rhythmFrom([TODAY, TODAY], TODAY).diamonds, 10);
});

test("sequência que inclui hoje", () => {
  assert.strictEqual(nd.rhythmFrom(["2026-11-29", "2026-11-30", TODAY], TODAY).streak, 3);
});

test("hoje em aberto mantém a sequência até ontem", () => {
  assert.strictEqual(nd.rhythmFrom(["2026-11-29", "2026-11-30"], TODAY).streak, 2);
});

test("um dia perdido zera", () => {
  const r = nd.rhythmFrom(["2026-11-29"], TODAY);
  assert.strictEqual(r.streak, 0);
  assert.strictEqual(r.diamonds, 10);
});

test("sequência atravessa a virada do mês", () => {
  assert.strictEqual(nd.rhythmFrom(["2026-11-30", TODAY], TODAY).streak, 2);
});

test("semana de segunda a domingo com hoje e o concluído marcados", () => {
  const r = nd.rhythmFrom([TODAY], TODAY);
  assert.deepStrictEqual(r.week.map((d) => d.day), [30, 1, 2, 3, 4, 5, 6]);
  assert.deepStrictEqual(r.week.map((d) => d.done), [false, true, false, false, false, false, false]);
  assert.deepStrictEqual(r.week.map((d) => d.today), [false, true, false, false, false, false, false]);
});

test("domingo fica no fim da semana dele", () => {
  const r = nd.rhythmFrom([], "2026-12-06");
  assert.strictEqual(r.week[0].date, "2026-11-30");
  assert.strictEqual(r.week[6].today, true);
});

// Registro falso com a mesma API mínima do PocketBase.
function fakeRecord(id, fields) {
  return { id: id, getString: (k) => String(fields[k] ?? ""), getInt: (k) => fields[k] ?? 0 };
}

test("sugestão com foto traz o caminho; sem foto traz vazio", () => {
  const ca = fakeRecord("ca1", { date: TODAY, slot: "activity", status: "pending" });
  const withImage = nd.serializeCoupleActivity(ca, fakeRecord("a1", { title: "T", image: "f_abc.webp" }));
  const without = nd.serializeCoupleActivity(ca, fakeRecord("a2", { title: "T" }));
  assert.strictEqual(withImage.activity.image, "/api/files/activities/a1/f_abc.webp");
  assert.strictEqual(without.activity.image, "");
});
