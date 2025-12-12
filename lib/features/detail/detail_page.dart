import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/client/jikan_api.dart';
import '../../data/models/anime_model.dart';
import '../../data/repositories/wishlist_repository.dart';
import '../../core/widgets/skeleton_loader.dart';

// Provider per caricare i dettagli di un anime
final animeDetailProvider = FutureProvider.family<AnimeModel?, int>((ref, animeId) async {
  final api = JikanApi();
  return await api.getAnimeDetails(animeId);
});

// Provider per la wishlist (lo usiamo per controllare se l'anime è salvato)
final wishlistProvider = FutureProvider<List<AnimeModel>>((ref) async {
  final repo = WishlistRepository();
  return await repo.getWishlist();
});

// Pagina Detail - mostra i dettagli completi di un anime
class DetailPage extends ConsumerWidget {
  final int animeId;

  const DetailPage({super.key, required this.animeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Carica i dettagli dell'anime
    final animeDetailAsync = ref.watch(animeDetailProvider(animeId));
    
    // Carica la wishlist per vedere se l'anime è già salvato
    final wishlistAsync = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dettagli'),
      ),
      body: animeDetailAsync.when(
        // Mentre carica
        loading: () => const SkeletonLoader(),
        // Se c'è errore
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Impossibile caricare i dettagli',
                style: TextStyle(color: Colors.grey[400]),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(animeDetailProvider(animeId));
                },
                child: const Text('Riprova'),
              ),
            ],
          ),
        ),
        // Quando i dati sono pronti
        data: (anime) {
          if (anime == null) {
            return const Center(
              child: Text('Anime non trovato'),
            );
          }

          // Controlla se l'anime è nella wishlist
          final isInWishlist = wishlistAsync.valueOrNull?.any((a) => a.id == anime.id) ?? false;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Immagine grande in alto
                if (anime.imageUrl != null)
                  CachedNetworkImage(
                    imageUrl: anime.imageUrl!,
                    width: double.infinity,
                    height: 400,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 400,
                      color: Colors.grey[800],
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 400,
                      color: Colors.grey[800],
                      child: const Icon(Icons.broken_image, size: 64),
                    ),
                  ),
                
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titolo
                      Text(
                        anime.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Titolo inglese (se presente)
                      if (anime.titleEnglish != null && anime.titleEnglish != anime.title)
                        Text(
                          anime.titleEnglish!,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[400],
                          ),
                        ),
                      
                      const SizedBox(height: 16),
                      
                      // Info principali in una row
                      Row(
                        children: [
                          // Score
                          if (anime.score != null) ...[
                            _buildInfoChip(
                              icon: Icons.star,
                              label: anime.score!.toStringAsFixed(1),
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 8),
                          ],
                          // Episodi
                          if (anime.episodes != null) ...[
                            _buildInfoChip(
                              icon: Icons.play_circle,
                              label: '${anime.episodes} ep',
                            ),
                            const SizedBox(width: 8),
                          ],
                          // Anno
                          if (anime.year != null)
                            _buildInfoChip(
                              icon: Icons.calendar_today,
                              label: '${anime.year}',
                            ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Bottoni azione
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final repo = WishlistRepository();
                                
                                if (isInWishlist) {
                                  // Rimuovi dalla wishlist
                                  await repo.removeFromWishlist(anime.id);
                                } else {
                                  // Aggiungi alla wishlist
                                  await repo.addToWishlist(anime);
                                }
                                
                                // Ricarica la wishlist
                                ref.invalidate(wishlistProvider);
                                
                                // Mostra un messaggio
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        isInWishlist
                                            ? 'Rimosso dalla wishlist'
                                            : 'Aggiunto alla wishlist!',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: Icon(isInWishlist ? Icons.favorite : Icons.favorite_border),
                              label: Text(isInWishlist ? 'Rimuovi' : 'Aggiungi a Wishlist'),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Generi
                      if (anime.genres.isNotEmpty) ...[
                        const Text(
                          'Generi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: anime.genres.map((genre) {
                            return Chip(label: Text(genre));
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                      
                      // Sinossi
                      if (anime.synopsis != null && anime.synopsis!.isNotEmpty) ...[
                        const Text(
                          'Sinossi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          anime.synopsis!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[300],
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget helper per mostrare un chip con icona e label
  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    Color? color,
  }) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

