/// <reference path="../pb_data/types.d.ts" />

// Dono e casal de respostas e fotos vêm sempre do token, nunca do corpo da requisição.

onRecordCreateRequest((e) => {
  const coupleId = e.auth ? e.auth.getString("couple") : "";
  if (!coupleId) {
    throw new BadRequestError("Entre num casal primeiro.");
  }
  e.record.set("couple", coupleId);
  e.record.set("user", e.auth.id);

  // A atividade respondida tem que ser do mesmo casal (objeto de outro casal = 404).
  let ca;
  try {
    ca = e.app.findRecordById("couple_activities", e.record.getString("couple_activity"));
  } catch (_) {
    throw new NotFoundError("Atividade não encontrada.");
  }
  if (ca.getString("couple") !== coupleId) {
    throw new NotFoundError("Atividade não encontrada.");
  }
  e.next();
}, "responses");

onRecordCreateRequest((e) => {
  const nd = require(`${__hooks}/lib/nd.js`);
  const coupleId = e.auth ? e.auth.getString("couple") : "";
  if (!coupleId) {
    throw new BadRequestError("Entre num casal primeiro.");
  }
  e.record.set("couple", coupleId);
  e.record.set("user", e.auth.id);

  const since = nd.dayStartUtc(nd.localDate());
  const count = e.app.countRecords("photos", $dbx.exp("user = {:u} AND created >= {:since}", { u: e.auth.id, since: since }));
  if (count >= nd.MAX_PHOTOS_PER_DAY) {
    throw new BadRequestError("Você já enviou " + nd.MAX_PHOTOS_PER_DAY + " fotos hoje. Amanhã tem mais!");
  }
  e.next();
}, "photos");
