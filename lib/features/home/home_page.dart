import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/client/jikan_api.dart';
import '../../data/models/anime_model.dart';
import '../../core/widgets/anime_card.dart';
import '../../core/widgets/skeleton_loader.dart';

// Provider per caricare i top anime
// Questo provider chiama l'API e restituisce la lista
final topAnimeProvider = FutureProvider<List<AnimeModel>>((ref) async {
  final api = JikanApi();
  return await api.getTopAnime();
});

// Pagina Home - mostra gli anime più popolari
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Ottieni i top anime dal provider
    final topAnimeAsync = ref.watch(topAnimeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('NeoOtaku Chill'),
        // Messaggio chill in alto
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                'Ehi otaku, ecco cosa è popolare adesso',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ),
        ],
      ),
      body: topAnimeAsync.when(
        // Mentre carica, mostra il skeleton loader
        loading: () => const SkeletonLoader(),
        // Se c'è un errore, mostra un messaggio
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Oh oh, qualcosa è andato storto',
                style: TextStyle(color: Colors.grey[400]),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  // Ricarica i dati
                  ref.invalidate(topAnimeProvider);
                },
                child: const Text('Riprova'),
              ),
            ],
          ),
        ),
        // Quando i dati sono pronti, mostra la lista
        data: (animeList) {
          if (animeList.isEmpty) {
            return const Center(
              child: Text('Nessun anime trovato'),
            );
          }

          return RefreshIndicator(
            // Pull to refresh: tira giù per ricaricare
            onRefresh: () async {
              ref.invalidate(topAnimeProvider);
            },
            child: ListView.builder(
              itemCount: animeList.length,
              itemBuilder: (context, index) {
                final anime = animeList[index];
                return AnimeCard(
                  anime: anime,
                  // Quando tappi su una card, vai alla pagina dettaglio
                  onTap: () {
                    context.push('/detail/${anime.id}');
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

