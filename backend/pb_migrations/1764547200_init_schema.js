/// <reference path="../pb_data/types.d.ts" />

// Schema inicial do Nós Dois. Todo dado de casal carrega `couple` e só é visível para quem é desse casal.
migrate((app) => {
  const users = app.findCollectionByNameOrId("users");

  const interests = new Collection({
    type: "base",
    name: "interests",
    listRule: "@request.auth.id != ''",
    viewRule: "@request.auth.id != ''",
    createRule: null,
    updateRule: null,
    deleteRule: null,
    fields: [
      { name: "name", type: "text", required: true, max: 60 },
      {
        name: "category",
        type: "select",
        required: true,
        maxSelect: 1,
        values: ["filmes_series", "musica", "jogos", "leitura", "esportes", "gastronomia", "viagem", "arte", "natureza", "outros"],
      },
    ],
    indexes: ["CREATE UNIQUE INDEX idx_interests_name ON interests (name)"],
  });
  app.save(interests);

  const couples = new Collection({
    type: "base",
    name: "couples",
    listRule: "members.id ?= @request.auth.id",
    viewRule: "members.id ?= @request.auth.id",
    // Criar e entrar no casal só pelas rotas /api/nd/couple/* (pb_hooks/couples.pb.js).
    createRule: null,
    updateRule: null,
    deleteRule: null,
    fields: [
      { name: "invite_code", type: "text", required: true, min: 6, max: 6, pattern: "^[A-Z2-9]+$" },
      { name: "members", type: "relation", collectionId: users.id, maxSelect: 2, cascadeDelete: false },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
    indexes: ["CREATE UNIQUE INDEX idx_couples_invite_code ON couples (invite_code)"],
  });
  app.save(couples);

  users.fields.add(new RelationField({ name: "couple", collectionId: couples.id, maxSelect: 1, cascadeDelete: false }));
  users.fields.add(new RelationField({ name: "interests", collectionId: interests.id, maxSelect: 30, cascadeDelete: false }));
  users.fields.add(new TextField({ name: "fcm_token", hidden: true, max: 512 }));
  // O usuário edita o próprio perfil, mas nunca o vínculo com o casal (só as rotas do hook mexem nele).
  users.updateRule = "id = @request.auth.id && @request.body.couple:isset = false";
  // Pode ver o próprio perfil e o do parceiro.
  users.listRule = "id = @request.auth.id || (couple != '' && couple = @request.auth.couple)";
  users.viewRule = users.listRule;
  app.save(users);

  const activities = new Collection({
    type: "base",
    name: "activities",
    listRule: "@request.auth.id != ''",
    viewRule: "@request.auth.id != ''",
    createRule: null,
    updateRule: null,
    deleteRule: null,
    fields: [
      { name: "title", type: "text", required: true, max: 120 },
      { name: "description", type: "text", required: true, max: 2000 },
      { name: "kind", type: "select", required: true, maxSelect: 1, values: ["activity", "conversation", "entertainment"] },
      { name: "interests", type: "relation", collectionId: interests.id, maxSelect: 10, cascadeDelete: false },
      { name: "duration_min", type: "number", onlyInt: true, min: 0, max: 600 },
      { name: "active", type: "bool" },
    ],
    indexes: ["CREATE INDEX idx_activities_kind ON activities (kind)"],
  });
  app.save(activities);

  const coupleActivities = new Collection({
    type: "base",
    name: "couple_activities",
    listRule: "couple = @request.auth.couple",
    viewRule: "couple = @request.auth.couple",
    // Criadas só por GET /api/nd/today (pb_hooks/today.pb.js).
    createRule: null,
    // O casal só muda o status; casal, atividade, data e slot ficam travados.
    updateRule:
      "couple = @request.auth.couple && @request.body.couple:isset = false && @request.body.activity:isset = false" +
      " && @request.body.date:isset = false && @request.body.slot:isset = false",
    deleteRule: null,
    fields: [
      { name: "couple", type: "relation", required: true, collectionId: couples.id, maxSelect: 1, cascadeDelete: true },
      { name: "activity", type: "relation", required: true, collectionId: activities.id, maxSelect: 1, cascadeDelete: false },
      { name: "date", type: "text", required: true, pattern: "^\\d{4}-\\d{2}-\\d{2}$" },
      { name: "slot", type: "select", required: true, maxSelect: 1, values: ["activity", "conversation", "entertainment"] },
      { name: "status", type: "select", maxSelect: 1, values: ["pending", "done", "skipped"] },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
    indexes: [
      "CREATE UNIQUE INDEX idx_couple_activities_slot ON couple_activities (couple, date, slot)",
      "CREATE INDEX idx_couple_activities_activity ON couple_activities (couple, activity)",
    ],
  });
  app.save(coupleActivities);

  const responses = new Collection({
    type: "base",
    name: "responses",
    listRule: "couple = @request.auth.couple",
    viewRule: "couple = @request.auth.couple",
    // `couple` e `user` são preenchidos pelo hook a partir do token (pb_hooks/ownership.pb.js).
    createRule: "@request.auth.couple != ''",
    updateRule:
      "user = @request.auth.id && @request.body.couple:isset = false && @request.body.user:isset = false" +
      " && @request.body.couple_activity:isset = false",
    deleteRule: "user = @request.auth.id",
    fields: [
      { name: "couple", type: "relation", required: true, collectionId: couples.id, maxSelect: 1, cascadeDelete: true },
      { name: "user", type: "relation", required: true, collectionId: users.id, maxSelect: 1, cascadeDelete: true },
      { name: "couple_activity", type: "relation", required: true, collectionId: coupleActivities.id, maxSelect: 1, cascadeDelete: true },
      { name: "text", type: "text", required: true, max: 2000 },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
    indexes: ["CREATE UNIQUE INDEX idx_responses_user_activity ON responses (couple_activity, user)"],
  });
  app.save(responses);

  const photos = new Collection({
    type: "base",
    name: "photos",
    listRule: "couple = @request.auth.couple",
    viewRule: "couple = @request.auth.couple",
    createRule: "@request.auth.couple != ''",
    updateRule:
      "user = @request.auth.id && @request.body.couple:isset = false && @request.body.user:isset = false" +
      " && @request.body.image:isset = false",
    deleteRule: "user = @request.auth.id",
    fields: [
      { name: "couple", type: "relation", required: true, collectionId: couples.id, maxSelect: 1, cascadeDelete: true },
      { name: "user", type: "relation", required: true, collectionId: users.id, maxSelect: 1, cascadeDelete: true },
      {
        name: "image",
        type: "file",
        required: true,
        maxSelect: 1,
        // O app já envia comprimido (lado maior ≤ 1080 px); 3 MB é folga para não recusar foto legítima.
        maxSize: 3 * 1024 * 1024,
        mimeTypes: ["image/jpeg", "image/webp", "image/png", "image/heic"],
        thumbs: ["400x0"],
        protected: true,
      },
      { name: "caption", type: "text", max: 280 },
      { name: "created", type: "autodate", onCreate: true, onUpdate: false },
      { name: "updated", type: "autodate", onCreate: true, onUpdate: true },
    ],
    indexes: [
      "CREATE INDEX idx_photos_couple_created ON photos (couple, created)",
      "CREATE INDEX idx_photos_user_created ON photos (user, created)",
    ],
  });
  app.save(photos);
}, (app) => {
  for (const name of ["photos", "responses", "couple_activities", "activities"]) {
    app.delete(app.findCollectionByNameOrId(name));
  }
  const users = app.findCollectionByNameOrId("users");
  users.fields.removeByName("couple");
  users.fields.removeByName("interests");
  users.fields.removeByName("fcm_token");
  users.updateRule = "id = @request.auth.id";
  users.listRule = "id = @request.auth.id";
  users.viewRule = "id = @request.auth.id";
  app.save(users);
  app.delete(app.findCollectionByNameOrId("couples"));
  app.delete(app.findCollectionByNameOrId("interests"));
});
