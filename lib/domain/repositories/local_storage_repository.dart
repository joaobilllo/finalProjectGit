/// Repository interface for local storage operations
abstract class LocalStorageRepository {
  /// Get list of favorite GIF IDs
  Future<List<String>> getFavorites();
  
  /// Add GIF ID to favorites
  Future<void> addFavorite(String gifId);
  
  /// Remove GIF ID from favorites
  Future<void> removeFavorite(String gifId);
  
  /// Check if GIF is favorite
  Future<bool> isFavorite(String gifId);
  
  /// Get search history
  Future<List<String>> getSearchHistory();
  
  /// Add search term to history
  Future<void> addSearchHistory(String query);
  
  /// Clear search history
  Future<void> clearSearchHistory();
  
  /// Get grid columns count preference
  Future<int> getGridColumns();
  
  /// Set grid columns count preference
  Future<void> setGridColumns(int columns);
  
  /// Get theme mode preference (0=system, 1=light, 2=dark)
  Future<int> getThemeMode();
  
  /// Set theme mode preference
  Future<void> setThemeMode(int mode);
}
