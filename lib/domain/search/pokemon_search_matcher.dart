import 'package:pokedex_app/domain/entities/pokemon.dart';

/// Pure, local search over the Pokémon index.
///
/// - The query is normalized (trimmed, lowercased, leading `#` removed).
/// - An empty query returns no results.
/// - A numeric query matches ids: the exact id first, then ids starting with
///   those digits (by id).
/// - Any other query matches names containing the text, ranked exact >
///   starts-with > contains, then by id.
/// - Results are capped at [defaultLimit] by default.
abstract final class PokemonSearchMatcher {
  static const defaultLimit = 60;

  /// Trims, lowercases and strips a leading `#`.
  static String normalize(String query) {
    var q = query.trim().toLowerCase();
    if (q.startsWith('#')) q = q.substring(1).trim();
    return q;
  }

  static List<Pokemon> search(
    List<Pokemon> index,
    String query, {
    int limit = defaultLimit,
  }) {
    final q = normalize(query);
    if (q.isEmpty || limit <= 0) return const [];
    final matches = RegExp(r'^\d+$').hasMatch(q)
        ? _byId(index, q)
        : _byName(index, q);
    return matches.length > limit ? matches.sublist(0, limit) : matches;
  }

  static List<Pokemon> _byId(List<Pokemon> index, String digits) {
    // "025" and "25" are the same number.
    final target = int.tryParse(digits)?.toString() ?? digits;
    final exact = <Pokemon>[];
    final prefixed = <Pokemon>[];
    for (final p in index) {
      final id = p.id.toString();
      if (id == target) {
        exact.add(p);
      } else if (id.startsWith(target)) {
        prefixed.add(p);
      }
    }
    prefixed.sort((a, b) => a.id.compareTo(b.id));
    return [...exact, ...prefixed];
  }

  static List<Pokemon> _byName(List<Pokemon> index, String text) {
    final ranked = <(int, Pokemon)>[];
    for (final p in index) {
      final name = p.name.toLowerCase();
      if (name == text) {
        ranked.add((0, p));
      } else if (name.startsWith(text)) {
        ranked.add((1, p));
      } else if (name.contains(text)) {
        ranked.add((2, p));
      }
    }
    ranked.sort((a, b) {
      final byRank = a.$1.compareTo(b.$1);
      return byRank != 0 ? byRank : a.$2.id.compareTo(b.$2.id);
    });
    return [for (final r in ranked) r.$2];
  }
}
