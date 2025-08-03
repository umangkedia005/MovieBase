import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/tmdb_movie_response.dart';
import '../models/tmdb_movie_details.dart';
import '../models/tmdb_find_response.dart';
import '../../core/constants/api_constants.dart';

part 'tmdb_api_service.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class TmdbApiService {
  factory TmdbApiService(Dio dio, {String baseUrl}) = _TmdbApiService;

  @GET(ApiConstants.discoverMovies)
  Future<TmdbMovieResponse> getTrendingMovies(
    @Query("include_adult") bool includeAdult,
    @Query("include_video") bool includeVideo,
    @Query("language") String language,
    @Query("page") int page,
    @Query("sort_by") String sortBy,
  );

  @GET(ApiConstants.nowPlayingMovies)
  Future<TmdbMovieResponse> getNowPlayingMovies(
    @Query("include_adult") bool includeAdult,
    @Query("language") String language,
    @Query("page") int page,
  );

  @GET("/movie/{movie_id}")
  Future<TmdbMovieDetails> getMovieDetails(
    @Path("movie_id") int movieId,
    @Query("language") String language,
  );

  @GET(ApiConstants.searchMovies)
  Future<TmdbMovieResponse> searchMovies(
    @Query("query") String query,
    @Query("include_adult") bool includeAdult,
    @Query("language") String language,
    @Query("page") int page,
  );

  @GET("/find/{external_id}")
  Future<TmdbFindResponse> findByExternalId(
    @Path("external_id") String externalId,
    @Query("external_source") String externalSource,
  );


}