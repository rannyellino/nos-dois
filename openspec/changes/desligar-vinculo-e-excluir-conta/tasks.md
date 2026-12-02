# Tasks

## 1. Schema

- [ ] 1.1 Migration nova: `couples.purge_after` (date), `photos.user`/`responses.user` opcionais sem `cascadeDelete`, rules de list/view de `photos` = `couple.members.id ?= @request.auth.id`; verificar com `./pocketbase migrate up` e `migrate down 1` + `up` sem erro
- [ ] 1.2 Smoke test existente continua passando com o schema novo (`python tests/smoke_test.py`)

## 2. Desligar o vínculo (backend)

- [ ] 2.1 Função comum `unlinkCouple` em `pb_hooks/lib/nd.js` (prazo de 7 dias, limpa `couple` das contas ligadas) e rota `POST /api/nd/couple/leave`; casos no smoke test: as duas contas ficam sem casal, resposta traz a data de exclusão, contas criam casal novo
- [ ] 2.2 `join` recusa casal desligado com 404; caso no smoke test
- [ ] 2.3 Casos no smoke test: foto nova recusada depois de desligar; ex-parceiros listam as fotos do casal desligado filtrando por ele; terceiro não vê; casal novo não mistura fotos

## 3. Exclusão de conta (backend)

- [ ] 3.1 Hook `onRecordDelete` em `users` chamando `unlinkCouple` quando houver casal ativo; casos no smoke test: parceiro fica sem casal e vê as fotos do excluído no prazo; conta sem casal é excluída sem efeito; ninguém exclui a conta do outro

## 4. Limpeza definitiva (backend)

- [ ] 4.1 `cronAdd` diário + rota `POST /api/nd/admin/purge` (só superusuário) com a mesma função de limpeza; casos no smoke test (com `ND_SU_EMAIL`/`ND_SU_PASSWORD`): casal com prazo vencido some junto com fotos, respostas e sugestões; casal ativo e casal no prazo continuam; rota recusa usuário comum

## 5. App

- [ ] 5.1 Dependência `gal`, serviço de baixar fotos de um casal (tamanho original, token de arquivo, progresso) com teste unitário da paginação/seleção por casal; `flutter test` passando
- [ ] 5.2 Fotos do casal atual filtradas por `couple = <casal atual>`; `flutter analyze` sem aviso
- [ ] 5.3 Tela de configurações (desligar vínculo, excluir conta, sair) com confirmação que explica os 7 dias e oferece baixar as fotos antes; conferir no emulador nos dois temas
- [ ] 5.4 Na tela de casal (sem casal ativo), lista de casais desligados no prazo com a data de exclusão e o botão de baixar; conferir no emulador
- [ ] 5.5 README: texto de permissão `NSPhotoLibraryAddUsageDescription` no iOS e o que o `gal` pede no Android

## 6. Documentação

- [ ] 6.1 `CLAUDE.md` e `AGENTS.md`: tirar "ainda não implementado" da regra do vínculo e registrar rotas novas e o cron; conferir que os dois arquivos estão iguais (só o cabeçalho muda)

## Workflow follow-up

- `/opsx:archive` depois de todas as tarefas concluídas e as suítes passando.
