// Modello per rappresentare un manga
// Simile ad AnimeModel ma per i manga
class MangaModel {
  final int id;
  final String title;
  final String? titleEnglish;
  final String? titleJapanese;
  final String? synopsis;
  final String? imageUrl;
  final double? score;
  final int? chapters;
  final int? volumes;
  final String? status;
  final String? type;
  final int? year;
  final List<String> genres;

  MangaModel({
    required this.id,
    required this.title,
    this.titleEnglish,
    this.titleJapanese,
    this.synopsis,
    this.imageUrl,
    this.score,
    this.chapters,
    this.volumes,
    this.status,
    this.type,
    this.year,
    this.genres = const [],
  });

  // Crea un MangaModel da un JSON dell'API
  factory MangaModel.fromJson(Map<String, dynamic> json) {
    final genresList = json['genres'] as List<dynamic>? ?? [];
    final genres = genresList
        .map((g) => (g as Map<String, dynamic>)['name'] as String)
        .toList();

    final images = json['images'] as Map<String, dynamic>?;
    String? imageUrl;
    if (images != null) {
      final jpg = images['jpg'] as Map<String, dynamic>?;
      imageUrl = jpg?['image_url'] as String?;
    }

    return MangaModel(
      id: json['mal_id'] as int,
      title: json['title'] as String? ?? 'Senza titolo',
      titleEnglish: json['title_english'] as String?,
      titleJapanese: json['title_japanese'] as String?,
      synopsis: json['synopsis'] as String?,
      imageUrl: imageUrl,
      score: (json['score'] as num?)?.toDouble(),
      chapters: json['chapters'] as int?,
      volumes: json['volumes'] as int?,
      status: json['status'] as String?,
      type: json['type'] as String?,
      year: json['year'] as int?,
      genres: genres,
    );
  }
}

