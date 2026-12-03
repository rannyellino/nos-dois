# Spec Delta

## Purpose
Define como duas contas pessoais formam um casal por código, como qualquer um dos dois desliga o vínculo e o que
acontece com os dados do casal depois disso.

## ADDED Requirements

### Requirement: Tela "O espaço de vocês"
Quem tem perfil completo e ainda não tem casal SHALL ver a tela "O espaço de vocês" com duas opções: "Criar espaço"
e "Entrar com código". O código MUST aceitar letras minúsculas e ser recusado no próprio aparelho se não tiver 6
caracteres.

#### Scenario: Código curto
- **WHEN** a pessoa digita "ABC" e toca em "Entrar"
- **THEN** o app mostra que o código tem 6 caracteres e não chama o servidor

#### Scenario: Código inexistente
- **WHEN** a pessoa envia um código de 6 caracteres que não existe
- **THEN** o app mostra "Código não encontrado." e continua na mesma tela

### Requirement: Convidar enquanto o par não entrou
Enquanto o casal tiver só uma pessoa, a barra de cima SHALL mostrar "Convidar", que abre uma janela com o código do
casal e "Copiar código". Copiar MUST colocar o código na área de transferência e mostrar "Código copiado.".

#### Scenario: Copiar o código
- **WHEN** quem criou o casal toca em "Convidar" e depois em "Copiar código"
- **THEN** o código do casal fica na área de transferência e aparece "Código copiado."

#### Scenario: Casal completo não mostra convite
- **WHEN** o casal já tem as duas pessoas
- **THEN** a barra de cima não mostra "Convidar"

### Requirement: Aviso de conectados
Quando a segunda pessoa entra pelo código, as duas SHALL receber "Vocês estão conectados.": quem entrou, logo depois
de entrar; quem criou, assim que a entrada acontece, sem precisar recarregar ou reabrir o app.

#### Scenario: Quem criou está com o app aberto
- **WHEN** quem criou o casal está com o app aberto e o par entra pelo código
- **THEN** quem criou vê "Vocês estão conectados." e o "Convidar" some

#### Scenario: Quem criou abre o app depois
- **WHEN** o par entrou enquanto quem criou estava com o app fechado
- **THEN** ao abrir, quem criou já vê o casal completo, sem "Convidar"

### Requirement: Só o próprio casal avisa
O aviso de conectados SHALL depender só de mudanças no casal da própria pessoa. Uma conta MUST NOT receber eventos de
casal de outras pessoas.

#### Scenario: Casal de outra pessoa muda
- **WHEN** alguém entra no casal de outras duas pessoas
- **THEN** quem não faz parte desse casal não recebe nenhum evento ou aviso
