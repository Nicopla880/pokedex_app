abstract final class ApiConstants {
  static const baseUrl = 'https://pokeapi.co/api/v2';
  static const pageSize = 20;
  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);

  /// El listado no trae imágenes: se construye la URL del sprite desde el id
  /// (evita N requests extra al detalle).
  static String spriteUrl(int id) =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';
}
