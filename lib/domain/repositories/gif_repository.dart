import '../entities/gif_entity.dart';

/// Repository interface for GIF operations
abstract class GifRepository {
  /// Search GIFs by query
  Future<List<GifEntity>> searchGifs(String query, {int limit = 20, int offset = 0});
  
  /// Get trending GIFs
  Future<List<GifEntity>> getTrendingGifs({int limit = 20, int offset = 0});
}
