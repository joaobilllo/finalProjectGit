import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../domain/entities/gif_entity.dart';
import '../../domain/repositories/gif_repository.dart';
import '../../domain/repositories/local_storage_repository.dart';

/// State for GIF search
enum SearchState { initial, loading, success, error, empty }

/// Provider for GIF search with debounce
class GifSearchProvider extends ChangeNotifier {
  final GifRepository _gifRepository;
  final LocalStorageRepository _localStorageRepository;

  // Callback para notificar quando o histórico é atualizado
  VoidCallback? onHistoryUpdated;

  GifSearchProvider(this._gifRepository, this._localStorageRepository);

  SearchState _state = SearchState.initial;
  List<GifEntity> _gifs = [];
  String _errorMessage = '';
  String _currentQuery = '';
  Timer? _debounceTimer;
  bool _isLoadingMore = false;
  int _currentOffset = 0;
  static const int _limit = 20;

  SearchState get state => _state;
  List<GifEntity> get gifs => _gifs;
  String get errorMessage => _errorMessage;
  String get currentQuery => _currentQuery;
  bool get isLoadingMore => _isLoadingMore;

  /// Search GIFs immediately (no debounce) - used for Enter key or Search button
  Future<void> searchGifsImmediate(String query) async {
    _currentQuery = query.trim();

    if (_currentQuery.isEmpty) {
      _state = SearchState.initial;
      _gifs = [];
      _currentOffset = 0;
      notifyListeners();
      return;
    }

    _state = SearchState.loading;
    _gifs = [];
    _currentOffset = 0;
    notifyListeners();

    await _performSearch(saveToHistory: true);
  }

  /// Search GIFs with debounce (1500ms)
  void searchGifs(String query) {
    _currentQuery = query.trim();

    // Cancel previous timer
    _debounceTimer?.cancel();

    if (_currentQuery.isEmpty) {
      _state = SearchState.initial;
      _gifs = [];
      _currentOffset = 0;
      notifyListeners();
      return;
    }

    // Set loading state immediately
    _state = SearchState.loading;
    _gifs = [];
    _currentOffset = 0;
    notifyListeners();

    // Debounce for 1500ms (1.5 seconds)
    _debounceTimer = Timer(const Duration(milliseconds: 1500), () {
      _performSearch(saveToHistory: true);
    });
  }

  /// Perform the actual search
  Future<void> _performSearch({bool saveToHistory = false}) async {
    try {
      final results = await _gifRepository.searchGifs(
        _currentQuery,
        limit: _limit,
        offset: 0,
      );

      if (results.isEmpty) {
        _state = SearchState.empty;
      } else {
        _state = SearchState.success;
        _gifs = results;
        _currentOffset = _limit;
        
        // Adiciona ao histórico APENAS se solicitado (Enter ou botão)
        if (saveToHistory && _currentQuery.isNotEmpty) {
          await _localStorageRepository.addSearchHistory(_currentQuery);
          // Notifica que o histórico foi atualizado
          onHistoryUpdated?.call();
        }
      }
    } catch (e) {
      _state = SearchState.error;
      _errorMessage = 'Erro ao buscar GIFs: ${e.toString()}';
    }
    notifyListeners();
  }

  /// Load more GIFs (pagination)
  Future<void> loadMoreGifs() async {
    if (_isLoadingMore || _state != SearchState.success) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final results = await _gifRepository.searchGifs(
        _currentQuery,
        limit: _limit,
        offset: _currentOffset,
      );

      _gifs.addAll(results);
      _currentOffset += _limit;
    } catch (e) {
      // Just log error, don't change state
      debugPrint('Error loading more GIFs: $e');
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  /// Load trending GIFs
  Future<void> loadTrendingGifs() async {
    _state = SearchState.loading;
    _currentQuery = '';
    _currentOffset = 0;
    notifyListeners();

    try {
      final results = await _gifRepository.getTrendingGifs(limit: _limit);

      if (results.isEmpty) {
        _state = SearchState.empty;
      } else {
        _state = SearchState.success;
        _gifs = results;
        _currentOffset = _limit;
      }
    } catch (e) {
      _state = SearchState.error;
      _errorMessage = 'Erro ao carregar GIFs em alta: ${e.toString()}';
    }
    notifyListeners();
  }

  /// Load more trending GIFs
  Future<void> loadMoreTrendingGifs() async {
    if (_isLoadingMore || _state != SearchState.success || _currentQuery.isNotEmpty) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final results = await _gifRepository.getTrendingGifs(
        limit: _limit,
        offset: _currentOffset,
      );

      _gifs.addAll(results);
      _currentOffset += _limit;
    } catch (e) {
      debugPrint('Error loading more trending GIFs: $e');
    }

    _isLoadingMore = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
