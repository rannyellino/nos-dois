# Tasks

## 1. Moldura e avisos

- [ ] 1.1 `SnackBarThemeData` no tema e `showNotice` em `core/`; teste de widget: aviso aparece e é anunciado ("Código copiado.")
- [ ] 1.2 `BrandTitle` e `HomeScreen` com barra fixa e abas Hoje, Fotos e Perfil (`IndexedStack`); telas das abas sem `AppBar` próprio; testes de widget: abre em Hoje, marca nas três abas, estado mantido ao trocar de aba

## 2. Casal

- [ ] 2.1 `CoupleScreen` "O espaço de vocês" (criar espaço, entrar com código, validação local de 6 caracteres); testes de widget: código curto não chama o servidor, "Código não encontrado." mostrado
- [ ] 2.2 `InviteDialog` com "Copiar código" (abre ao criar e pelo "Convidar"); "Convidar" só com 1 membro; testes de widget: copiar põe o código na área de transferência e mostra o aviso, casal completo sem "Convidar"
- [ ] 2.3 `CoupleWatch` com realtime + `getOne` na abertura; testes com assinatura falsa: evento com 2 membros mostra "Vocês estão conectados." e some o "Convidar"; caso no smoke test: conta de fora não consegue assinar o casal alheio (viewRule)

## 3. Perfil

- [ ] 3.1 `describeAnswer` e `ProfileDraft.fromRecord`; testes: três situações dos opcionais, casal sem data, par ainda não entrou
- [ ] 3.2 `ProfileScreen` (Sobre você, casal, Editar, Sair, espaço "Conta" reservado); testes de widget dos cenários de exibição e de "Sair"
- [ ] 3.3 `AboutYouScreen` em modo de edição (preenchido, "Limpar resposta", "Salvar", "Cancelar", aviso "Perfil atualizado."); testes de widget: salvar profissão nova, cancelar não muda, sem interesse não salva
- [ ] 3.4 Textos revisados com a skill humanizer

## 4. Fechamento

- [ ] 4.1 `flutter analyze`, `flutter test` e `python tests/smoke_test.py` sem erro
- [ ] 4.2 Prévia no navegador (`?tema=claro` e `?tema=escuro`) comparando com `ref/`: barra e abas, "O espaço de vocês", convite, aviso de conectados com duas abas do navegador (duas contas), Perfil e edição

## Workflow follow-up

- Ao terminar: `/opsx:archive` com as suítes passando.
- `desligar-vinculo-e-excluir-conta` passa a colocar seus botões no espaço "Conta" da aba Perfil.
