
import 'package:dio/dio.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';

class AnimePageResult {
  final List<Anime> animes;
  final bool hasNextPage;
  final int totalCount;

  const AnimePageResult({
    required this.animes,
    required this.hasNextPage,
    this.totalCount = 0,
  });
}

class AnimeService {
  // Get anime list or search results.
  static Future<AnimePageResult> getAllData({
    int offset = 0,
    String searchText = '',
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'fields[anime]':
        'canonicalTitle,description,averageRating,posterImage,episodeCount',
        'page[limit]': 20,
        'page[offset]': offset,
      };

      if (searchText.trim().isEmpty) {
        queryParameters['filter[status]'] = 'upcoming';
      } else {
        queryParameters['filter[text]'] = searchText.trim();
      }

      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: queryParameters,
      );

      return _parseResponse(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException(
        'Failed to read data from the server.',
      );
    }
  }

  // Get all favorite anime in one API request.
  static Future<AnimePageResult> getFavoritesData(
      List<String> favoriteIds,
      ) async {
    if (favoriteIds.isEmpty) {
      return const AnimePageResult(
        animes: [],
        hasNextPage: false,
        totalCount: 0,
      );
    }

    try {
      final response = await ApiClient.dio.get(
        '/anime',
        queryParameters: {
          'filter[id]': favoriteIds.join(','),
          'fields[anime]':
          'canonicalTitle,description,averageRating,posterImage,episodeCount',
          'page[limit]': favoriteIds.length,
        },
      );

      return _parseResponse(response.data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException(
        'Failed to read favorites from the server.',
      );
    }
  }

  // Convert the API response into AnimePageResult.
  static AnimePageResult _parseResponse(dynamic responseData) {
    final data = responseData['data'] as List;

    final animes = data
        .map((item) => Anime.fromJson(item))
        .toList();

    final links = responseData['links'];
    final hasNextPage = links is Map && links['next'] != null;

    final meta = responseData['meta'];
    final totalCount = meta is Map && meta['count'] is num
        ? (meta['count'] as num).toInt()
        : 0;

    return AnimePageResult(
      animes: animes,
      hasNextPage: hasNextPage,
      totalCount: totalCount,
    );
  }
}
