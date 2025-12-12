import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

// Repository per gestire il profilo utente
// Salva e carica i dati del profilo usando SharedPreferences
class UserRepository {
  // Chiave per salvare il profilo in SharedPreferences
  static const String _key = 'user_profile';

  // Carica il profilo utente salvato
  // Se non esiste, restituisce un profilo di default
  Future<UserModel> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      // Se non c'è nulla salvato, restituisci il profilo di default
      if (jsonString == null || jsonString.isEmpty) {
        return UserModel.defaultUser();
      }

      // Converti il JSON in un UserModel
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return UserModel.fromJson(json);
    } catch (e) {
      // Se qualcosa va storto, restituisci il profilo di default
      return UserModel.defaultUser();
    }
  }

  // Salva il profilo utente
  Future<bool> saveUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Converti il profilo in JSON
      final jsonString = jsonEncode(user.toJson());
      
      // Salva in SharedPreferences
      return await prefs.setString(_key, jsonString);
    } catch (e) {
      return false;
    }
  }

  // Aggiorna solo il nome
  Future<bool> updateName(String name) async {
    final user = await getUser();
    final updated = user.copyWith(name: name);
    return await saveUser(updated);
  }

  // Aggiorna solo la bio
  Future<bool> updateBio(String bio) async {
    final user = await getUser();
    final updated = user.copyWith(bio: bio);
    return await saveUser(updated);
  }

  // Aggiorna solo il tema (dark/light)
  Future<bool> updateTheme(bool isDarkMode) async {
    final user = await getUser();
    final updated = user.copyWith(isDarkMode: isDarkMode);
    return await saveUser(updated);
  }
}

