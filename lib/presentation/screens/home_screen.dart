import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/gif_search_provider.dart';
import '../providers/search_history_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/gif_card.dart';

/// Home screen with search functionality
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    
    // Load trending GIFs on start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final searchProvider = context.read<GifSearchProvider>();
      final historyProvider = context.read<SearchHistoryProvider>();
      
      // Configura callback para atualizar histórico
      searchProvider.onHistoryUpdated = () {
        historyProvider.loadHistory();
      };
      
      searchProvider.loadTrendingGifs();
    });

    // Setup infinite scroll
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      final provider = context.read<GifSearchProvider>();
      if (provider.currentQuery.isEmpty) {
        provider.loadMoreTrendingGifs();
      } else {
        provider.loadMoreGifs();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar GIFs'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Buscar GIFs...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<GifSearchProvider>().loadTrendingGifs();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[800]
                          : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {});
                      // Busca com debounce ao digitar
                      context.read<GifSearchProvider>().searchGifs(value);
                    },
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        context.read<SearchHistoryProvider>().addToHistory(value.trim());
                        context.read<GifSearchProvider>().searchGifsImmediate(value.trim());
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.history),
                  tooltip: 'Histórico',
                  onPressed: () => _showSearchHistory(),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Consumer2<GifSearchProvider, SettingsProvider>(
        builder: (context, searchProvider, settingsProvider, child) {
          final state = searchProvider.state;
          final gifs = searchProvider.gifs;

          if (state == SearchState.loading && gifs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Buscando GIFs...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          if (state == SearchState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    searchProvider.errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (searchProvider.currentQuery.isEmpty) {
                        searchProvider.loadTrendingGifs();
                      } else {
                        searchProvider.searchGifs(searchProvider.currentQuery);
                      }
                    },
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          if (state == SearchState.empty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    'Nenhum GIF encontrado',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          if (state == SearchState.initial) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.gif_box, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    'Busque por GIFs',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              if (searchProvider.currentQuery.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor.withOpacity(0.1),
                        Theme.of(context).primaryColor.withOpacity(0.05),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.trending_up, 
                          color: Theme.of(context).primaryColor, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '🔥 GIFs em Alta',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: GridView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(8),
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: settingsProvider.gridColumns,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemCount: gifs.length + (searchProvider.isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= gifs.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    return GifCard(key: ValueKey(gifs[index].id), gif: gifs[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSearchHistory() {
    final historyProvider = context.read<SearchHistoryProvider>();
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer<SearchHistoryProvider>(
          builder: (context, historyProvider, child) {
            final history = historyProvider.history;

            if (history.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(48.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.history, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Nenhum histórico de busca',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.1),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.history, color: Theme.of(context).primaryColor),
                          const SizedBox(width: 8),
                          const Text(
                            'Histórico de Busca',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: () {
                          historyProvider.clearHistory();
                        },
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Limpar'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final query = history[index];
                      return ListTile(
                        leading: const Icon(Icons.search, size: 20),
                        title: Text(query),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () {
                            historyProvider.removeFromHistory(query);
                          },
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _searchController.text = query;
                          setState(() {});
                          context.read<GifSearchProvider>().searchGifs(query);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
