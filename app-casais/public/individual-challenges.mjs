import { challengeForDate } from './activities.mjs';

export const individualChallenges = [
  {
    id: 'individual-1',
    title: 'Dê nome ao que você sente',
    duration: '5 min',
    description: 'Em três linhas, escreva o que você sente agora, o que pode ter contribuído para isso e o que faria bem a você hoje.',
  },
  {
    id: 'individual-2',
    title: 'Lembre um gesto de cuidado',
    duration: '5 min',
    description: 'Anote um gesto recente da sua dupla que fez diferença. Descreva o que aconteceu e por que você gostou daquele momento.',
  },
  {
    id: 'individual-3',
    title: 'Transforme uma queixa em pedido',
    duration: '10 min',
    description: 'Pense numa pequena frustração da rotina. Escreva um pedido concreto, começando pelo que você precisa e terminando com algo que a outra pessoa possa fazer.',
  },
  {
    id: 'individual-4',
    title: 'Reserve uma pausa para você',
    duration: '10 min',
    description: 'Escolha um horário para descansar hoje. Use esse tempo para algo simples que você gosta, como ouvir música ou tomar um café com calma.',
  },
  {
    id: 'individual-5',
    title: 'Separe o fato da interpretação',
    duration: '10 min',
    description: 'Lembre de um mal-entendido recente. Anote o que você observou, o que imaginou e uma pergunta que poderia esclarecer a situação.',
  },
  {
    id: 'individual-6',
    title: 'Cumpra um pequeno combinado',
    duration: '15 min',
    description: 'Escolha uma tarefa que você assumiu e avance uma etapa hoje. Se precisar de mais tempo, defina um prazo que consiga cumprir.',
  },
  {
    id: 'individual-7',
    title: 'Encontre palavras para um limite',
    duration: '10 min',
    description: 'Pense numa situação em que você precisa de mais tempo ou espaço. Ensaie uma frase curta para explicar esse limite com clareza e respeito.',
  },
  {
    id: 'individual-8',
    title: 'Desacelere antes de responder',
    duration: '5 min',
    description: 'Escolha uma conversa que costuma deixar você com pressa de responder. Imagine-se fazendo uma pausa e repetindo o que entendeu antes de falar.',
  },
  {
    id: 'individual-9',
    title: 'Reconheça uma qualidade sua',
    duration: '5 min',
    description: 'Anote uma qualidade que você coloca na relação e lembre de uma situação em que ela apareceu. Pense em como usar essa qualidade hoje.',
  },
  {
    id: 'individual-10',
    title: 'Prepare um pedido de desculpas',
    duration: '10 min',
    description: 'Pense em algo que você poderia ter feito de outro jeito. Se fizer sentido, escreva um pedido de desculpas que diga o que aconteceu e o que você pretende mudar.',
  },
  {
    id: 'individual-11',
    title: 'Cuide de um interesse seu',
    duration: '15 min',
    description: 'Dedique alguns minutos a uma atividade de que você gosta, como desenhar, ler ou caminhar. Observe como você se sente depois.',
  },
  {
    id: 'individual-12',
    title: 'Aprenda com uma conversa boa',
    duration: '10 min',
    description: 'Lembre de uma conversa difícil que acabou bem. Identifique algo que você fez e que ajudou, como ouvir até o fim ou propor uma solução simples.',
  },
  {
    id: 'individual-13',
    title: 'Faça um gesto prático',
    duration: '15 min',
    description: 'Escolha algo pequeno que facilite o dia da sua dupla e que você possa fazer por conta própria, como organizar um item que os dois usam.',
  },
  {
    id: 'individual-14',
    title: 'Escolha o que quer repetir',
    duration: '10 min',
    description: 'Relembre os últimos dias e anote um hábito seu que fez bem à relação. Escolha um momento da próxima semana para praticá-lo de novo.',
  },
];

export function individualChallengeFor(date) {
  return challengeForDate(date, individualChallenges);
}
