import '../../domain/repositories/local_storage_repository.dart';
import '../datasources/local_data_source.dart';

/// Implementation of local storage repository
class LocalStorageRepositoryImpl implements LocalStorageRepository {
  final LocalDataSource _dataSource;

  LocalStorageRepositoryImpl(this._dataSource);

  @override
  Future<List<String>> getFavorites() async {
    return await _dataSource.getFavorites();
  }

  @override
  Future<void> addFavorite(String gifId) async {
    await _dataSource.addFavorite(gifId);
  }

  @override
  Future<void> removeFavorite(String gifId) async {
    await _dataSource.removeFavorite(gifId);
  }

  @override
  Future<bool> isFavorite(String gifId) async {
    return await _dataSource.isFavorite(gifId);
  }

  @override
  Future<List<String>> getSearchHistory() async {
    return await _dataSource.getSearchHistory();
  }

  @override
  Future<void> addSearchHistory(String query) async {
    await _dataSource.addSearchHistory(query);
  }

  @override
  Future<void> clearSearchHistory() async {
    await _dataSource.clearSearchHistory();
  }

  @override
  Future<int> getGridColumns() async {
    return await _dataSource.getGridColumns();
  }

  @override
  Future<void> setGridColumns(int columns) async {
    await _dataSource.setGridColumns(columns);
  }

  @override
  Future<int> getThemeMode() async {
    return await _dataSource.getThemeMode();
  }

  @override
  Future<void> setThemeMode(int mode) async {
    await _dataSource.setThemeMode(mode);
  }
}
