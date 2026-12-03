# Spec Delta

## Purpose
Define os dados "Sobre você" de cada pessoa (interesses, desde quando o casal está junto, filhos, onde mora e
profissão), quais são obrigatórios, como cada um registra "prefiro não dizer" e quem pode ver esses dados.

## ADDED Requirements

### Requirement: Dados obrigatórios do perfil
O perfil SHALL ser considerado completo só quando tiver pelo menos 1 interesse do catálogo e o mês/ano em que o casal
começou a ficar junto. O app MUST NOT permitir concluir a etapa "Sobre você" sem esses dois dados.

#### Scenario: Concluir com os obrigatórios
- **WHEN** a pessoa escolhe 1 ou mais interesses, informa o mês/ano e pula as perguntas opcionais
- **THEN** o perfil fica completo e o app segue para a próxima tela

#### Scenario: Faltando um obrigatório
- **WHEN** a pessoa tenta concluir sem escolher interesse ou sem informar o mês/ano
- **THEN** o app indica o que falta e não conclui a etapa

### Requirement: Data de início do relacionamento válida
O servidor SHALL aceitar o mês/ano de início só no formato ano-mês, a partir de 1950 e não depois do mês atual (horário
de Brasília). Valor fora disso MUST ser recusado sem alterar o perfil.

#### Scenario: Data no futuro
- **WHEN** a pessoa envia um mês posterior ao mês atual
- **THEN** o servidor recusa e o perfil continua como estava

#### Scenario: Formato inválido
- **WHEN** a pessoa envia "2020-13" ou "ontem"
- **THEN** o servidor recusa e o perfil continua como estava

#### Scenario: Data válida
- **WHEN** a pessoa envia o mês atual ou um mês anterior a partir de 1950
- **THEN** o servidor grava a data

### Requirement: Dados opcionais com três situações
Cada dado opcional (filhos, estado e cidade, profissão) SHALL estar em uma de três situações distintas: respondido,
"prefiro não dizer" ou ainda não respondido. Marcar "prefiro não dizer" MUST apagar o valor daquele dado, e o servidor
MUST recusar um perfil que tenha ao mesmo tempo um valor e "prefiro não dizer" para o mesmo dado.

#### Scenario: Prefiro não dizer
- **WHEN** a pessoa marca "prefiro não dizer" em profissão
- **THEN** o perfil fica sem profissão e registra que ela preferiu não dizer

#### Scenario: Ainda não respondido
- **WHEN** a pessoa pula a pergunta sobre filhos
- **THEN** o perfil fica sem resposta sobre filhos e sem "prefiro não dizer", e o app pode perguntar de novo depois

#### Scenario: Valor e recusa juntos
- **WHEN** uma requisição grava uma profissão e também "prefiro não dizer" para profissão
- **THEN** o servidor recusa a requisição

### Requirement: Valores aceitos nos dados opcionais
Filhos SHALL aceitar só "sim" ou "não". Estado MUST ser uma das 27 UFs do Brasil, e cidade só pode ser gravada junto
com um estado, com até 80 caracteres. Profissão SHALL aceitar até 80 caracteres.

#### Scenario: Cidade sem estado
- **WHEN** uma requisição grava cidade sem estado
- **THEN** o servidor recusa a requisição

#### Scenario: Estado inexistente
- **WHEN** uma requisição grava o estado "XX"
- **THEN** o servidor recusa a requisição

### Requirement: Quem vê o perfil
Os dados do perfil SHALL ser visíveis só para a própria pessoa e, quando houver casal, para quem forma o casal com ela.
Nenhuma outra conta MUST conseguir ler esses dados.

#### Scenario: Conta de fora tenta ler o perfil
- **WHEN** uma conta que não é a própria pessoa nem o seu par pede o perfil dela
- **THEN** o servidor responde como se o perfil não existisse

#### Scenario: Parceiro lê o perfil
- **WHEN** quem forma o casal com a pessoa pede o perfil dela
- **THEN** o servidor devolve os dados do perfil

### Requirement: Perfil só alterado pela própria pessoa
Só a própria pessoa SHALL alterar os dados do próprio perfil; o parceiro e qualquer outra conta MUST ser recusados.

#### Scenario: Parceiro tenta alterar o perfil
- **WHEN** quem forma o casal com a pessoa tenta alterar a profissão dela
- **THEN** o servidor recusa e o perfil continua como estava
