class ApiConstants {
  static const String baseUrl = 'https://api.themoviedb.org/3/';
  static const String imageBaseUrl = 'https://image.tmdb.org/t/p/';
  
  // Image sizes
  static const String posterSize = 'w500';
  static const String backdropSize = 'w780';
  static const String profileSize = 'w185';
  
  // Bearer token - Replace with your actual token
  static const String bearerToken = 'eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI4ZjBkNjNmZmYzMGViYjZkZDA2ZTA5ZmRlZjAyNTkxNSIsIm5iZiI6MTc1NDIwMDc0NS42MzMsInN1YiI6IjY4OGVmYWE5NmZkN2JkMzI2Y2YzZTFkNiIsInNjb3BlcyI6WyJhcGlfcmVhZCJdLCJ2ZXJzaW9uIjoxfQ.PY2kurTvFLguL80zYk4nAS5V6SKGp45YGWCdw4kiato';
  
  // API endpoints
  static const String discoverMovies = '/discover/movie';
  static const String nowPlayingMovies = '/movie/now_playing';
  static const String movieDetails = '/movie/{movie_id}';
  static const String searchMovies = '/search/movie';
  static const String findByExternalId = '/find/{external_id}';
  
  // Default query parameters
  static const String defaultLanguage = 'en-US';
  static const bool defaultIncludeAdult = false;
  static const String trendingSortBy = 'popularity.desc';
}