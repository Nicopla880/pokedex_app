/// Capitalizes the first letter of [name] (e.g. "pikachu" -> "Pikachu").
String formatPokemonName(String name) =>
    name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

/// Formats a Pokédex number as "#025".
String formatPokemonNumber(int id) => '#${id.toString().padLeft(3, '0')}';

/// Turns an API stat name into a readable label
/// ("hp" -> "HP", "special-attack" -> "Special Attack").
String formatStatLabel(String raw) {
  if (raw == 'hp') return 'HP';
  return raw
      .split('-')
      .where((w) => w.isNotEmpty)
      .map(formatPokemonName)
      .join(' ');
}
