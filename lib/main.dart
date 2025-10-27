import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/datasources/giphy_data_source.dart';
import 'data/datasources/local_data_source.dart';
import 'data/repositories/gif_repository_impl.dart';
import 'data/repositories/local_storage_repository_impl.dart';
import 'presentation/providers/gif_search_provider.dart';
import 'presentation/providers/favorites_provider.dart';
import 'presentation/providers/search_history_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/main_navigation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Initialize data sources
  final giphyDataSource = GiphyDataSource();
  final localDataSource = LocalDataSource(prefs);

  // Initialize repositories
  final gifRepository = GifRepositoryImpl(giphyDataSource);
  final localStorageRepository = LocalStorageRepositoryImpl(localDataSource);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(localStorageRepository)..loadSettings(),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider(localStorageRepository)..loadFavorites(),
        ),
        ChangeNotifierProvider(
          create: (_) => SearchHistoryProvider(localStorageRepository)..loadHistory(),
        ),
        ChangeNotifierProvider(
          create: (_) => GifSearchProvider(gifRepository, localStorageRepository),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
        return MaterialApp(
          title: 'GIF Search App',
          debugShowCheckedModeBanner: false,
          themeMode: settingsProvider.themeMode,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            brightness: Brightness.light,
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
            ),
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            brightness: Brightness.dark,
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            appBarTheme: const AppBarTheme(
              centerTitle: true,
              elevation: 0,
            ),
          ),
          home: const MainNavigation(),
        );
      },
    );
  }
}
