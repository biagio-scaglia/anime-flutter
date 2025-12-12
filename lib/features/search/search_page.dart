import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import '../../data/client/jikan_api.dart';
import '../../data/models/anime_model.dart';
import '../../data/models/manga_model.dart';
import '../../core/widgets/anime_card.dart';
import '../../core/widgets/skeleton_loader.dart';
import '../../core/utils/debounce.dart';

// Provider per la query di ricerca
final searchQueryProvider = StateProvider<String>((ref) => '');

// Provider per i risultati della ricerca
// Unisce anime e manga in una lista
final searchResultsProvider = FutureProvider<List<dynamic>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  
  // Se la query è vuota, non cercare nulla
  if (query.isEmpty) {
    return [];
  }

  final api = JikanApi();
  
  // Cerca sia anime che manga in parallelo
  final results = await Future.wait([
    api.searchAnime(query),
    api.searchManga(query),
  ]);

  // Unisci i risultati (prima gli anime, poi i manga)
  return [
    ...results[0] as List<AnimeModel>,
    ...results[1] as List<MangaModel>,
  ];
});

// Pagina Search - cerca anime e manga
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  // Controller per il campo di testo
  final TextEditingController _searchController = TextEditingController();
  
  // Debouncer per aspettare che l'utente smetta di digitare
  Debouncer? _debouncer;

  @override
  void initState() {
    super.initState();
    
    // Crea il debouncer: aspetta 600ms prima di cercare
    _debouncer = Debouncer(
      duration: const Duration(milliseconds: 600),
      callback: () {
        // Quando l'utente smette di digitare, aggiorna la query
        ref.read(searchQueryProvider.notifier).state = _searchController.text;
      },
    );

    // Ascolta i cambiamenti nel campo di testo
    _searchController.addListener(() {
      // Ogni volta che l'utente digita, resetta il timer
      _debouncer?.call();
    });
  }

  @override
  void dispose() {
    // Pulisci tutto quando la pagina viene chiusa
    _searchController.dispose();
    _debouncer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ottieni i risultati della ricerca
    final searchResultsAsync = ref.watch(searchResultsProvider);
    
    // Controlla se sta cercando (query non vuota)
    final isSearching = ref.watch(searchQueryProvider).isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: Column(
        children: [
          // Barra di ricerca
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cerca anime o manga...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
            ),
          ),
          // Risultati della ricerca
          Expanded(
            child: searchResultsAsync.when(
              // Mentre carica, mostra skeleton
              loading: () => isSearching ? const SkeletonLoader() : _buildEmptyState(),
              // Se c'è errore
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Oh oh, vai piano, il server è stanco',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(searchResultsProvider);
                      },
                      child: const Text('Riprova'),
                    ),
                  ],
                ),
              ),
              // Quando i dati sono pronti
              data: (results) {
                if (!isSearching) {
                  return _buildEmptyState();
                }

                if (results.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[600]),
                        const SizedBox(height: 16),
                        Text(
                          'Nessun risultato trovato',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  );
                }

                // Mostra la lista dei risultati
                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final item = results[index];
                    
                    // Se è un anime, mostra AnimeCard
                    if (item is AnimeModel) {
                      return AnimeCard(
                        anime: item,
                        onTap: () {
                          // Vai alla pagina dettaglio
                          context.push('/detail/${item.id}');
                        },
                      );
                    }
                    
                    // Se è un manga, mostra una card semplice (per ora)
                    if (item is MangaModel) {
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          leading: item.imageUrl != null
                              ? Image.network(
                                  item.imageUrl!,
                                  width: 50,
                                  height: 70,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(Icons.book),
                          title: Text(item.title),
                          subtitle: Text('Manga • ${item.score ?? 'N/A'}'),
                        ),
                      );
                    }
                    
                    return const SizedBox.shrink();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget per lo stato vuoto (quando non si sta cercando)
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64, color: Colors.grey[600]),
          const SizedBox(height: 16),
          Text(
            'Cerca anime o manga, con calma bro',
            style: TextStyle(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}

