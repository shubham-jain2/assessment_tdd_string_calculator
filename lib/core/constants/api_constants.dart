/// API Constants - Update these with the actual API base URL during the challenge
class ApiConstants {
  ApiConstants._();

  // Base URL - Update this during the challenge
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // Endpoints - Add your endpoints here
  static const String users = '/users';
  static const String posts = '/posts';
  static const String comments = '/comments';
  static const String albums = '/albums';
  static const String photos = '/photos';
  static const String todos = '/todos';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
