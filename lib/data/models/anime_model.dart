// Modello per rappresentare un anime
// Contiene tutte le info che ci servono dall'API
class AnimeModel {
  final int id;
  final String title;
  final String? titleEnglish;
  final String? titleJapanese;
  final String? synopsis;
  final String? imageUrl;
  final double? score;
  final int? episodes;
  final String? status;
  final String? type;
  final int? year;
  final String? rating;
  final List<String> genres;

  AnimeModel({
    required this.id,
    required this.title,
    this.titleEnglish,
    this.titleJapanese,
    this.synopsis,
    this.imageUrl,
    this.score,
    this.episodes,
    this.status,
    this.type,
    this.year,
    this.rating,
    this.genres = const [],
  });

  // Crea un AnimeModel da un JSON (quello che arriva dall'API)
  factory AnimeModel.fromJson(Map<String, dynamic> json) {
    // Estrai i generi dalla risposta API
    final genresList = json['genres'] as List<dynamic>? ?? [];
    final genres = genresList
        .map((g) => (g as Map<String, dynamic>)['name'] as String)
        .toList();

    // Estrai l'immagine (può essere in diversi formati)
    final images = json['images'] as Map<String, dynamic>?;
    String? imageUrl;
    if (images != null) {
      final jpg = images['jpg'] as Map<String, dynamic>?;
      imageUrl = jpg?['image_url'] as String?;
    }

    return AnimeModel(
      id: json['mal_id'] as int,
      title: json['title'] as String? ?? 'Senza titolo',
      titleEnglish: json['title_english'] as String?,
      titleJapanese: json['title_japanese'] as String?,
      synopsis: json['synopsis'] as String?,
      imageUrl: imageUrl,
      score: (json['score'] as num?)?.toDouble(),
      episodes: json['episodes'] as int?,
      status: json['status'] as String?,
      type: json['type'] as String?,
      year: json['year'] as int?,
      rating: json['rating'] as String?,
      genres: genres,
    );
  }

  // Converte l'AnimeModel in JSON (per salvare in SharedPreferences)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleEnglish': titleEnglish,
      'titleJapanese': titleJapanese,
      'synopsis': synopsis,
      'imageUrl': imageUrl,
      'score': score,
      'episodes': episodes,
      'status': status,
      'type': type,
      'year': year,
      'rating': rating,
      'genres': genres,
    };
  }

  // Crea un AnimeModel da un JSON salvato (per SharedPreferences)
  factory AnimeModel.fromSavedJson(Map<String, dynamic> json) {
    return AnimeModel(
      id: json['id'] as int,
      title: json['title'] as String,
      titleEnglish: json['titleEnglish'] as String?,
      titleJapanese: json['titleJapanese'] as String?,
      synopsis: json['synopsis'] as String?,
      imageUrl: json['imageUrl'] as String?,
      score: (json['score'] as num?)?.toDouble(),
      episodes: json['episodes'] as int?,
      status: json['status'] as String?,
      type: json['type'] as String?,
      year: json['year'] as int?,
      rating: json['rating'] as String?,
      genres: (json['genres'] as List<dynamic>?)
              ?.map((g) => g as String)
              .toList() ??
          [],
    );
  }

  // Crea una copia dell'anime con alcuni campi modificati
  AnimeModel copyWith({
    int? id,
    String? title,
    String? titleEnglish,
    String? titleJapanese,
    String? synopsis,
    String? imageUrl,
    double? score,
    int? episodes,
    String? status,
    String? type,
    int? year,
    String? rating,
    List<String>? genres,
  }) {
    return AnimeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      titleEnglish: titleEnglish ?? this.titleEnglish,
      titleJapanese: titleJapanese ?? this.titleJapanese,
      synopsis: synopsis ?? this.synopsis,
      imageUrl: imageUrl ?? this.imageUrl,
      score: score ?? this.score,
      episodes: episodes ?? this.episodes,
      status: status ?? this.status,
      type: type ?? this.type,
      year: year ?? this.year,
      rating: rating ?? this.rating,
      genres: genres ?? this.genres,
    );
  }
}

