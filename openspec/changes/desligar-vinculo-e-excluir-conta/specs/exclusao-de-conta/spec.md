# Spec Delta

## Purpose
Define como uma pessoa exclui a própria conta dentro do app e o efeito disso sobre o casal e sobre o parceiro.

## ADDED Requirements

### Requirement: Excluir a própria conta
O sistema SHALL permitir que a pessoa exclua a própria conta dentro do app, com confirmação explícita. Ao excluir, a
conta e os dados de perfil MUST deixar de existir imediatamente e o login com ela MUST deixar de funcionar. Nenhuma
pessoa MUST conseguir excluir a conta de outra.

#### Scenario: Exclusão confirmada
- **WHEN** a pessoa confirma a exclusão da própria conta
- **THEN** a conta deixa de existir e o app volta para a tela de entrar

#### Scenario: Exclusão da conta de outra pessoa
- **WHEN** uma pessoa tenta excluir a conta do parceiro
- **THEN** o sistema recusa a operação

### Requirement: Exclusão de conta desliga o vínculo
Se a conta excluída estiver num casal ativo, o sistema MUST desligar o vínculo como no desligamento comum: o parceiro
fica sem casal e recebe os 7 dias para baixar todas as fotos do casal, inclusive as enviadas pela conta excluída.

#### Scenario: Parceiro mantém as fotos no prazo
- **WHEN** uma pessoa de um casal ativo exclui a conta
- **THEN** o parceiro fica sem casal e, durante 7 dias, consegue baixar todas as fotos do casal

#### Scenario: Conta sem casal
- **WHEN** uma pessoa sem casal exclui a conta
- **THEN** a conta é excluída sem afetar nenhum casal

### Requirement: Oferta de baixar antes de excluir
Antes de confirmar a exclusão da conta ou o desligamento do vínculo, o app SHALL informar que os dados do casal serão
apagados em 7 dias e oferecer baixar as fotos do casal para o aparelho.

#### Scenario: Pessoa baixa as fotos antes de confirmar
- **WHEN** a pessoa abre a confirmação de desligar o vínculo ou de excluir a conta e escolhe baixar as fotos
- **THEN** as fotos do casal são salvas na galeria do aparelho e a confirmação continua disponível
