# Proposal

## Why

No vídeo de referência (`ref/`) o app tem uma moldura constante: barra de cima com a marca, abas embaixo e avisos
curtos numa faixa ameixa. O vínculo do casal também é mais claro, com "Criar espaço" e "Entrar com código",
"Convidar" enquanto o par não entrou e o aviso "Vocês estão conectados.". Hoje cada tela tem um `AppBar` diferente, o
convite não tem botão de copiar, quem criou o casal não fica sabendo quando o par entrou e não existe lugar para ver
ou corrigir o "Sobre você" depois do cadastro.

## What Changes

- **Moldura do app**: barra de cima com o símbolo e o nome "Nós Dois" em todas as abas, e abas embaixo: **Hoje**,
  **Fotos** e **Perfil**, com ícone e texto e a aba atual destacada como no vídeo.
- **Avisos padronizados**: faixa ameixa escura com texto curto, para confirmações como "Código copiado.", "Vocês
  estão conectados." e "Perfil atualizado.".
- **Formar o casal (continua obrigatório)**: a tela antes do início é redesenhada como "O espaço de vocês", com
  "Criar espaço" e "Entrar com código".
- **Convidar**: enquanto o par não entrou, a barra de cima mostra "Convidar", que abre uma janela com o código e
  "Copiar código".
- **Conectados**: quando o par entra pelo código, quem criou o casal recebe "Vocês estão conectados." na hora, sem
  recarregar, e o "Convidar" some. Quem entrou recebe o mesmo aviso.
- **Aba Perfil**: mostra o "Sobre você" (nome, interesses, desde quando estão juntos, filhos, onde mora, profissão) com
  "Não informado" e "Prefiro não dizer" distintos, o par e desde quando o casal está junto, e os botões "Editar" e
  "Sair".
- **Editar perfil**: reaproveita os passos do "Sobre você", já preenchidos, com as mesmas validações do servidor.

**Fica de fora**: abas Agenda e Diário (mudanças futuras); desligar o vínculo e excluir a conta (estão em
`desligar-vinculo-e-excluir-conta`, que vai pôr os botões na aba Perfil); ajustar o "juntos desde" do casal; trocar
foto do perfil.

**Schema**: não. Nenhuma migration: o aviso de conectados usa o realtime que o PocketBase já tem, e editar o perfil
usa os campos e o hook de `pagina-inicial-cadastro-e-perfil`.

**Lojas**: o app ainda não foi publicado; entra na primeira versão.

## Capabilities

### New Capabilities
- `navegacao-do-app`: barra de cima, abas, avisos e para onde cada aba leva.

### Modified Capabilities
- Nenhuma em `openspec/specs/` (ainda vazio). Os requisitos abaixo somam-se aos de capacidades que nascem em outras
  mudanças em aberto:
  - `vinculo-do-casal` (também em `desligar-vinculo-e-excluir-conta` e `pagina-inicial-cadastro-e-perfil`): convidar,
    copiar o código e aviso de conectados.
  - `perfil-do-usuario` (em `pagina-inicial-cadastro-e-perfil`): ver e editar o perfil depois do cadastro.

## Impact

- `app/lib/features/home/` vira a moldura com abas; `app/lib/features/couple/` redesenhada e com realtime;
  `app/lib/features/profile/` ganha `ProfileScreen` e modo de edição do `AboutYouScreen`; `core/` ganha o aviso
  padrão (`SnackBarThemeData`) e o cabeçalho com a marca.
- Backend: nada novo além de um caso no smoke test (o realtime de `couples` respeita a `viewRule`).
- Depende de `pagina-inicial-cadastro-e-perfil` (tema, marca, perfil e validação). Combina com
  `tela-hoje-e-ritmo-do-casal` (conteúdo da aba Hoje), mas não depende dela.
