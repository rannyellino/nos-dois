# Spec Delta

## Purpose
Define os dados "Sobre você" de cada pessoa (interesses, desde quando o casal está junto, filhos, onde mora e
profissão), quais são obrigatórios, como cada um registra "prefiro não dizer" e quem pode ver esses dados.

## ADDED Requirements

### Requirement: Aba Perfil mostra o "Sobre você"
A aba Perfil SHALL mostrar nome, interesses, desde quando estão juntos, filhos, onde mora e profissão da própria
pessoa. Dado não respondido MUST aparecer como "Não informado" e dado recusado como "Prefiro não dizer", nunca como
espaço vazio.

#### Scenario: Três situações dos opcionais
- **WHEN** a pessoa respondeu filhos, marcou "prefiro não dizer" em profissão e pulou onde mora
- **THEN** o Perfil mostra a resposta de filhos, "Prefiro não dizer" em profissão e "Não informado" em onde mora

### Requirement: Perfil mostra o casal
A aba Perfil SHALL mostrar o primeiro nome do par e desde quando o casal está junto. Sem data no casal, MUST aparecer
"Data não informada"; com o par ainda sem entrar, MUST aparecer "Esperando seu par entrar".

#### Scenario: Casal sem data
- **WHEN** o casal não tem "juntos desde"
- **THEN** o Perfil mostra "Data não informada"

#### Scenario: Par ainda não entrou
- **WHEN** o casal tem só a própria pessoa
- **THEN** o Perfil mostra "Esperando seu par entrar" no lugar do nome do par

### Requirement: Editar o perfil
"Editar" SHALL abrir os passos do "Sobre você" já preenchidos com os dados atuais. Salvar MUST seguir as mesmas
regras do cadastro (obrigatórios, datas, estado e cidade, "prefiro não dizer"), e cancelar MUST deixar o perfil como
estava.

#### Scenario: Corrigir a profissão
- **WHEN** a pessoa edita, troca a profissão e salva
- **THEN** o Perfil mostra a profissão nova e aparece "Perfil atualizado."

#### Scenario: Cancelar a edição
- **WHEN** a pessoa edita, muda o nome e volta sem salvar
- **THEN** o perfil continua com o nome antigo

#### Scenario: Edição sem interesse
- **WHEN** a pessoa tira todos os interesses e tenta salvar
- **THEN** o app mostra que precisa de pelo menos um interesse e não salva

### Requirement: Sair da conta
A aba Perfil SHALL ter "Sair", que encerra a sessão no aparelho e leva à página inicial, sem apagar nenhum dado.

#### Scenario: Sair
- **WHEN** a pessoa toca em "Sair"
- **THEN** o app mostra a página inicial e, ao entrar de novo, o perfil e o casal continuam iguais
