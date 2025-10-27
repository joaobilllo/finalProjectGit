import '../../domain/entities/gif_entity.dart';
import '../../domain/repositories/gif_repository.dart';
import '../datasources/giphy_data_source.dart';

/// Implementation of GIF repository
class GifRepositoryImpl implements GifRepository {
  final GiphyDataSource _dataSource;

  GifRepositoryImpl(this._dataSource);

  @override
  Future<List<GifEntity>> searchGifs(
    String query, {
    int limit = 20,
    int offset = 0,
  }) async {
    return await _dataSource.searchGifs(query, limit: limit, offset: offset);
  }

  @override
  Future<List<GifEntity>> getTrendingGifs({
    int limit = 20,
    int offset = 0,
  }) async {
    return await _dataSource.getTrendingGifs(limit: limit, offset: offset);
  }
}
