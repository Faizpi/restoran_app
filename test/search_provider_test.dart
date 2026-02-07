import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/core/utils/result_state.dart';
import 'package:restaurant_app/data/models/models.dart';
import 'package:restaurant_app/data/services/restaurant_api_service.dart';
import 'package:restaurant_app/providers/search_provider.dart';

class MockSearchApiService extends RestaurantApiService {
  final bool shouldSucceed;
  final List<Restaurant> mockResults;

  MockSearchApiService({
    this.shouldSucceed = true,
    this.mockResults = const [],
  });

  @override
  Future<List<Restaurant>> searchRestaurants(String query) async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (shouldSucceed) {
      return mockResults
          .where((r) => r.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    } else {
      throw Exception('Search failed');
    }
  }
}

void main() {
  group('SearchProvider', () {
    test('initial state should be null', () {
      final provider = SearchProvider();

      expect(provider.state, isNull);
      expect(provider.query, isEmpty);
    });

    test(
      'searchRestaurants should return ResultSuccess when search succeeds',
      () async {
        final mockResults = [
          Restaurant(
            id: '1',
            name: 'Pizza Place',
            description: 'Best pizza',
            pictureId: 'pic1',
            city: 'Jakarta',
            rating: 4.5,
          ),
          Restaurant(
            id: '2',
            name: 'Burger Joint',
            description: 'Great burgers',
            pictureId: 'pic2',
            city: 'Bandung',
            rating: 4.2,
          ),
        ];

        final mockApiService = MockSearchApiService(
          shouldSucceed: true,
          mockResults: mockResults,
        );

        final provider = SearchProvider(apiService: mockApiService);
        await provider.searchRestaurants('pizza');

        expect(provider.state, isA<ResultSuccess<List<Restaurant>>>());
        expect(provider.query, 'pizza');

        final successState = provider.state as ResultSuccess<List<Restaurant>>;
        expect(successState.data.length, 1);
        expect(successState.data[0].name, 'Pizza Place');
      },
    );

    test(
      'searchRestaurants should return ResultError when search fails',
      () async {
        final mockApiService = MockSearchApiService(shouldSucceed: false);

        final provider = SearchProvider(apiService: mockApiService);
        await provider.searchRestaurants('test');

        expect(provider.state, isA<ResultError<List<Restaurant>>>());
      },
    );

    test('clearSearch should reset state and query', () async {
      final mockApiService = MockSearchApiService(
        shouldSucceed: true,
        mockResults: [
          Restaurant(
            id: '1',
            name: 'Test',
            description: 'Desc',
            pictureId: 'pic',
            city: 'City',
            rating: 4.0,
          ),
        ],
      );

      final provider = SearchProvider(apiService: mockApiService);
      await provider.searchRestaurants('test');

      expect(provider.state, isNotNull);
      expect(provider.query, 'test');

      provider.clearSearch();

      expect(provider.state, isNull);
      expect(provider.query, isEmpty);
    });

    test('searchRestaurants with empty query should clear state', () async {
      final provider = SearchProvider();
      await provider.searchRestaurants('');

      expect(provider.state, isNull);
      expect(provider.query, isEmpty);
    });
  });
}
