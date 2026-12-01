/// <reference path="../pb_data/types.d.ts" />

// GET /api/nd/today?date=YYYY-MM-DD -> sugestões do dia do casal (cria na primeira chamada do dia).
// A data vem do aparelho (fuso do usuário), mas só é aceita perto da data do servidor.
routerAdd("GET", "/api/nd/today", (e) => {
  const nd = require(`${__hooks}/lib/nd.js`);
  const coupleId = e.auth.getString("couple");
  if (!coupleId) {
    throw new BadRequestError("Entre num casal antes de ver as sugestões do dia.");
  }
  const date = e.request.url.query().get("date") || nd.localDate();
  if (!nd.isValidDate(date) || !nd.isNearToday(date)) {
    throw new BadRequestError("Data inválida.");
  }

  const couple = e.app.findRecordById("couples", coupleId);
  const members = e.app.findRecordsByIds("users", couple.getStringSlice("members"));

  const items = [];
  for (const slot of nd.DAILY_SLOTS) {
    let ca = null;
    try {
      ca = e.app.findFirstRecordByFilter("couple_activities", "couple = {:c} && date = {:d} && slot = {:s}", { c: coupleId, d: date, s: slot });
    } catch (_) {
      const activity = nd.pickActivity(e.app, coupleId, slot, members);
      if (!activity) continue;
      ca = new Record(e.app.findCollectionByNameOrId("couple_activities"));
      ca.set("couple", coupleId);
      ca.set("activity", activity.id);
      ca.set("date", date);
      ca.set("slot", slot);
      ca.set("status", "pending");
      try {
        e.app.save(ca);
      } catch (err) {
        // Os dois abriram o app ao mesmo tempo: o índice único segurou; usa o que o outro criou.
        ca = e.app.findFirstRecordByFilter("couple_activities", "couple = {:c} && date = {:d} && slot = {:s}", { c: coupleId, d: date, s: slot });
      }
    }
    items.push(nd.serializeCoupleActivity(ca, e.app.findRecordById("activities", ca.getString("activity"))));
  }

  return e.json(200, { date: date, items: items, partner_joined: members.length === 2 });
}, $apis.requireAuth("users"));
