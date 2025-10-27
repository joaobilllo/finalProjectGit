import 'package:flutter/material.dart';
import '../../domain/repositories/local_storage_repository.dart';

/// Provider for app settings
class SettingsProvider extends ChangeNotifier {
  final LocalStorageRepository _localStorageRepository;
  
  int _gridColumns = 2;
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoading = false;

  SettingsProvider(this._localStorageRepository);

  int get gridColumns => _gridColumns;
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;

  /// Load settings from local storage
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      _gridColumns = await _localStorageRepository.getGridColumns();
      final themeModeInt = await _localStorageRepository.getThemeMode();
      _themeMode = ThemeMode.values[themeModeInt];
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Set grid columns count
  Future<void> setGridColumns(int columns) async {
    if (columns < 1 || columns > 4) return;
    
    _gridColumns = columns;
    await _localStorageRepository.setGridColumns(columns);
    notifyListeners();
  }

  /// Set theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _localStorageRepository.setThemeMode(mode.index);
    notifyListeners();
  }
}
