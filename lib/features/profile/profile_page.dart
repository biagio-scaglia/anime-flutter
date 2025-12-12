import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/models/user_model.dart';

// Provider per il profilo utente
final userProfileProvider = FutureProvider<UserModel>((ref) async {
  final repo = UserRepository();
  return await repo.getUser();
});

// Provider per salvare il profilo
final saveUserProvider = FutureProvider.family<bool, UserModel>((ref, user) async {
  final repo = UserRepository();
  return await repo.saveUser(user);
});

// Pagina Profile - gestisce il profilo utente
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  // Controller per i campi di testo
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Carica il profilo utente
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilo'),
      ),
      body: userAsync.when(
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
                  ref.invalidate(userProfileProvider);
                },
                child: const Text('Riprova'),
              ),
            ],
          ),
        ),
        // Quando i dati sono pronti
        data: (user) {
          // Aggiorna i controller con i valori del profilo
          if (_nameController.text != user.name) {
            _nameController.text = user.name;
          }
          if (_bioController.text != user.bio) {
            _bioController.text = user.bio;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar (per ora solo un'icona)
                Center(
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: const Icon(
                      Icons.person,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Messaggio chill
                Center(
                  child: Text(
                    'Imposta il tuo vibe da otaku',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Campo Nome
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    hintText: 'Il tuo nome otaku',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),

                // Campo Bio
                TextField(
                  controller: _bioController,
                  decoration: const InputDecoration(
                    labelText: 'Bio',
                    hintText: 'Racconta qualcosa di te...',
                    prefixIcon: Icon(Icons.edit),
                  ),
                  maxLines: 4,
                ),
                const SizedBox(height: 24),

                // Toggle tema dark/light
                Card(
                  child: SwitchListTile(
                    title: const Text('Tema Dark'),
                    subtitle: const Text('Attiva/disattiva il tema scuro'),
                    value: user.isDarkMode,
                    onChanged: (value) async {
                      // Aggiorna il tema nel profilo
                      final updated = user.copyWith(isDarkMode: value);
                      final repo = UserRepository();
                      await repo.saveUser(updated);
                      
                      // Ricarica il profilo
                      ref.invalidate(userProfileProvider);
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Bottone Salva
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Crea un nuovo profilo con i valori dai campi
                      final updated = user.copyWith(
                        name: _nameController.text.trim(),
                        bio: _bioController.text.trim(),
                      );

                      // Salva il profilo
                      final repo = UserRepository();
                      final success = await repo.saveUser(updated);

                      // Mostra un messaggio
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Profilo salvato!'
                                  : 'Errore nel salvataggio',
                            ),
                          ),
                        );
                      }

                      // Ricarica il profilo
                      ref.invalidate(userProfileProvider);
                    },
                    child: const Text('Salva Profilo'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

