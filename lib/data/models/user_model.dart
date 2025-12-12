// Modello per il profilo utente
// Salva nome, bio, tema preferito
class UserModel {
  final String name;
  final String bio;
  final bool isDarkMode;

  UserModel({
    required this.name,
    required this.bio,
    required this.isDarkMode,
  });

  // Crea un UserModel di default (quando non c'è ancora un profilo)
  factory UserModel.defaultUser() {
    return UserModel(
      name: 'Otaku Anonimo',
      bio: 'Amo gli anime e i manga! 🎌',
      isDarkMode: true,
    );
  }

  // Crea un UserModel da JSON (per SharedPreferences)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'] as String? ?? 'Otaku Anonimo',
      bio: json['bio'] as String? ?? 'Amo gli anime e i manga! 🎌',
      isDarkMode: json['isDarkMode'] as bool? ?? true,
    );
  }

  // Converte in JSON per salvare
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'bio': bio,
      'isDarkMode': isDarkMode,
    };
  }

  // Crea una copia con alcuni campi modificati
  UserModel copyWith({
    String? name,
    String? bio,
    bool? isDarkMode,
  }) {
    return UserModel(
      name: name ?? this.name,
      bio: bio ?? this.bio,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }
}

