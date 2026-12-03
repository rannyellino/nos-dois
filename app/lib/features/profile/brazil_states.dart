/// As 27 UFs, na mesma lista do schema (backend/pb_migrations/1764806400_profile_and_oauth.js).
const brazilStates = <String, String>{
  'AC': 'Acre', 'AL': 'Alagoas', 'AP': 'Amapá', 'AM': 'Amazonas', 'BA': 'Bahia', 'CE': 'Ceará',
  'DF': 'Distrito Federal', 'ES': 'Espírito Santo', 'GO': 'Goiás', 'MA': 'Maranhão', 'MT': 'Mato Grosso',
  'MS': 'Mato Grosso do Sul', 'MG': 'Minas Gerais', 'PA': 'Pará', 'PB': 'Paraíba', 'PR': 'Paraná',
  'PE': 'Pernambuco', 'PI': 'Piauí', 'RJ': 'Rio de Janeiro', 'RN': 'Rio Grande do Norte',
  'RS': 'Rio Grande do Sul', 'RO': 'Rondônia', 'RR': 'Roraima', 'SC': 'Santa Catarina', 'SP': 'São Paulo',
  'SE': 'Sergipe', 'TO': 'Tocantins',
};

/// Rótulos em português das categorias do catálogo `interests`.
const interestCategories = <String, String>{
  'filmes_series': 'Filmes e séries', 'musica': 'Música', 'jogos': 'Jogos', 'leitura': 'Leitura',
  'esportes': 'Esportes', 'gastronomia': 'Gastronomia', 'viagem': 'Viagem', 'arte': 'Arte',
  'natureza': 'Natureza', 'outros': 'Outros',
};
