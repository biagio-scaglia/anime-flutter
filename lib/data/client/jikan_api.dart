import 'package:dio/dio.dart';
import '../models/anime_model.dart';
import '../models/manga_model.dart';

// Client per chiamare l'API Jikan
// Gestisce tutte le richieste HTTP e il retry per i rate limit
class JikanApi {
  // Base URL dell'API Jikan
  static const String baseUrl = 'https://api.jikan.moe/v4';

  // Client HTTP (Dio)
  final Dio _dio;

  // Cache in-memory semplice: Map che tiene i risultati
  // Key: URL della richiesta, Value: risultato
  final Map<String, dynamic> _cache = {};

  JikanApi() : _dio = Dio() {
    // Configura il timeout per le richieste
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  // Metodo generico per fare una richiesta HTTP
  // Gestisce il retry automatico se riceviamo un 429 (rate limit)
  Future<Response> _request(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool useCache = true,
  }) async {
    final url = '$baseUrl$path';
    
    // Se abbiamo già questa richiesta in cache, restituiscila
    if (useCache && _cache.containsKey(url)) {
      return Response(
        requestOptions: RequestOptions(path: url),
        data: _cache[url],
        statusCode: 200,
      );
    }

    try {
      // Fai la richiesta HTTP
      final response = await _dio.get(
        url,
        queryParameters: queryParameters,
      );

      // Salva in cache se tutto ok
      if (useCache && response.statusCode == 200) {
        _cache[url] = response.data;
      }

      return response;
    } on DioException catch (e) {
      // Se riceviamo un 429 (troppe richieste), aspetta e riprova una volta
      if (e.response?.statusCode == 429) {
        // Aspetta 2 secondi
        await Future.delayed(const Duration(seconds: 2));
        
        // Riprova una volta sola
        try {
          final retryResponse = await _dio.get(
            url,
            queryParameters: queryParameters,
          );
          
          if (useCache && retryResponse.statusCode == 200) {
            _cache[url] = retryResponse.data;
          }
          
          return retryResponse;
        } catch (_) {
          // Se anche il retry fallisce, rilanciamo l'errore
          rethrow;
        }
      }
      
      // Per altri errori, rilanciamo
      rethrow;
    }
  }

  // Scarica gli anime più popolari
  // Endpoint: /top/anime
  Future<List<AnimeModel>> getTopAnime() async {
    try {
      final response = await _request('/top/anime');
      final data = response.data as Map<String, dynamic>;
      final animeList = data['data'] as List<dynamic>;

      // Converti ogni elemento JSON in un AnimeModel
      return animeList
          .map((json) => AnimeModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Se qualcosa va storto, restituisci lista vuota
      // In produzione potresti voler gestire meglio l'errore
      return [];
    }
  }

  // Cerca anime per query
  // Endpoint: /anime?q=QUERY
  Future<List<AnimeModel>> searchAnime(String query) async {
    if (query.isEmpty) return [];

    try {
      final response = await _request(
        '/anime',
        queryParameters: {'q': query},
        useCache: false, // Le ricerche non le cachiamo
      );
      final data = response.data as Map<String, dynamic>;
      final animeList = data['data'] as List<dynamic>;

      return animeList
          .map((json) => AnimeModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Cerca manga per query
  // Endpoint: /manga?q=QUERY
  Future<List<MangaModel>> searchManga(String query) async {
    if (query.isEmpty) return [];

    try {
      final response = await _request(
        '/manga',
        queryParameters: {'q': query},
        useCache: false,
      );
      final data = response.data as Map<String, dynamic>;
      final mangaList = data['data'] as List<dynamic>;

      return mangaList
          .map((json) => MangaModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Scarica i dettagli di un anime specifico
  // Endpoint: /anime/ID
  Future<AnimeModel?> getAnimeDetails(int id) async {
    try {
      final response = await _request('/anime/$id');
      final data = response.data as Map<String, dynamic>;
      final animeData = data['data'] as Map<String, dynamic>;

      return AnimeModel.fromJson(animeData);
    } catch (e) {
      return null;
    }
  }

  // Pulisce la cache (utile se vuoi forzare un refresh)
  void clearCache() {
    _cache.clear();
  }
}

