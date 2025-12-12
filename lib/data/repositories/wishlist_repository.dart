import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/anime_model.dart';

// Repository per gestire la wishlist
// Salva e carica gli anime salvati usando SharedPreferences
class WishlistRepository {
  // Chiave per salvare la wishlist in SharedPreferences
  static const String _key = 'wishlist_anime';

  // Carica tutti gli anime salvati dalla wishlist
  Future<List<AnimeModel>> getWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      // Se non c'è nulla salvato, restituisci lista vuota
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      // Converti il JSON in una lista di oggetti
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => AnimeModel.fromSavedJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Se qualcosa va storto, restituisci lista vuota
      return [];
    }
  }

  // Aggiunge un anime alla wishlist
  Future<bool> addToWishlist(AnimeModel anime) async {
    try {
      // Carica la wishlist attuale
      final currentList = await getWishlist();

      // Controlla se l'anime è già presente (evita duplicati)
      if (currentList.any((a) => a.id == anime.id)) {
        return false; // Già presente
      }

      // Aggiungi il nuovo anime
      currentList.add(anime);

      // Salva la lista aggiornata
      return await _saveWishlist(currentList);
    } catch (e) {
      return false;
    }
  }

  // Rimuove un anime dalla wishlist
  Future<bool> removeFromWishlist(int animeId) async {
    try {
      // Carica la wishlist attuale
      final currentList = await getWishlist();

      // Rimuovi l'anime con quell'ID
      currentList.removeWhere((a) => a.id == animeId);

      // Salva la lista aggiornata
      return await _saveWishlist(currentList);
    } catch (e) {
      return false;
    }
  }

  // Controlla se un anime è già nella wishlist
  Future<bool> isInWishlist(int animeId) async {
    final list = await getWishlist();
    return list.any((a) => a.id == animeId);
  }

  // Metodo privato per salvare la wishlist
  // Converte la lista in JSON e la salva
  Future<bool> _saveWishlist(List<AnimeModel> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Converti ogni anime in JSON
      final jsonList = list.map((anime) => anime.toJson()).toList();
      
      // Converti la lista in stringa JSON
      final jsonString = jsonEncode(jsonList);
      
      // Salva in SharedPreferences
      return await prefs.setString(_key, jsonString);
    } catch (e) {
      return false;
    }
  }
}

