# Spec Delta

## Purpose
Define a identidade visual do app (paleta, fontes e marca) e as garantias de legibilidade nos modos claro e escuro,
para que toda tela, nova ou antiga, tenha a mesma cara e continue legível.

## ADDED Requirements

### Requirement: Cores só pelo tema
Toda cor usada nas telas SHALL vir do tema do app, que define a paleta da marca (ameixa, coral e creme) para o modo
claro e uma versão própria para o modo escuro. O app MUST seguir o modo claro ou escuro escolhido no aparelho.

#### Scenario: Aparelho no modo escuro
- **WHEN** o aparelho está no modo escuro
- **THEN** o app usa o tema escuro da marca em todas as telas

#### Scenario: Aparelho no modo claro
- **WHEN** o aparelho está no modo claro
- **THEN** o app usa o tema claro da marca, com fundo creme e destaque ameixa

### Requirement: Contraste mínimo nos dois temas
Em cada tema, todo par de cor de texto sobre o fundo em que ela é usada SHALL ter contraste de pelo menos 4,5:1.

#### Scenario: Pares de texto e fundo
- **WHEN** se mede o contraste de cada par de texto e fundo dos temas claro e escuro
- **THEN** nenhum par fica abaixo de 4,5:1

### Requirement: Fontes da marca sem internet
O app SHALL usar uma serifada com as medidas da Georgia (Gelasio) nos títulos de destaque e na marca e uma sans no
estilo da Segoe UI (Selawik) no texto corrido, como no vídeo de referência em `ref/`, com as fontes dentro do próprio app, de modo que a primeira tela apareça igual com ou sem internet.

#### Scenario: Primeira abertura sem internet
- **WHEN** o app é aberto pela primeira vez sem conexão
- **THEN** a página inicial aparece com as fontes da marca, sem fonte substituta

### Requirement: Controles acessíveis
Todo controle tocável SHALL ter área de toque de pelo menos 48 dp, e todo controle sem texto visível (como o símbolo
da marca ou um ícone) MUST ter descrição para leitor de tela.

#### Scenario: Página inicial com leitor de tela
- **WHEN** a página inicial é lida por um leitor de tela
- **THEN** a marca é anunciada como "Nós Dois" e cada botão é anunciado pelo nome da ação
