/// <reference path="../pb_data/types.d.ts" />

// Criar e entrar num casal. O vínculo user.couple só muda por aqui (a API rule de users bloqueia o resto).

// POST /api/nd/couple/create -> cria o casal com o usuário e devolve o código de convite.
routerAdd("POST", "/api/nd/couple/create", (e) => {
  const nd = require(`${__hooks}/lib/nd.js`);
  const userId = e.auth.id;
  let result = null;

  e.app.runInTransaction((tx) => {
    const user = tx.findRecordById("users", userId);
    if (user.getString("couple")) {
      throw new BadRequestError("Você já faz parte de um casal.");
    }
    const couple = new Record(tx.findCollectionByNameOrId("couples"));
    couple.set("members", [user.id]);
    // "Juntos desde" do casal começa com o de quem cria (vazio = data não informada).
    couple.set("together_since", user.getString("together_since"));
    // Colisão de código é rara (32^6); tenta de novo algumas vezes antes de desistir.
    for (let attempt = 0; ; attempt++) {
      couple.set("invite_code", nd.generateCode());
      try {
        tx.save(couple);
        break;
      } catch (err) {
        if (attempt >= 4) throw err;
      }
    }
    user.set("couple", couple.id);
    tx.save(user);
    result = { id: couple.id, invite_code: couple.getString("invite_code"), members: 1 };
  });

  return e.json(200, result);
}, $apis.requireAuth("users"));

// POST /api/nd/couple/join {code} -> entra no casal do parceiro.
routerAdd("POST", "/api/nd/couple/join", (e) => {
  const body = e.requestInfo().body || {};
  const code = String(body.code || "").trim().toUpperCase();
  if (!/^[A-Z2-9]{6}$/.test(code)) {
    throw new BadRequestError("Código inválido.");
  }
  const userId = e.auth.id;
  let result = null;

  e.app.runInTransaction((tx) => {
    const user = tx.findRecordById("users", userId);
    if (user.getString("couple")) {
      throw new BadRequestError("Você já faz parte de um casal.");
    }
    let couple;
    try {
      couple = tx.findFirstRecordByFilter("couples", "invite_code = {:code}", { code: code });
    } catch (_) {
      throw new NotFoundError("Código não encontrado.");
    }
    const members = couple.getStringSlice("members");
    if (members.length >= 2) {
      throw new BadRequestError("Esse casal já está completo.");
    }
    couple.set("members", members.concat([user.id]));
    // Quem entra só completa a data se o casal ainda não tiver; nunca substitui a de quem criou.
    if (!couple.getString("together_since")) {
      couple.set("together_since", user.getString("together_since"));
    }
    tx.save(couple);
    user.set("couple", couple.id);
    tx.save(user);
    result = { id: couple.id, invite_code: couple.getString("invite_code"), members: 2 };
  });

  return e.json(200, result);
}, $apis.requireAuth("users"));
