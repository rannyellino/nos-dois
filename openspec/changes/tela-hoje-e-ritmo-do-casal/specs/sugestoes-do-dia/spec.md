# Spec Delta

## Purpose
Define o que a tela "Hoje" mostra das sugestões do dia do casal (atividade e conversa), a foto de cada atividade e
como o casal marca a atividade do dia como concluída.

## ADDED Requirements

### Requirement: Cabeçalho do dia
A tela "Hoje" SHALL mostrar a data de hoje por extenso em português (dia da semana, dia e mês) e uma saudação com o
primeiro nome da pessoa conectada.

#### Scenario: Saudação com o primeiro nome
- **WHEN** "Ana Souza" abre a tela "Hoje" numa terça-feira, 1 de dezembro
- **THEN** a tela mostra "terça-feira, 1 de dezembro" e "Olá, Ana."

### Requirement: Cartão da atividade do dia
A atividade do dia SHALL aparecer num cartão com foto, título, descrição, duração em minutos e a recompensa
"+10 diamantes". As duas pessoas do casal MUST ver a mesma atividade no mesmo dia.

#### Scenario: Atividade com foto
- **WHEN** a atividade do dia tem foto no catálogo
- **THEN** o cartão mostra a foto acima do título, com descrição para leitor de tela

#### Scenario: Atividade sem foto
- **WHEN** a atividade do dia não tem foto no catálogo
- **THEN** o cartão mostra um cabeçalho na cor da marca no lugar da foto, sem espaço vazio

#### Scenario: Atividade sem duração
- **WHEN** a atividade do dia não tem duração cadastrada
- **THEN** o cartão não mostra a duração e mostra as demais informações

### Requirement: Foto da atividade no catálogo
O catálogo de atividades SHALL aceitar uma foto opcional por atividade, só imagem (JPEG, WebP ou PNG) de até 300 KB,
e a resposta das sugestões do dia MUST trazer o endereço da foto quando ela existir.

#### Scenario: Sugestão com foto
- **WHEN** o casal pede as sugestões do dia e a atividade tem foto
- **THEN** a resposta traz o endereço da foto da atividade

#### Scenario: Sugestão sem foto
- **WHEN** o casal pede as sugestões do dia e a atividade não tem foto
- **THEN** a resposta traz a foto vazia, distinguível de uma foto existente

### Requirement: Concluir a atividade do dia
Qualquer pessoa do casal SHALL poder marcar a atividade do dia como concluída. Depois de concluída, ela MUST NOT
voltar a pendente nem ser pulada, e o botão passa a mostrar "Atividade concluída" desativado para os dois.

#### Scenario: Uma pessoa conclui
- **WHEN** uma pessoa do casal marca a atividade do dia como concluída
- **THEN** a atividade fica concluída para as duas pessoas e o app mostra "Atividade concluída. +10 diamantes!"

#### Scenario: Concluída não volta
- **WHEN** alguém tenta mudar uma atividade concluída para pendente ou pulada
- **THEN** o servidor recusa e a atividade continua concluída

### Requirement: Conversa do dia na mesma tela
A conversa do dia SHALL aparecer na tela "Hoje" num cartão próprio, abaixo do ritmo do casal, sem foto e sem
diamantes.

#### Scenario: Conversa abaixo do ritmo
- **WHEN** o casal tem atividade e conversa sugeridas hoje
- **THEN** a tela mostra o cartão da atividade, o ritmo do casal e o cartão da conversa, nessa ordem

### Requirement: Dia sem sugestão
Se o catálogo não tiver atividade disponível para o dia, a tela SHALL mostrar uma mensagem explicando que não há
atividade hoje, em vez de um cartão vazio.

#### Scenario: Catálogo sem atividade
- **WHEN** não há atividade ativa no catálogo
- **THEN** a tela "Hoje" mostra a mensagem de dia sem atividade e continua mostrando o ritmo do casal
