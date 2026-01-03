import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/movie.dart';

class MovieApiService {
  // ====== CONFIG ======
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _imageBaseW500 = 'https://image.tmdb.org/t/p/w500';
  static const String _imageBaseOriginal =
      'https://image.tmdb.org/t/p/original';

  // ⚠️ Đổi API key nếu cần
  final String apiKey;

  MovieApiService({required this.apiKey});

  Map<String, String> get _headers => const {
    'Content-Type': 'application/json',
    'Accept': '*/*',
    'User-Agent': 'MovieApp/1.0',
  };

  Uri _uri(String path, [Map<String, String>? query]) {
    final q = <String, String>{'api_key': apiKey, if (query != null) ...query};
    return Uri.parse('$_baseUrl$path').replace(queryParameters: q);
  }

  // ====== CORE GET ======
  Future<Map<String, dynamic>> _getJson(
    String path, [
    Map<String, String>? query,
  ]) async {
    final res = await http.get(_uri(path, query), headers: _headers);

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('TMDB error ${res.statusCode}: ${res.body}');
    }

    final data = json.decode(res.body);
    if (data is! Map<String, dynamic>) {
      throw Exception('Invalid TMDB response');
    }
    return data;
  }

  // ====== MOVIES LIST ======
  Future<List<Movie>> fetchPopularMovies({int page = 1}) async {
    final data = await _getJson('/movie/popular', {'page': '$page'});
    final results = (data['results'] as List? ?? []);
    return results.map((e) => Movie.fromJson(e)).toList();
    // Movie.fromJson của em lấy poster_path, vote_average...
  }

  Future<List<Movie>> fetchTrendingMovies({String timeWindow = 'day'}) async {
    // timeWindow: "day" hoặc "week"
    final data = await _getJson('/trending/movie/$timeWindow');
    final results = (data['results'] as List? ?? []);
    return results.map((e) => Movie.fromJson(e)).toList();
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    if (query.trim().isEmpty) return [];
    final data = await _getJson('/search/movie', {
      'query': query,
      'page': '$page',
      'include_adult': 'false',
    });
    final results = (data['results'] as List? ?? []);
    return results.map((e) => Movie.fromJson(e)).toList();
  }

  // ====== CAST ======
  /// Trả về list cast dạng Map (đúng kiểu em đang dùng trong MovieDetailScreen)
  Future<List<Map<String, dynamic>>> fetchCast(int movieId) async {
    final data = await _getJson('/movie/$movieId/credits');
    final cast = (data['cast'] as List? ?? []);
    return cast.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  // ====== TRAILER (YouTube key) ======
  /// Trả về youtubeKey (String) hoặc null nếu không có
  Future<String?> fetchTrailerKey(int movieId) async {
    final data = await _getJson('/movie/$movieId/videos');
    final results = (data['results'] as List? ?? []);

    // Ưu tiên Trailer + YouTube
    Map<String, dynamic>? trailer;
    for (final item in results) {
      if (item is Map<String, dynamic>) {
        final type = (item['type'] ?? '').toString();
        final site = (item['site'] ?? '').toString();
        if (type == 'Trailer' && site == 'YouTube') {
          trailer = item;
          break;
        }
      }
    }

    // Nếu không có Trailer thì lấy video YouTube bất kỳ
    trailer ??= results
        .cast<Map?>()
        .whereType<Map<String, dynamic>>()
        .firstWhere(
          (v) => (v['site'] ?? '').toString() == 'YouTube',
          orElse: () => {},
        );

    final key = (trailer['key'] ?? '').toString();
    return key.isEmpty ? null : key;
  }

  // ====== HELPERS: IMAGE URL ======
  /// Nếu em muốn dựng URL ảnh từ posterPath/backdropPath trong JSON
  String posterUrl(String posterPath) => '$_imageBaseW500$posterPath';
  String backdropUrl(String backdropPath) => '$_imageBaseOriginal$backdropPath';
}
