import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/api_constants.dart';
import '../models/models.dart';

class RestaurantApiService {
  final http.Client client;

  RestaurantApiService({http.Client? client})
    : client = client ?? http.Client();

  Future<List<Restaurant>> getRestaurantList() async {
    try {
      final response = await client.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.listEndpoint}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['error'] == false) {
          final restaurants = (data['restaurants'] as List)
              .map((item) => Restaurant.fromJson(item))
              .toList();
          return restaurants;
        } else {
          throw Exception(data['message'] ?? 'Failed to load restaurants');
        }
      } else {
        throw Exception(
          'Failed to load restaurants. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw Exception('No internet connection. Please check your network.');
      }
      rethrow;
    }
  }

  Future<RestaurantDetail> getRestaurantDetail(String id) async {
    try {
      final response = await client.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.detailEndpoint}/$id'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['error'] == false) {
          return RestaurantDetail.fromJson(data['restaurant']);
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load restaurant detail',
          );
        }
      } else {
        throw Exception(
          'Failed to load restaurant detail. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw Exception('No internet connection. Please check your network.');
      }
      rethrow;
    }
  }

  Future<List<Restaurant>> searchRestaurants(String query) async {
    try {
      final response = await client.get(
        Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.searchEndpoint}?q=$query',
        ),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['error'] == false) {
          final restaurants = (data['restaurants'] as List)
              .map((item) => Restaurant.fromJson(item))
              .toList();
          return restaurants;
        } else {
          throw Exception(data['message'] ?? 'Failed to search restaurants');
        }
      } else {
        throw Exception(
          'Failed to search restaurants. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw Exception('No internet connection. Please check your network.');
      }
      rethrow;
    }
  }

  Future<List<CustomerReview>> postReview({
    required String id,
    required String name,
    required String review,
  }) async {
    try {
      final response = await client.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.reviewEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'id': id, 'name': name, 'review': review}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['error'] == false) {
          final reviews = (data['customerReviews'] as List)
              .map((item) => CustomerReview.fromJson(item))
              .toList();
          return reviews;
        } else {
          throw Exception(data['message'] ?? 'Failed to post review');
        }
      } else {
        throw Exception(
          'Failed to post review. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Failed host lookup')) {
        throw Exception('No internet connection. Please check your network.');
      }
      rethrow;
    }
  }
}
