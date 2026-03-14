import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rankt/shared/models/category.dart';
import 'package:rankt/shared/utils/logger.dart';

/// Stateless singleton service that resolves cover images by category.
class ImageResolver {
  ImageResolver._();
  static final instance = ImageResolver._();

  late final String _tmdbApiKey;
  late final String _rawgApiKey;
  late final String _unsplashAccessKey;

  static const _timeout = Duration(seconds: 5);

  /// Initialize with API keys from .env.
  static void initialize({
    required String tmdbApiKey,
    required String rawgApiKey,
    required String unsplashAccessKey,
  }) {
    instance._tmdbApiKey = tmdbApiKey;
    instance._rawgApiKey = rawgApiKey;
    instance._unsplashAccessKey = unsplashAccessKey;
    AppLogger.image.info('Service initialized');
  }

  /// Strips GPT-added suffixes like "book cover", "movie poster", etc.
  static final _noiseSuffixes = RegExp(
    r'\b(book\s*cover|movie\s*poster|album\s*(cover|art(work)?)|game\s*cover|song\s*cover|poster|cover\s*art)\b',
    caseSensitive: false,
  );

  String _cleanQuery(String query) {
    return query.replaceAll(_noiseSuffixes, '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Resolve an image URL for [imageQuery] based on [category].
  /// Returns null if no image found or on any failure.
  Future<String?> resolve(String imageQuery, RankCategory category) async {
    try {
      final cleaned = _cleanQuery(imageQuery);
      AppLogger.image.info('Resolving "$cleaned" for ${category.name}');

      final url = switch (category) {
        RankCategory.books => await _resolveBook(cleaned),
        RankCategory.songs => await _resolveSong(cleaned),
        RankCategory.movies => await _resolveMovie(cleaned),
        RankCategory.games => await _resolveGame(cleaned),
        RankCategory.places => await _resolvePlace(cleaned),
        RankCategory.restaurants || RankCategory.general => null,
      };

      if (url != null) {
        AppLogger.image.info('Resolved: $url');
      } else {
        AppLogger.image.info('No image found for "$imageQuery"');
      }

      return url;
    } catch (e) {
      AppLogger.image.error('Failed to resolve "$imageQuery"', e);
      return null;
    }
  }

  /// Open Library API — free, no key required, no rate limit.
  Future<String?> _resolveBook(String query) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': query,
      'limit': '1',
      'fields': 'cover_i',
    });

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final docs = json['docs'] as List?;
    if (docs == null || docs.isEmpty) return null;

    final coverId = (docs[0] as Map<String, dynamic>)['cover_i'];
    if (coverId == null) return null;

    return 'https://covers.openlibrary.org/b/id/$coverId-L.jpg';
  }

  /// iTunes Search API — free, no key required.
  Future<String?> _resolveSong(String query) async {
    final uri = Uri.https('itunes.apple.com', '/search', {
      'term': query,
      'media': 'music',
      'limit': '1',
    });

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List?;
    if (results == null || results.isEmpty) return null;

    final artworkUrl = (results[0] as Map<String, dynamic>)['artworkUrl100'] as String?;
    // Upscale from 100x100 to 600x600
    return artworkUrl?.replaceAll('100x100', '600x600');
  }

  /// TMDB API — free API key required.
  Future<String?> _resolveMovie(String query) async {
    if (_tmdbApiKey.isEmpty) return null;

    final uri = Uri.https('api.themoviedb.org', '/3/search/movie', {
      'api_key': _tmdbApiKey,
      'query': query,
      'page': '1',
    });

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List?;
    if (results == null || results.isEmpty) return null;

    final posterPath = (results[0] as Map<String, dynamic>)['poster_path'] as String?;
    if (posterPath == null) return null;

    return 'https://image.tmdb.org/t/p/w500$posterPath';
  }

  /// RAWG API — free API key required.
  Future<String?> _resolveGame(String query) async {
    if (_rawgApiKey.isEmpty) return null;

    final uri = Uri.https('api.rawg.io', '/api/games', {
      'key': _rawgApiKey,
      'search': query,
      'page_size': '1',
    });

    final response = await http.get(uri).timeout(_timeout);
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List?;
    if (results == null || results.isEmpty) return null;

    return (results[0] as Map<String, dynamic>)['background_image'] as String?;
  }

  /// Unsplash API — free, 50 req/hr.
  Future<String?> _resolvePlace(String query) async {
    if (_unsplashAccessKey.isEmpty) return null;

    final uri = Uri.https('api.unsplash.com', '/search/photos', {
      'query': query,
      'per_page': '1',
    });

    final response = await http
        .get(uri, headers: {'Authorization': 'Client-ID $_unsplashAccessKey'})
        .timeout(_timeout);
    if (response.statusCode != 200) return null;

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List?;
    if (results == null || results.isEmpty) return null;

    return (results[0] as Map<String, dynamic>)['urls']?['regular'] as String?;
  }
}
