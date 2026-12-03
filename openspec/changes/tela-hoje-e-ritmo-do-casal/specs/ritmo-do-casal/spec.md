# Spec Delta

## Purpose
Define os diamantes, os dias seguidos e a semana do casal, calculados a partir das atividades do dia que o casal
concluiu, e como isso aparece no cartão "O ritmo de vocês".

## ADDED Requirements

### Requirement: Diamantes do casal
O casal SHALL ganhar 10 diamantes por dia em que a atividade do dia foi concluída. Cada dia MUST contar no máximo uma
vez, e a conversa do dia MUST NOT contar.

#### Scenario: Primeiro dia concluído
- **WHEN** um casal sem nenhum dia concluído conclui a atividade de hoje
- **THEN** o casal passa a ter 10 diamantes

#### Scenario: Conversa não vale diamante
- **WHEN** o casal marca só a conversa do dia como feita
- **THEN** os diamantes do casal não mudam

#### Scenario: Os dois concluem no mesmo dia
- **WHEN** as duas pessoas do casal tentam concluir a mesma atividade do dia
- **THEN** o casal ganha 10 diamantes, não 20

### Requirement: Dias seguidos
A sequência do casal SHALL ser o número de dias seguidos com a atividade do dia concluída, contando até hoje. Se hoje
ainda não foi concluído, a sequência que vem até ontem MUST continuar valendo até o fim do dia. Um dia inteiro sem
conclusão MUST zerar a sequência. O dia é o de Brasília.

#### Scenario: Sequência que inclui hoje
- **WHEN** o casal concluiu ontem, anteontem e hoje
- **THEN** a sequência é 3

#### Scenario: Hoje ainda em aberto
- **WHEN** o casal concluiu ontem e anteontem e ainda não concluiu hoje
- **THEN** a sequência é 2

#### Scenario: Um dia perdido
- **WHEN** o casal concluiu anteontem, não concluiu ontem e ainda não concluiu hoje
- **THEN** a sequência é 0

### Requirement: Semana do casal
O ritmo SHALL mostrar a semana atual de segunda a domingo, com o dia do mês, marcando os dias em que a atividade foi
concluída e destacando o dia de hoje.

#### Scenario: Semana com um dia concluído
- **WHEN** hoje é terça e o casal concluiu só a atividade de hoje
- **THEN** a semana mostra terça marcada e os outros dias sem marca

### Requirement: Ritmo só do próprio casal
Diamantes, sequência e semana SHALL ser calculados só com as atividades do casal de quem pede. Uma conta sem casal
MUST receber recusa, nunca números de outro casal.

#### Scenario: Casais separados
- **WHEN** o casal A concluiu 3 dias e o casal B nenhum
- **THEN** o casal B vê 0 diamantes e sequência 0

#### Scenario: Conta sem casal
- **WHEN** uma conta sem casal pede o ritmo
- **THEN** o servidor recusa com a mensagem de entrar num casal primeiro

### Requirement: Casal novo começa do zero
Um casal que ainda não concluiu nenhum dia SHALL ver 0 diamantes e 0 dias seguidos, com um texto que convida a
concluir a primeira atividade, nunca um cartão vazio.

#### Scenario: Primeiro acesso do casal
- **WHEN** um casal recém-formado abre a tela "Hoje"
- **THEN** o ritmo mostra 0 diamantes, 0 dias seguidos e o convite para concluir a primeira atividade
