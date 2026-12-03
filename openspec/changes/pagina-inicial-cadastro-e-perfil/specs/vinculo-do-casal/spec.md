# Spec Delta

## Purpose
Define como duas contas pessoais formam um casal por código, como qualquer um dos dois desliga o vínculo e o que
acontece com os dados do casal depois disso.

## ADDED Requirements

### Requirement: Desde quando o casal está junto
Ao criar o casal, o sistema SHALL gravar nele o mês/ano de início do perfil de quem criou. Ao entrar pelo código, se o
casal ainda não tiver essa data, o sistema SHALL gravar a de quem entrou. Se ninguém informou, o casal MUST ficar com a
situação "data não informada", nunca com uma data inventada.

#### Scenario: Quem cria já informou a data
- **WHEN** uma pessoa com mês/ano de início "2019-04" cria o casal
- **THEN** o casal fica com "2019-04"

#### Scenario: Quem entra completa a data que faltava
- **WHEN** o casal foi criado sem data e entra uma pessoa com "2021-08" no perfil
- **THEN** o casal fica com "2021-08"

#### Scenario: Data de quem entra não substitui a do casal
- **WHEN** o casal tem "2019-04" e entra uma pessoa com "2020-01" no perfil
- **THEN** o casal continua com "2019-04"

#### Scenario: Nenhum dos dois informou
- **WHEN** o casal é formado por duas pessoas sem mês/ano de início
- **THEN** o casal fica sem data, distinguível de uma data informada
