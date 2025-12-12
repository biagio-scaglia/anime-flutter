import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/repositories/wishlist_repository.dart';
import '../../data/models/anime_model.dart';
import '../../core/widgets/anime_card.dart';

// Provider per la wishlist
// Carica tutti gli anime salvati
final wishlistProvider = FutureProvider<List<AnimeModel>>((ref) async {
  final repo = WishlistRepository();
  return await repo.getWishlist();
});

// Pagina Wishlist - mostra tutti gli anime salvati
class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Carica la wishlist
    final wishlistAsync = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
      ),
      body: wishlistAsync.when(
        // Mentre carica
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        // Se c'è errore
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Errore nel caricamento',
                style: TextStyle(color: Colors.grey[400]),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(wishlistProvider);
                },
                child: const Text('Riprova'),
              ),
            ],
          ),
        ),
        // Quando i dati sono pronti
        data: (wishlist) {
          // Se la wishlist è vuota, mostra un messaggio
          if (wishlist.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey[600]),
                  const SizedBox(height: 16),
                  Text(
                    'Nessuna serie salvata. Tristezza…',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[400],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aggiungi anime dalla pagina dettaglio!',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          // Mostra la lista degli anime salvati
          return RefreshIndicator(
            // Pull to refresh
            onRefresh: () async {
              ref.invalidate(wishlistProvider);
            },
            child: ListView.builder(
              itemCount: wishlist.length,
              itemBuilder: (context, index) {
                final anime = wishlist[index];
                return AnimeCard(
                  anime: anime,
                  // Tappando vai ai dettagli
                  onTap: () {
                    context.push('/detail/${anime.id}');
                  },
                  // Icona per rimuovere dalla wishlist
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      // Chiedi conferma prima di rimuovere
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Rimuovi dalla wishlist?'),
                          content: Text('Vuoi rimuovere "${anime.title}"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Annulla'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Rimuovi', style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        // Rimuovi dalla wishlist
                        final repo = WishlistRepository();
                        await repo.removeFromWishlist(anime.id);
                        
                        // Ricarica la wishlist
                        ref.invalidate(wishlistProvider);
                        
                        // Mostra un messaggio
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Rimosso dalla wishlist'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

