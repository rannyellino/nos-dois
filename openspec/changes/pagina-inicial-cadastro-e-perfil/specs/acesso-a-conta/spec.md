# Spec Delta

## Purpose
Define a página inicial do app, como cada pessoa cria a própria conta e entra (com Google ou com e-mail e senha) e
para qual tela vai depois de entrar, conforme o que ainda falta no perfil e no casal.

## ADDED Requirements

### Requirement: Página inicial para quem não está conectado
O app SHALL mostrar uma página inicial a quem não tem sessão válida, com o nome "Nós Dois", uma frase sobre o app e as
opções "Criar conta com e-mail" e "Já tenho conta". A opção "Continuar com Google" MUST aparecer no Android e MUST NOT
aparecer no iOS enquanto o app não oferecer "Entrar com Apple".

#### Scenario: Pessoa sem sessão abre o app
- **WHEN** o app abre sem sessão salva
- **THEN** a página inicial aparece com "Criar conta com e-mail" e "Já tenho conta"

#### Scenario: Google só no Android
- **WHEN** a página inicial é mostrada no Android e depois no iOS
- **THEN** "Continuar com Google" aparece no Android e não aparece no iOS

### Requirement: Criar conta com e-mail e senha
O sistema SHALL criar uma conta pessoal a partir de nome, e-mail e senha de pelo menos 8 caracteres e já deixar a
pessoa conectada. Um e-mail que já tem conta MUST ser recusado com mensagem que convida a entrar em vez de criar.

#### Scenario: Cadastro com dados válidos
- **WHEN** a pessoa envia nome, e-mail novo e senha de 8 caracteres ou mais
- **THEN** a conta é criada e a pessoa fica conectada

#### Scenario: Dados inválidos não saem do aparelho
- **WHEN** a pessoa deixa o nome vazio, digita um e-mail sem "@" ou uma senha com menos de 8 caracteres
- **THEN** o app mostra o erro junto ao campo e não envia nada ao servidor

#### Scenario: E-mail já cadastrado
- **WHEN** a pessoa tenta criar conta com um e-mail que já tem conta
- **THEN** o app mostra uma mensagem sugerindo "Já tenho conta" e não cria outra conta

### Requirement: Entrar com e-mail e senha
O sistema SHALL conectar a pessoa que informar e-mail e senha corretos. Com e-mail ou senha errados, a mensagem MUST
ser a mesma nos dois casos, para não revelar se o e-mail tem conta.

#### Scenario: Credenciais corretas
- **WHEN** a pessoa entra com e-mail e senha corretos
- **THEN** a pessoa fica conectada

#### Scenario: Credenciais erradas
- **WHEN** a pessoa entra com senha errada e depois com um e-mail que não tem conta
- **THEN** as duas tentativas mostram a mesma mensagem de "e-mail ou senha incorretos"

### Requirement: Continuar com Google
O sistema SHALL criar a conta na primeira vez que a pessoa continua com Google, preenchendo o nome e a foto a partir
da conta Google, e SHALL conectar a mesma conta nas vezes seguintes. Se a pessoa desistir no meio, o app MUST voltar à
página inicial sem erro e sem conta criada.

#### Scenario: Primeira vez com Google
- **WHEN** a pessoa autoriza o app na conta Google pela primeira vez
- **THEN** uma conta é criada com o nome da conta Google e a pessoa fica conectada

#### Scenario: Pessoa desiste do Google
- **WHEN** a pessoa fecha a tela do Google sem autorizar
- **THEN** o app volta à página inicial sem mensagem de erro

### Requirement: Sessão guardada com segurança
A sessão SHALL ficar salva no armazenamento seguro do aparelho, de modo que a pessoa continue conectada ao reabrir o
app, e MUST NOT ser gravada em armazenamento comum.

#### Scenario: Reabrir o app conectado
- **WHEN** a pessoa conectada fecha e reabre o app
- **THEN** o app abre já conectado, sem pedir login

### Requirement: Para onde a pessoa vai depois de entrar
Depois de conectada, o app SHALL levar a pessoa, nesta ordem: à etapa "Sobre você" se faltar um dado obrigatório do
perfil; senão, à tela de formar o casal se ela ainda não tiver casal; senão, à tela inicial do casal.

#### Scenario: Perfil incompleto
- **WHEN** uma pessoa conectada não tem interesses ou não informou desde quando estão juntos
- **THEN** o app mostra a etapa "Sobre você", mesmo que ela já tenha casal

#### Scenario: Perfil completo sem casal
- **WHEN** uma pessoa com perfil completo ainda não tem casal
- **THEN** o app mostra a tela de criar o casal ou entrar com código

#### Scenario: Perfil completo com casal
- **WHEN** uma pessoa com perfil completo já tem casal
- **THEN** o app mostra a tela inicial do casal
