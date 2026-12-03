/// <reference path="../pb_data/types.d.ts" />

// Perfil "Sobre você" em users, data de início do casal e login com Google (OAuth2 do próprio PocketBase).
// Credenciais do Google NÃO entram aqui (migration vai para o git): configurar no painel de cada ambiente.

const UFS = [
  "AC", "AL", "AP", "AM", "BA", "CE", "DF", "ES", "GO", "MA", "MT", "MS", "MG", "PA",
  "PB", "PR", "PE", "PI", "RJ", "RN", "RS", "RO", "RR", "SC", "SP", "SE", "TO",
];
// Mês de precisão basta para "desde quando estão juntos" e evita pedir o dia.
const YEAR_MONTH = "^\\d{4}-(0[1-9]|1[0-2])$";

migrate((app) => {
  const users = app.findCollectionByNameOrId("users");
  users.fields.add(new TextField({ name: "together_since", pattern: YEAR_MONTH }));
  users.fields.add(new SelectField({ name: "children", maxSelect: 1, values: ["yes", "no"] }));
  users.fields.add(new SelectField({ name: "state", maxSelect: 1, values: UFS }));
  users.fields.add(new TextField({ name: "city", max: 80 }));
  users.fields.add(new TextField({ name: "profession", max: 80 }));
  // "Prefiro não dizer". Campo vazio e fora desta lista = ainda não respondido.
  users.fields.add(new SelectField({ name: "declined", maxSelect: 3, values: ["children", "location", "profession"] }));

  users.oauth2.enabled = true;
  users.oauth2.mappedFields.name = "name";
  users.oauth2.mappedFields.avatarURL = "avatar";
  app.save(users);

  const couples = app.findCollectionByNameOrId("couples");
  couples.fields.add(new TextField({ name: "together_since", pattern: YEAR_MONTH }));
  app.save(couples);
}, (app) => {
  const couples = app.findCollectionByNameOrId("couples");
  couples.fields.removeByName("together_since");
  app.save(couples);

  const users = app.findCollectionByNameOrId("users");
  for (const name of ["together_since", "children", "state", "city", "profession", "declined"]) {
    users.fields.removeByName(name);
  }
  users.oauth2.enabled = false;
  users.oauth2.mappedFields.name = "";
  users.oauth2.mappedFields.avatarURL = "";
  app.save(users);
});
