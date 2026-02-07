class ApiConstants {
  static const String baseUrl = 'https://restaurant-api.dicoding.dev';
  static const String listEndpoint = '/list';
  static const String detailEndpoint = '/detail';
  static const String searchEndpoint = '/search';
  static const String reviewEndpoint = '/review';

  static String imageUrl(String pictureId, {String size = 'medium'}) {
    return '$baseUrl/images/$size/$pictureId';
  }
}
