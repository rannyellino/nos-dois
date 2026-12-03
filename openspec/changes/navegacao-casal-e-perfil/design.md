# Design

## Context

- `HomeScreen` tem um `AppBar` com título por aba e um `NavigationBar` com Hoje e Fotos dentro de um `IndexedStack`.
  `CoupleScreen` (sem casal) tem criar casal e entrar com código, e mostra o código depois de criar.
- `_Gate` (em `app.dart`, de `pagina-inicial-cadastro-e-perfil`) decide boas-vindas → "Sobre você" → casal → início.
  Quem cria o casal já tem `couple` preenchido e vai direto ao início com o casal ainda de 1 pessoa;
  `/api/nd/today` devolve `partner_joined`.
- `couples.viewRule = members.id ?= @request.auth.id`. O realtime do PocketBase aplica a `viewRule` em cada evento,
  então uma assinatura em `couples/<id>` só entrega eventos a membros.
- `AboutYouScreen` + `ProfileService` (cadastro) já montam e validam o corpo do perfil.
- Referência visual: `ref/` (cenas "Convite", "Pareamento" e a barra e as abas de todas as cenas).

## Goals / Non-Goals

**Goals:** mesma moldura em todas as abas; convite e "conectados" sem recarregar; perfil visível e editável com as
regras de sempre.

**Non-Goals:** Agenda e Diário; desligar o vínculo e excluir a conta (outra mudança); foto de perfil; ajustar o
"juntos desde" do casal.

## Decisions

**1. Moldura única em `HomeScreen`.** Um `Scaffold` com `AppBar` fixo (`BrandTitle`: `BrandMark(size: 28)` + "Nós
Dois" em Gelasio `titleLarge`, envolvidos num só `Semantics(label: 'Nós Dois')`) e ação "Convidar" (`OutlinedButton`
pequeno, ≥ 48 dp de toque) só quando `members == 1`. `NavigationBar` com Hoje (`home_outlined`), Fotos
(`photo_library_outlined`) e Perfil (`person_outline`), indicador em `primaryContainer` como no vídeo, e
`IndexedStack` para manter o estado de cada aba. As telas das abas deixam de ter `AppBar` próprio. "Sair" sai da
barra de cima e vai para a aba Perfil.

**2. Avisos pelo tema.** `SnackBarThemeData` em `theme.dart`: `behavior: floating`, fundo `inverseSurface`
(ameixa escura no claro), texto `onInverseSurface`, raio 12 e largura do conteúdo. Contraste já coberto pelo teste
(`onInverseSurface/inverseSurface`). Helper `showNotice(context, texto)` em `core/` para todas as confirmações. O
`SnackBar` já é anunciado pelo leitor de tela.

**3. "O espaço de vocês".** `CoupleScreen` refeita no visual do vídeo: título em Gelasio, dois cartões ("Criar
espaço" com `FilledButton`; "Entrar com código" com campo em maiúsculas, `maxLength: 6`, validação local de 6
caracteres e `OutlinedButton` "Entrar"). Erro do servidor no `FormMessage` padrão. Não pede nome de novo (o nome já
vem do perfil; o vídeo pede porque o protótipo não tem conta).

**4. Convite em janela.** `InviteDialog` (`showDialog`) com o código em fonte grande e espaçada, dentro de um campo de
leitura em `primaryContainer`, e `FilledButton` "Copiar código" → `Clipboard.setData` + aviso "Código copiado.". Ao
criar o espaço, o app já abre essa janela.

**5. "Conectados" por realtime.** `CoupleWatch` (em `features/couple/`) assina `pb.collection('couples').subscribe(
coupleId, ...)` enquanto o casal tiver 1 pessoa. No evento `update` com 2 membros, chama `authRefresh()`, mostra
"Vocês estão conectados." e cancela a assinatura. Na abertura do app, o número de membros vem de um `getOne` do casal
(cobre quem estava com o app fechado). Quem entrou mostra o aviso logo após o `join`. Sem polling e sem serviço novo:
o realtime (SSE) já existe no PocketBase. O Caddy repassa SSE sem configuração extra (confirmar na VPS).
- Alternativa descartada: perguntar ao servidor a cada N segundos, que gasta bateria e requisições sem necessidade.

**6. Aba Perfil.** `ProfileScreen` lê o próprio `users` (sessão) e o casal com `expand=members` para o nome do par.
Linhas no estilo de lista (rótulo em `onSurfaceVariant`, valor em `onSurface`). Valores com função pura
`describeAnswer(record, campo)` → resposta, "Prefiro não dizer" ou "Não informado" (testável sem widget). Botões:
`FilledButton.tonal` "Editar" e `TextButton` "Sair" (separado no fim da tela, longe de "Editar").

**7. Editar reaproveita "Sobre você".** `AboutYouScreen` ganha `initial: RecordModel?` e `mode: AboutYouMode.edit`.
No modo de edição, o rascunho vem preenchido (`ProfileDraft.fromRecord`), "Pular" vira "Limpar resposta", o último
botão vira "Salvar", aparece "Cancelar" na barra e, ao salvar, a tela fecha com "Perfil atualizado.". As validações
são as mesmas (o hook `profile.pb.js` continua sendo a fonte da verdade).

## Risks / Trade-offs

- **Realtime caído** (rede ruim): quem criou não vê o aviso na hora, mas vê o casal completo na próxima abertura
  (cenário coberto pelo `getOne`). Aceito.
- **Conflito** com `desligar-vinculo-e-excluir-conta`, que precisa de botões na aba Perfil: esta mudança deixa um
  espaço "Conta" no fim da aba para aquela mudança usar.
- **`AboutYouScreen` com dois modos** fica mais complexa; o limite é manter a regra de montar o corpo no
  `ProfileService` e só a apresentação no widget.

## Migration Plan

Sem migration. Sobe junto com o app. Na VPS, conferir que o realtime atravessa o Caddy (abrir dois aparelhos e formar
um casal).
