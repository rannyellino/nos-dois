# Spec Delta

## Purpose
Define a moldura do app depois que o casal está formado: barra de cima com a marca, abas Hoje, Fotos e Perfil e o
jeito padrão de dar avisos curtos.

## ADDED Requirements

### Requirement: Barra de cima com a marca
Todas as abas SHALL mostrar no topo o símbolo e o nome "Nós Dois", anunciados juntos como "Nós Dois" pelo leitor de
tela.

#### Scenario: Marca em todas as abas
- **WHEN** a pessoa passa por Hoje, Fotos e Perfil
- **THEN** o topo mostra o símbolo e "Nós Dois" nas três

### Requirement: Abas do app
O app SHALL ter três abas fixas embaixo, nesta ordem: Hoje, Fotos e Perfil, cada uma com ícone e texto. A aba atual
MUST ficar destacada, e trocar de aba MUST manter o que cada aba já tinha carregado.

#### Scenario: Abre na aba Hoje
- **WHEN** uma pessoa com casal formado abre o app
- **THEN** a aba Hoje está selecionada

#### Scenario: Voltar para uma aba mantém o estado
- **WHEN** a pessoa rola as fotos, vai para Perfil e volta para Fotos
- **THEN** Fotos aparece onde estava, sem recarregar do zero

### Requirement: Avisos curtos
Confirmações SHALL aparecer como aviso curto na parte de baixo, acima das abas, sem tirar o foco do que a pessoa está
fazendo, e o leitor de tela MUST anunciar o texto do aviso.

#### Scenario: Aviso anunciado
- **WHEN** o app mostra "Código copiado."
- **THEN** o aviso aparece acima das abas e o leitor de tela anuncia "Código copiado."
