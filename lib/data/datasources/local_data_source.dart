import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Local data source for storing preferences and data
class LocalDataSource {
  static const String _favoritesKey = 'favorites';
  static const String _searchHistoryKey = 'search_history';
  static const String _gridColumnsKey = 'grid_columns';
  static const String _themeModeKey = 'theme_mode';
  
  final SharedPreferences _prefs;

  LocalDataSource(this._prefs);

  /// Get list of favorite GIF IDs
  Future<List<String>> getFavorites() async {
    final favoritesJson = _prefs.getString(_favoritesKey);
    if (favoritesJson == null) return [];
    
    final List<dynamic> decoded = json.decode(favoritesJson);
    return decoded.cast<String>();
  }

  /// Add GIF ID to favorites
  Future<void> addFavorite(String gifId) async {
    final favorites = await getFavorites();
    if (!favorites.contains(gifId)) {
      favorites.add(gifId);
      await _prefs.setString(_favoritesKey, json.encode(favorites));
    }
  }

  /// Remove GIF ID from favorites
  Future<void> removeFavorite(String gifId) async {
    final favorites = await getFavorites();
    favorites.remove(gifId);
    await _prefs.setString(_favoritesKey, json.encode(favorites));
  }

  /// Check if GIF is favorite
  Future<bool> isFavorite(String gifId) async {
    final favorites = await getFavorites();
    return favorites.contains(gifId);
  }

  /// Get search history
  Future<List<String>> getSearchHistory() async {
    final historyJson = _prefs.getString(_searchHistoryKey);
    if (historyJson == null) return [];
    
    final List<dynamic> decoded = json.decode(historyJson);
    return decoded.cast<String>();
  }

  /// Add search term to history
  Future<void> addSearchHistory(String query) async {
    if (query.trim().isEmpty) return;
    
    final history = await getSearchHistory();
    
    // Remove if already exists to add to front
    history.remove(query);
    
    // Add to front
    history.insert(0, query);
    
    // Keep only last 20 searches
    if (history.length > 20) {
      history.removeRange(20, history.length);
    }
    
    await _prefs.setString(_searchHistoryKey, json.encode(history));
  }

  /// Clear search history
  Future<void> clearSearchHistory() async {
    await _prefs.remove(_searchHistoryKey);
  }

  /// Get grid columns count preference
  Future<int> getGridColumns() async {
    return _prefs.getInt(_gridColumnsKey) ?? 2;
  }

  /// Set grid columns count preference
  Future<void> setGridColumns(int columns) async {
    await _prefs.setInt(_gridColumnsKey, columns);
  }

  /// Get theme mode preference
  Future<int> getThemeMode() async {
    return _prefs.getInt(_themeModeKey) ?? 0; // 0=system, 1=light, 2=dark
  }

  /// Set theme mode preference
  Future<void> setThemeMode(int mode) async {
    await _prefs.setInt(_themeModeKey, mode);
  }
}
