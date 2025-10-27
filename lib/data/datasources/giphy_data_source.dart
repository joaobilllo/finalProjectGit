import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/gif_model.dart';

/// Data source for Giphy API
class GiphyDataSource {
  static const String _baseUrl = 'https://api.giphy.com/v1/gifs';
  late final String _apiKey;

  GiphyDataSource() {
    _apiKey = dotenv.env['GIPHY_API_KEY'] ?? '';
    if (_apiKey.isEmpty) {
      throw Exception('GIPHY_API_KEY not found in .env file');
    }
  }

  /// Search GIFs by query
  Future<List<GifModel>> searchGifs(
    String query, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/search').replace(
        queryParameters: {
          'api_key': _apiKey,
          'q': query,
          'limit': limit.toString(),
          'offset': offset.toString(),
          'rating': 'g',
          'lang': 'pt',
        },
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final gifs = data['data'] as List<dynamic>;
        
        return gifs
            .map((gif) => GifModel.fromGiphyJson(gif as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to search GIFs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching GIFs: $e');
    }
  }

  /// Get trending GIFs
  Future<List<GifModel>> getTrendingGifs({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/trending').replace(
        queryParameters: {
          'api_key': _apiKey,
          'limit': limit.toString(),
          'offset': offset.toString(),
          'rating': 'g',
        },
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final gifs = data['data'] as List<dynamic>;
        
        return gifs
            .map((gif) => GifModel.fromGiphyJson(gif as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to get trending GIFs: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting trending GIFs: $e');
    }
  }
}
