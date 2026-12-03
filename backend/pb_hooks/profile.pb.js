/// <reference path="../pb_data/types.d.ts" />

// Regras do perfil "Sobre você" (users) que o schema sozinho não expressa: data de início não futura, cidade só com
// estado e "prefiro não dizer" coerente com o campo vazio. Vale também para a conta criada pelo Google, que passa
// pela mesma rota de criação.

onRecordCreateRequest((e) => {
  const nd = require(`${__hooks}/lib/nd.js`);
  const error = nd.validateProfile(e.record, nd.localDate().slice(0, 7));
  if (error) throw new BadRequestError(error);
  e.next();
}, "users");

onRecordUpdateRequest((e) => {
  const nd = require(`${__hooks}/lib/nd.js`);
  const error = nd.validateProfile(e.record, nd.localDate().slice(0, 7));
  if (error) throw new BadRequestError(error);
  e.next();
}, "users");
