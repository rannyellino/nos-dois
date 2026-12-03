# Proposal

## Why

Hoje a primeira tela do app é um formulário cru de e-mail e senha, com o tema padrão do Material, e o cadastro só
pede o nome. Para sugerir algo que faça sentido para o casal, o app precisa conhecer melhor cada pessoa (interesses e
há quanto tempo estão juntos), e a primeira impressão precisa ter cara própria. O protótipo web da branch
`prototipo-web-recados-desafios` já tem uma identidade visual aprovada (ameixa, coral e creme, com DM Sans e
Instrument Serif declaradas, mas o vídeo de referência em `ref/` mostra Georgia e Segoe UI, que são as que o navegador
usou), que dá para aproveitar sem trazer o servidor Node nem as funcionalidades de lá.

## What Changes

- **Página inicial (boas-vindas)**: marca "Nós Dois", frase curta sobre o app e três caminhos: "Continuar com
  Google", "Criar conta com e-mail" e "Já tenho conta".
- **Entrar com Google**: usa o OAuth2 que o PocketBase já tem (sem serviço novo). Nome e foto do Google preenchem o
  perfil; a pessoa pode corrigir o nome depois.
- **Cadastro e login com e-mail e senha**: continuam existindo, em telas próprias com o visual novo.
- **Etapa "Sobre você" logo após o primeiro acesso** (por Google ou e-mail), em passos curtos:
  - obrigatórios: interesses (do catálogo existente, pelo menos 1) e mês/ano em que começaram a ficar juntos;
  - opcionais, cada um com "Prefiro não dizer" e com opção de pular: se tem filhos, estado e cidade, profissão.
  - Quem ainda não preencheu os obrigatórios volta para essa etapa ao abrir o app, antes da tela do casal.
- **Tempo juntos no casal**: ao criar o vínculo, o mês/ano de quem criou vira o do casal; se estiver vazio, vale o de
  quem entrou pelo código.
- **Identidade visual nova** em `lib/core/theme.dart`: paleta do protótipo em tokens, modo escuro derivado dela,
  fontes Gelasio e Selawik (equivalentes livres de Georgia e Segoe UI, como no vídeo de referência) empacotadas no app (sem baixar da internet) e o símbolo da marca redesenhado em
  Flutter. Vale para todas as telas que já existem, porque elas leem as cores do tema.

**Fica de fora**:
- Recados, desafios, agenda, diário, diamantes e o servidor Node do protótipo (só o visual é aproveitado). A foto
  `cozinha.png` (2,3 MB) também fica de fora, por peso.
- **Entrar com Apple**: obrigatório pela App Store para quem oferece login com Google. Fica para uma mudança antes da
  primeira publicação no iOS; até lá, o botão do Google só aparece no Android.
- Recuperação de senha e confirmação de e-mail (exigem servidor de e-mail configurado).
- Editar o perfil depois do cadastro e ajustar o "juntos desde" do casal: ficam para a tela de perfil e do casal.
- Lista oficial de cidades (IBGE): a cidade é texto livre nesta versão.

**Schema**: sim, migration nova (campos de perfil em `users`, `together_since` em `couples`, OAuth2 ligado na coleção
`users`). As credenciais do Google não vão na migration: são configuradas em cada ambiente.

**Lojas**: o app ainda não foi publicado; esta mudança entra na primeira versão.

## Capabilities

### New Capabilities
- `acesso-a-conta`: página inicial, criar conta e entrar (Google e e-mail/senha) e para onde a pessoa vai depois de
  entrar.
- `perfil-do-usuario`: dados "Sobre você" (obrigatórios e opcionais), validação no servidor, "prefiro não dizer" e
  quem pode ver.
- `vinculo-do-casal`: data de início do relacionamento do casal, preenchida a partir do perfil ao formar o vínculo.
- `identidade-visual`: paleta, fontes e marca nos temas claro e escuro, com contraste mínimo.

### Modified Capabilities
- Nenhuma (ainda não há specs em `openspec/specs/`). A mudança aberta `desligar-vinculo-e-excluir-conta` também
  cria `vinculo-do-casal`; os requisitos das duas não se sobrepõem e se somam ao arquivar.

## Impact

- `backend/pb_migrations/`: migration nova; `backend/pb_hooks/`: validação do perfil (hook novo) e cópia de
  `together_since` em `couples.pb.js`; `backend/tests/smoke_test.py`: casos novos.
- `app/lib/core/theme.dart` (tokens), `app/lib/app.dart` (ordem das telas), `app/lib/features/auth/` (refeito),
  `app/lib/features/profile/` (novo), `app/assets/fonts/` (novo).
- Dependência nova no app: `url_launcher` (abre a tela de login do Google). Nenhum serviço novo na VPS.
- `README.md`: como configurar o Google no PocketBase de cada ambiente e testar o login com Google no emulador.
