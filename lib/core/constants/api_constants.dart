abstract final class ApiConstants {
  static const baseUrl = 'https://pokeapi.co/api/v2';
  static const pageSize = 20;

  /// Large enough to fetch the whole index (~1300 entries) in one request.
  static const indexLimit = 100000;
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);

  /// The list endpoint has no images: the sprite URL is built from the id
  /// (avoids N extra detail requests).
  static String spriteUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}
