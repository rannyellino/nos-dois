const rotationStart = Date.parse('2026-12-01');
const dayInMilliseconds = 86_400_000;

export const activities = [
  {
    id: 'activity-1',
    title: 'Cozinhem algo juntos',
    duration: '25 min',
    description: 'Escolham uma receita simples e dividam o preparo. Enquanto cozinham, cada pessoa conta uma coisa boa do seu dia.',
  },
  {
    id: 'activity-2',
    title: 'Uma foto do cotidiano',
    duration: '10 min',
    description: 'Tirem uma foto de um momento simples de hoje. Depois, contem um ao outro o que gostariam de lembrar dele.',
  },
  {
    id: 'activity-3',
    title: 'Dez minutos de escuta',
    duration: '10 min',
    description: 'Cada pessoa tem cinco minutos para contar como está chegando a este encontro. Quem escuta faz uma pergunta antes de compartilhar a sua vez.',
  },
  {
    id: 'activity-4',
    title: 'Uma lembrança boa',
    duration: '15 min',
    description: 'Escolham uma lembrança de vocês que dá vontade de revisitar. Contem o que cada um percebeu naquele dia.',
  },
  {
    id: 'activity-5',
    title: 'Uma gentileza combinada',
    duration: '10 min',
    description: 'Digam um pequeno gesto que faria diferença nesta semana. Escolham juntos um momento em que dá para colocá-lo em prática.',
  },
  {
    id: 'activity-6',
    title: 'Uma caminhada a dois',
    duration: '20 min',
    description: 'Façam um caminho curto juntos, no ritmo de vocês. Cada pessoa escolhe um detalhe do trajeto para mostrar à outra.',
  },
  {
    id: 'activity-7',
    title: 'Uma pausa sem telas',
    duration: '15 min',
    description: 'Guardem os celulares, escolham algo para beber e conversem sobre uma coisa que gostariam de fazer juntos no próximo mês.',
  },
  {
    id: 'activity-8',
    title: 'Dividam uma tarefa da semana',
    duration: '15 min',
    description: 'Escolham uma tarefa da rotina. Dividam quem vai lembrar, organizar e executar cada etapa de acordo com o tempo de cada pessoa.',
  },
  {
    id: 'activity-9',
    title: 'Escuta ou ajuda?',
    duration: '10 min',
    description: 'Cada pessoa conta um desafio pequeno que está vivendo. Antes de responder, a outra pergunta se pode ajudar ouvindo, pensando junto ou dando uma mão.',
  },
  {
    id: 'activity-10',
    title: 'Reconheçam um gesto',
    duration: '5 min',
    description: 'Cada pessoa agradece por algo concreto que a outra fez nos últimos dias e conta o que aquele gesto facilitou.',
  },
  {
    id: 'activity-11',
    title: 'Guardem um tempo para si',
    duration: '10 min',
    description: 'Cada pessoa escolhe um momento da semana para descansar ou fazer algo de que gosta. Combinem como apoiar esse tempo um do outro.',
  },
  {
    id: 'activity-12',
    title: 'Conheçam um interesse da dupla',
    duration: '15 min',
    description: 'Cada pessoa apresenta uma música, um jogo ou um passatempo de que gosta. Escolham uma sugestão para experimentar juntos e conversem sobre o que chamou a atenção.',
  },
  {
    id: 'activity-13',
    title: 'Façam um plano B',
    duration: '10 min',
    description: 'Pensem em um programa que querem fazer a dois. Escolham também uma alternativa simples para o caso de o tempo, o dinheiro ou a disposição mudarem.',
  },
  {
    id: 'activity-14',
    title: 'Combinem uma pausa',
    duration: '10 min',
    description: 'Em um momento tranquilo, escolham uma frase para pedir uma pausa numa conversa difícil. Combinem como decidir juntos quando retomar.',
  },
  {
    id: 'activity-15',
    title: 'Celebrem uma pequena conquista',
    duration: '10 min',
    description: 'Cada pessoa conta algo recente de que se orgulha. Escolham uma forma simples de celebrar as duas conquistas, como um brinde ou uma música.',
  },
  {
    id: 'activity-16',
    title: 'Preparem a semana em dupla',
    duration: '15 min',
    description: 'Olhem a agenda e identifiquem um dia mais puxado para cada pessoa. Combinem uma ajuda prática que caiba na rotina de vocês.',
  },
  {
    id: 'activity-17',
    title: 'Ensinem algo um ao outro',
    duration: '15 min',
    description: 'Façam turnos para ensinar algo pequeno, como uma dobradura, um passo de dança ou um atalho no celular. Deem tempo para a outra pessoa experimentar.',
  },
  {
    id: 'activity-18',
    title: 'Cuidem de um cantinho',
    duration: '20 min',
    description: 'Escolham um espaço que os dois usam e uma pequena melhoria que conseguem fazer hoje. Decidam juntos o que mudar e dividam o trabalho.',
  },
  {
    id: 'activity-19',
    title: 'Peçam ajuda com clareza',
    duration: '10 min',
    description: 'Cada pessoa faz um pedido concreto para a semana. Quem ouve diz o que consegue oferecer e, se precisar, propõe outro jeito de ajudar.',
  },
  {
    id: 'activity-20',
    title: 'Deem o primeiro passo juntos',
    duration: '15 min',
    description: 'Escolham um objetivo pequeno em comum. Dividam o primeiro passo em duas ações, uma para cada pessoa, e combinem quando vão fazê-las.',
  },
  {
    id: 'activity-21',
    title: 'Revisem a semana com carinho',
    duration: '15 min',
    description: 'Cada pessoa conta um momento em que se sentiu acompanhada e sugere um ajuste para a próxima semana. Escolham juntos uma coisa para experimentar.',
  },
];

export function activityFor(date) {
  return challengeForDate(date, activities);
}

export function challengeForDate(date, challenges) {
  const day = Math.floor((Date.parse(date) - rotationStart) / dayInMilliseconds);
  return challenges[((day % challenges.length) + challenges.length) % challenges.length];
}
