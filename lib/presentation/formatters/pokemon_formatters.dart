/// Capitalizes the first letter of [text] (e.g. "pikachu" -> "Pikachu").
String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// Display name of a Pokémon ("pikachu" -> "Pikachu").
String formatPokemonName(String name) => capitalize(name);

/// Formats a Pokédex number as "#025".
String formatPokemonNumber(int id) => '#${id.toString().padLeft(3, '0')}';

/// Turns an API stat name into a readable label
/// ("hp" -> "HP", "special-attack" -> "Special Attack").
String formatStatLabel(String raw) {
  if (raw == 'hp') return 'HP';
  return raw.split('-').where((w) => w.isNotEmpty).map(capitalize).join(' ');
}

/// Formats a height in meters ("0.4 m").
String formatHeight(double meters) => '${meters.toStringAsFixed(1)} m';

/// Formats a weight in kilograms ("6.0 kg").
String formatWeight(double kilograms) => '${kilograms.toStringAsFixed(1)} kg';
