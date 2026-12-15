// Catching `Error` subtypes is intentional in this file: Hive throws
// `HiveError` and failed JSON casts throw `TypeError`; both are recoverable
// here and must not crash the app.
// ignore_for_file: avoid_catching_errors

import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:pokedex_app/core/error/exceptions.dart';
import 'package:pokedex_app/data/models/pokemon_detail_model.dart';
import 'package:pokedex_app/data/models/pokemon_page_model.dart';

abstract interface class PokemonLocalDataSource {
  Future<PokemonPageModel?> getPage({required int limit, required int offset});

  Future<void> cachePage({
    required int limit,
    required int offset,
    required PokemonPageModel page,
  });

  Future<PokemonDetailModel?> getDetail(int id);

  Future<void> cacheDetail(PokemonDetailModel detail);

  Future<PokemonPageModel?> getIndex();

  Future<void> cacheIndex(PokemonPageModel index);
}

/// Cache in a `Box<String>` with versioned JSON:
/// `{savedAt: epochMs, schemaVersion: 1, data: {...}}`.
///
/// `savedAt` is not read yet; it is reserved for a future TTL/expiry policy.
class PokemonLocalDataSourceImpl implements PokemonLocalDataSource {
  PokemonLocalDataSourceImpl(this._box, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const boxName = 'pokemon_cache';
  static const schemaVersion = 1;

  final Box<String> _box;
  final DateTime Function() _clock;

  /// Opens the box. Hive must be initialized (e.g. `Hive.initFlutter()`).
  static Future<Box<String>> openBox() => Hive.openBox<String>(boxName);

  static String pageKey(int limit, int offset) => 'page_${limit}_$offset';
  static String detailKey(int id) => 'detail_$id';
  static const indexKey = 'pokemon_index';

  @override
  Future<PokemonPageModel?> getPage({
    required int limit,
    required int offset,
  }) => _read(pageKey(limit, offset), PokemonPageModel.fromJson);

  @override
  Future<void> cachePage({
    required int limit,
    required int offset,
    required PokemonPageModel page,
  }) => _write(pageKey(limit, offset), page.toJson());

  @override
  Future<PokemonDetailModel?> getDetail(int id) =>
      _read(detailKey(id), PokemonDetailModel.fromJson);

  @override
  Future<void> cacheDetail(PokemonDetailModel detail) =>
      _write(detailKey(detail.id), detail.toJson());

  @override
  Future<PokemonPageModel?> getIndex() =>
      _read(indexKey, PokemonPageModel.fromJson);

  @override
  Future<void> cacheIndex(PokemonPageModel index) =>
      _write(indexKey, index.toJson());

  Future<T?> _read<T>(
    String key,
    T Function(Map<String, dynamic>) parser,
  ) async {
    try {
      final raw = _box.get(key);
      if (raw == null) return null;
      try {
        final entry = jsonDecode(raw) as Map<String, dynamic>;
        if (entry['schemaVersion'] != schemaVersion) {
          await _box.delete(key);
          return null;
        }
        return parser(entry['data'] as Map<String, dynamic>);
      } on FormatException {
        // Corrupt JSON: drop the entry and treat it as a cache miss.
        await _box.delete(key);
        return null;
      } on TypeError {
        // Valid JSON with an unexpected shape (failed `as` cast).
        await _box.delete(key);
        return null;
      }
    } on HiveError catch (e) {
      throw CacheException(e.message);
    }
  }

  Future<void> _write(String key, Map<String, dynamic> data) async {
    final entry = {
      'savedAt': _clock().millisecondsSinceEpoch,
      'schemaVersion': schemaVersion,
      'data': data,
    };
    try {
      await _box.put(key, jsonEncode(entry));
    } on HiveError catch (e) {
      throw CacheException(e.message);
    }
  }
}
