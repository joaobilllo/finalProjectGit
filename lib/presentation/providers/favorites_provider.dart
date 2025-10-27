import 'package:flutter/foundation.dart';
import '../../domain/entities/gif_entity.dart';
import '../../domain/repositories/local_storage_repository.dart';

/// Provider for managing favorite GIFs
class FavoritesProvider extends ChangeNotifier {
  final LocalStorageRepository _localStorageRepository;
  
  Set<String> _favoriteIds = {};
  Map<String, GifEntity> _favoriteGifs = {};
  bool _isLoading = false;

  FavoritesProvider(this._localStorageRepository);

  Set<String> get favoriteIds => _favoriteIds;
  List<GifEntity> get favoriteGifs => _favoriteGifs.values.toList();
  bool get isLoading => _isLoading;

  /// Load favorites from local storage
  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      final ids = await _localStorageRepository.getFavorites();
      _favoriteIds = Set.from(ids);
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Check if a GIF is favorite
  bool isFavorite(String gifId) {
    return _favoriteIds.contains(gifId);
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(GifEntity gif) async {
    final isCurrentlyFavorite = _favoriteIds.contains(gif.id);
    
    if (isCurrentlyFavorite) {
      // Remove from favorites
      _favoriteIds.remove(gif.id);
      _favoriteGifs.remove(gif.id);
      await _localStorageRepository.removeFavorite(gif.id);
    } else {
      // Add to favorites
      _favoriteIds.add(gif.id);
      _favoriteGifs[gif.id] = gif;
      await _localStorageRepository.addFavorite(gif.id);
    }
    
    notifyListeners();
  }

  /// Add GIF to favorites with full data
  void addFavoriteGif(GifEntity gif) {
    if (_favoriteIds.contains(gif.id)) {
      _favoriteGifs[gif.id] = gif;
      notifyListeners();
    }
  }
}
