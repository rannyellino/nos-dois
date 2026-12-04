/// <reference path="../pb_data/types.d.ts" />

// GET /api/nd/rhythm -> diamantes, dias seguidos e semana do casal de quem pede (só a atividade do dia conta).
routerAdd("GET", "/api/nd/rhythm", (e) => {
  const nd = require(`${__hooks}/lib/nd.js`);
  const coupleId = e.auth.getString("couple");
  if (!coupleId) {
    throw new BadRequestError("Entre num casal antes de ver o ritmo de vocês.");
  }
  const done = e.app.findRecordsByFilter(
    "couple_activities",
    "couple = {:c} && slot = 'activity' && status = 'done'",
    "", 0, 0,
    { c: coupleId },
  );
  return e.json(200, nd.rhythmFrom(done.map((r) => r.getString("date")), nd.localDate()));
}, $apis.requireAuth("users"));

// Concluída é definitiva: os diamantes do dia não somem e não voltam a contar.
onRecordUpdateRequest((e) => {
  if (e.record.original().getString("status") === "done" && e.record.getString("status") !== "done") {
    throw new BadRequestError("Essa atividade já foi concluída.");
  }
  e.next();
}, "couple_activities");
