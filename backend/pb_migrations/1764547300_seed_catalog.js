/// <reference path="../pb_data/types.d.ts" />

// Catálogo inicial de interesses e sugestões. O resto é curado pelo painel admin (activities.active liga/desliga).
migrate((app) => {
  const interestsCol = app.findCollectionByNameOrId("interests");
  const activitiesCol = app.findCollectionByNameOrId("activities");

  const interests = [
    ["Filmes", "filmes_series"], ["Séries", "filmes_series"], ["Terror", "filmes_series"],
    ["Comédia", "filmes_series"], ["Romance", "filmes_series"], ["Documentários", "filmes_series"],
    ["Música", "musica"], ["Shows", "musica"],
    ["Videogames", "jogos"], ["Jogos de tabuleiro", "jogos"],
    ["Livros", "leitura"],
    ["Corrida", "esportes"], ["Academia", "esportes"], ["Futebol", "esportes"],
    ["Cozinhar", "gastronomia"], ["Restaurantes", "gastronomia"], ["Vinhos e drinks", "gastronomia"],
    ["Viagens", "viagem"], ["Trilhas", "natureza"], ["Praia", "natureza"],
    ["Fotografia", "arte"], ["Desenho e pintura", "arte"], ["Dança", "arte"],
  ];
  const id = {};
  for (const [name, category] of interests) {
    const r = new Record(interestsCol);
    r.set("name", name);
    r.set("category", category);
    app.save(r);
    id[name] = r.id;
  }

  const activities = [
    ["activity", "Jantar sem celular", "Preparem ou peçam um jantar e deixem os celulares em outro cômodo até o fim da refeição.", ["Cozinhar", "Restaurantes"], 60],
    ["activity", "Receita nova a quatro mãos", "Escolham juntos uma receita que nenhum dos dois fez e cozinhem dividindo as tarefas.", ["Cozinhar"], 90],
    ["activity", "Caminhada de fim de tarde", "Saiam para caminhar 30 minutos sem destino; cada um escolhe uma rua para virar.", ["Corrida", "Trilhas"], 30],
    ["activity", "Noite de jogo", "Um jogo de tabuleiro ou cooperativo no videogame. Quem perder escolhe a sobremesa.", ["Jogos de tabuleiro", "Videogames"], 60],
    ["activity", "Playlist do casal", "Cada um adiciona 5 músicas que lembram momentos de vocês e ouçam juntos contando o porquê.", ["Música"], 40],
    ["activity", "Retrato um do outro", "Tirem uma foto um do outro do jeito que cada um enxerga o parceiro — e registrem aqui.", ["Fotografia"], 20],
    ["activity", "Planejar a próxima viagem", "Escolham um destino possível e montem um roteiro de três dias, mesmo que seja só um sonho por enquanto.", ["Viagens"], 45],
    ["activity", "Dancem na sala", "Uma música, a luz baixa e a sala livre. Sem plateia, sem vergonha.", ["Dança", "Música"], 15],
    ["conversation", "O melhor dia que tivemos", "Cada um conta qual foi o melhor dia que viveram juntos e o detalhe que mais marcou.", [], 15],
    ["conversation", "Algo que nunca te contei", "Contem uma história da infância que o outro ainda não conhece.", [], 15],
    ["conversation", "Sonhos para os próximos 5 anos", "O que cada um quer viver nos próximos 5 anos — sozinho e como casal?", ["Viagens"], 20],
    ["conversation", "Pequenos gestos", "Qual gesto simples do outro faz você se sentir amado(a)? E qual você gostaria de receber mais?", [], 15],
    ["conversation", "Se pudéssemos morar em qualquer lugar", "Onde seria, como seria a casa e como seria um dia comum por lá?", ["Viagens", "Praia"], 15],
    ["conversation", "O livro ou filme que nos define", "Se a história de vocês fosse um livro ou filme, qual seria e por quê?", ["Livros", "Filmes"], 15],
    ["entertainment", "Maratona de comédia romântica", "Escolham uma comédia romântica clássica e comparem com a história de vocês.", ["Comédia", "Romance", "Filmes"], 120],
    ["entertainment", "Sessão de terror com pipoca", "Um filme de terror, luz apagada e um cobertor só para os dois.", ["Terror", "Filmes"], 120],
    ["entertainment", "Documentário e debate", "Assistam a um documentário sobre um tema que nenhum dos dois conhece e conversem no final.", ["Documentários"], 100],
    ["entertainment", "Primeiro episódio de uma série nova", "Escolham juntos uma série que nenhum dos dois viu e assistam ao primeiro episódio.", ["Séries"], 60],
    ["entertainment", "Show ao vivo em casa", "Procurem a gravação de um show de um artista que os dois gostam e assistam como se estivessem lá.", ["Shows", "Música"], 90],
  ];
  for (const [kind, title, description, tags, duration] of activities) {
    const r = new Record(activitiesCol);
    r.set("kind", kind);
    r.set("title", title);
    r.set("description", description);
    r.set("interests", tags.map((t) => id[t]));
    r.set("duration_min", duration);
    r.set("active", true);
    app.save(r);
  }
}, (app) => {
  for (const name of ["activities", "interests"]) {
    for (const r of app.findAllRecords(name)) {
      app.delete(r);
    }
  }
});
