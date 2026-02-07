import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:restaurant_app/data/services/restaurant_api_service.dart';
import 'package:restaurant_app/data/models/models.dart';

import 'restaurant_list_provider_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  late RestaurantApiService apiService;
  late MockClient mockClient;

  setUp(() {
    mockClient = MockClient();
    apiService = RestaurantApiService(client: mockClient);
  });

  group('RestaurantApiService', () {
    test('returns list of restaurants when API call succeeds', () async {
      final mockResponse = {
        'error': false,
        'message': 'success',
        'count': 2,
        'restaurants': [
          {
            'id': '1',
            'name': 'Test Restaurant 1',
            'description': 'Description 1',
            'pictureId': 'pic1',
            'city': 'Jakarta',
            'rating': 4.5,
          },
          {
            'id': '2',
            'name': 'Test Restaurant 2',
            'description': 'Description 2',
            'pictureId': 'pic2',
            'city': 'Bandung',
            'rating': 4.2,
          },
        ],
      };

      when(
        mockClient.get(any),
      ).thenAnswer((_) async => http.Response(json.encode(mockResponse), 200));

      final result = await apiService.getRestaurantList();

      expect(result, isA<List<Restaurant>>());
      expect(result.length, 2);
      expect(result[0].name, 'Test Restaurant 1');
      expect(result[1].name, 'Test Restaurant 2');
    });

    test('throws exception when API returns error', () async {
      final mockResponse = {'error': true, 'message': 'API Error'};

      when(
        mockClient.get(any),
      ).thenAnswer((_) async => http.Response(json.encode(mockResponse), 200));

      expect(() => apiService.getRestaurantList(), throwsException);
    });

    test('throws exception when HTTP status is not 200', () async {
      when(
        mockClient.get(any),
      ).thenAnswer((_) async => http.Response('Server Error', 500));

      expect(() => apiService.getRestaurantList(), throwsException);
    });

    test('returns restaurant detail when API call succeeds', () async {
      final mockResponse = {
        'error': false,
        'message': 'success',
        'restaurant': {
          'id': '1',
          'name': 'Test Restaurant',
          'description': 'Test Description',
          'city': 'Jakarta',
          'address': 'Test Address',
          'pictureId': 'pic1',
          'rating': 4.5,
          'categories': [
            {'name': 'Category 1'},
          ],
          'menus': {
            'foods': [
              {'name': 'Food 1'},
            ],
            'drinks': [
              {'name': 'Drink 1'},
            ],
          },
          'customerReviews': [
            {'name': 'Reviewer', 'review': 'Great!', 'date': '2024-01-01'},
          ],
        },
      };

      when(
        mockClient.get(any),
      ).thenAnswer((_) async => http.Response(json.encode(mockResponse), 200));

      final result = await apiService.getRestaurantDetail('1');

      expect(result, isA<RestaurantDetail>());
      expect(result.name, 'Test Restaurant');
      expect(result.menus.foods.length, 1);
      expect(result.menus.drinks.length, 1);
    });

    test('returns search results when search succeeds', () async {
      final mockResponse = {
        'error': false,
        'founded': 1,
        'restaurants': [
          {
            'id': '1',
            'name': 'Search Result',
            'description': 'Description',
            'pictureId': 'pic1',
            'city': 'Jakarta',
            'rating': 4.5,
          },
        ],
      };

      when(
        mockClient.get(any),
      ).thenAnswer((_) async => http.Response(json.encode(mockResponse), 200));

      final result = await apiService.searchRestaurants('test');

      expect(result, isA<List<Restaurant>>());
      expect(result.length, 1);
      expect(result[0].name, 'Search Result');
    });
  });
}
