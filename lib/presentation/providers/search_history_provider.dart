import 'package:flutter/foundation.dart';
import '../../domain/repositories/local_storage_repository.dart';

/// Provider for search history
class SearchHistoryProvider extends ChangeNotifier {
  final LocalStorageRepository _localStorageRepository;
  
  List<String> _history = [];
  bool _isLoading = false;

  SearchHistoryProvider(this._localStorageRepository);

  List<String> get history => _history;
  bool get isLoading => _isLoading;

  /// Load search history
  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      _history = await _localStorageRepository.getSearchHistory();
    } catch (e) {
      debugPrint('Error loading search history: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Add search term to history
  Future<void> addToHistory(String query) async {
    if (query.trim().isEmpty) return;

    await _localStorageRepository.addSearchHistory(query);
    await loadHistory();
  }

  /// Clear all search history
  Future<void> clearHistory() async {
    await _localStorageRepository.clearSearchHistory();
    _history = [];
    notifyListeners();
  }

  /// Remove single item from history
  Future<void> removeFromHistory(String query) async {
    _history.remove(query);
    // Save updated history
    await _localStorageRepository.clearSearchHistory();
    for (var item in _history) {
      await _localStorageRepository.addSearchHistory(item);
    }
    notifyListeners();
  }
}
