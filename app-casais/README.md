# Entre Nós

Primeiro protótipo de um aplicativo para casais, com interface adaptada ao celular e ao computador.

- Um desafio original por dia para praticar escuta, cuidado e parceria. O ciclo tem 21 desafios. A conclusão é compartilhada pelo casal e conta uma vez por dia para os diamantes e a sequência.
- Um desafio individual por dia em um ciclo de 14 propostas. A sequência individual só aparece no próprio perfil.
- Recados de carinho, incentivo ou declaração. A dupla recebe um aviso com o recado dentro do app e pode marcá-lo como lido.
- Agenda compartilhada para organizar compromissos e momentos do casal.
- Diário individual. Cada pessoa pode escrever, consultar e excluir as próprias anotações pelo seu perfil.

Os desafios são exercícios de convivência. Um eventual encaminhamento profissional opcional fica para uma etapa futura.

## Rodar no computador

Use o Node.js 24 ou superior e inicie o servidor na pasta `app-casais` com o comando abaixo.

```powershell
node server.mjs
```

Acesse [Entre Nós](http://127.0.0.1:4173). O servidor usa apenas módulos do Node.js e dispensa instalação de dependências.

## Vincular duas pessoas

1. Na primeira janela, informe seu nome, crie o espaço do casal e copie o código de convite.
2. Abra o aplicativo em outro perfil de navegador, em uma janela anônima ou em outro dispositivo que tenha acesso ao mesmo servidor. Informe o nome da segunda pessoa e entre com o código.
3. Confira a agenda, o desafio do dia e os diários nos dois perfis. A tela de quem criou o espaço mostra o vínculo automaticamente. O código de convite é de uso único.

Use sessões de navegador diferentes para simular as duas pessoas no mesmo computador. Abas comuns do mesmo perfil compartilham a sessão.

## Testar em dois aparelhos na mesma rede

No PowerShell, defina o endereço de escuta antes de iniciar o servidor para permitir o acesso pela rede local.

```powershell
$env:HOST = '0.0.0.0'
node server.mjs
```

No segundo aparelho, abra `http://IP-DO-COMPUTADOR:4173`, substituindo `IP-DO-COMPUTADOR` pelo endereço IPv4 do primeiro aparelho. Se o firewall do Windows solicitar uma permissão, permita a porta 4173 na rede privada usada para o teste.

## Dados e testes

Os dados são gravados em `.data/state.json`. `COUPLES_DATA_PATH` permite apontar para outro arquivo JSON, e `PORT` troca a porta do servidor. O diário é separado por perfil no aplicativo. Quem administra o computador que roda o servidor tem acesso ao arquivo local. Use dados fictícios no protótipo. Hospedagem externa, autenticação independente do navegador e recuperação de conta ficam para uma etapa posterior.

Use o comando abaixo para rodar os testes na pasta do aplicativo.

```powershell
node --test server.test.mjs
```
