# Spec Delta

## Purpose
Define como duas contas pessoais formam um casal por código, como qualquer um dos dois desliga o vínculo e o que
acontece com os dados do casal depois disso.

## ADDED Requirements

### Requirement: Formação do casal por código
O sistema SHALL permitir que uma conta sem casal crie um casal e receba um código de convite de 6 caracteres, e que
outra conta sem casal entre nele digitando esse código. Um casal MUST ter no máximo 2 pessoas e uma conta MUST estar em
no máximo um casal ativo.

#### Scenario: Parceiro entra pelo código
- **WHEN** uma conta sem casal envia o código de um casal ativo com 1 pessoa
- **THEN** a conta passa a fazer parte desse casal e os dois veem os mesmos dados do casal

#### Scenario: Casal completo recusa terceira pessoa
- **WHEN** uma conta envia o código de um casal que já tem 2 pessoas
- **THEN** o sistema recusa a entrada com mensagem de casal completo

#### Scenario: Conta já ligada não forma outro casal
- **WHEN** uma conta que já está num casal ativo tenta criar ou entrar em outro casal
- **THEN** o sistema recusa a operação

### Requirement: Desligar o vínculo
O sistema SHALL permitir que qualquer pessoa de um casal ativo desligue o vínculo sozinha, sem aprovação da outra. Ao
desligar, as duas contas MUST ficar sem casal imediatamente, e o casal MUST passar a ter uma data de exclusão
definitiva 7 dias depois do desligamento.

#### Scenario: Uma pessoa desliga o vínculo
- **WHEN** uma pessoa de um casal ativo pede para desligar o vínculo
- **THEN** as duas contas ficam sem casal e o sistema informa a data em que os dados do casal serão apagados

#### Scenario: Contas ficam livres para um novo casal
- **WHEN** o vínculo foi desligado
- **THEN** cada uma das duas contas consegue criar ou entrar em um novo casal

#### Scenario: Código de casal desligado não funciona
- **WHEN** alguém envia o código de um casal que foi desligado
- **THEN** o sistema recusa a entrada como código inexistente

### Requirement: Casal desligado não recebe conteúdo novo
Depois do desligamento, o sistema MUST recusar fotos, respostas e sugestões do dia novas para o casal desligado.

#### Scenario: Foto nova depois de desligar
- **WHEN** uma das pessoas do casal desligado tenta enviar uma foto sem estar num casal ativo
- **THEN** o sistema recusa o envio

### Requirement: Prazo de 7 dias para baixar as fotos
Durante os 7 dias depois do desligamento, as duas pessoas que faziam parte do casal SHALL conseguir listar e baixar,
em tamanho original, todas as fotos do casal desligado, e ver a data da exclusão definitiva. Nenhuma outra conta MUST
ter acesso a essas fotos.

#### Scenario: Ex-parceiros veem as fotos no prazo
- **WHEN** uma das duas pessoas lista as fotos do casal desligado dentro do prazo
- **THEN** recebe todas as fotos do casal, inclusive as enviadas pela outra pessoa

#### Scenario: Terceiros não veem as fotos
- **WHEN** uma conta que nunca fez parte do casal tenta listar ou abrir as fotos do casal desligado
- **THEN** o sistema não devolve nenhuma foto

#### Scenario: Fotos do casal novo não se misturam
- **WHEN** uma pessoa que desligou o vínculo forma um novo casal e abre as fotos do casal atual
- **THEN** vê só as fotos do casal atual

### Requirement: Exclusão definitiva depois do prazo
Quando a data de exclusão definitiva passar, o sistema SHALL apagar tudo do casal: fotos com os arquivos, respostas,
sugestões do dia e o próprio casal. A exclusão MUST acontecer sem ação de ninguém, no máximo 24 horas depois do prazo.

#### Scenario: Prazo vencido
- **WHEN** a rotina de limpeza roda depois da data de exclusão definitiva de um casal
- **THEN** o casal, as fotos, os arquivos das fotos, as respostas e as sugestões do dia desse casal deixam de existir

#### Scenario: Casal ativo não é apagado
- **WHEN** a rotina de limpeza roda
- **THEN** nenhum dado de casal ativo ou ainda dentro do prazo é apagado
