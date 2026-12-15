/// Sample JSON with the real PokéAPI shape (trimmed).
const pageJson = <String, dynamic>{
  'count': 1302,
  'next': 'https://pokeapi.co/api/v2/pokemon?offset=2&limit=2',
  'previous': null,
  'results': [
    {'name': 'bulbasaur', 'url': 'https://pokeapi.co/api/v2/pokemon/1/'},
    {'name': 'ivysaur', 'url': 'https://pokeapi.co/api/v2/pokemon/2/'},
  ],
};

const detailJson = <String, dynamic>{
  'id': 25,
  'name': 'pikachu',
  'height': 4,
  'weight': 60,
  'abilities': [
    {
      'is_hidden': false,
      'slot': 1,
      'ability': {
        'name': 'static',
        'url': 'https://pokeapi.co/api/v2/ability/9/',
      },
    },
    {
      'is_hidden': true,
      'slot': 3,
      'ability': {
        'name': 'lightning-rod',
        'url': 'https://pokeapi.co/api/v2/ability/31/',
      },
    },
  ],
  'types': [
    {
      'slot': 1,
      'type': {'name': 'electric', 'url': 'https://pokeapi.co/api/v2/type/13/'},
    },
  ],
  'stats': [
    {
      'base_stat': 35,
      'effort': 0,
      'stat': {'name': 'hp', 'url': 'https://pokeapi.co/api/v2/stat/1/'},
    },
    {
      'base_stat': 55,
      'effort': 0,
      'stat': {'name': 'attack', 'url': 'https://pokeapi.co/api/v2/stat/2/'},
    },
  ],
  'sprites': {
    'front_default': 'https://example.com/front.png',
    'other': {
      'official-artwork': {
        'front_default': 'https://example.com/artwork/25.png',
      },
    },
  },
};

/// Response of `/pokemon?limit=100000&offset=0` (trimmed).
const indexJson = <String, dynamic>{
  'count': 3,
  'next': null,
  'previous': null,
  'results': [
    {'name': 'bulbasaur', 'url': 'https://pokeapi.co/api/v2/pokemon/1/'},
    {'name': 'pikachu', 'url': 'https://pokeapi.co/api/v2/pokemon/25/'},
    {'name': 'raichu', 'url': 'https://pokeapi.co/api/v2/pokemon/26/'},
  ],
};
