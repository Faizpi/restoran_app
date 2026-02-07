import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/core/utils/result_state.dart';
import 'package:restaurant_app/data/models/models.dart';
import 'package:restaurant_app/data/services/restaurant_api_service.dart';
import 'package:restaurant_app/providers/restaurant_list_provider.dart';

class MockRestaurantApiService extends RestaurantApiService {
  final bool shouldSucceed;
  final List<Restaurant> mockRestaurants;

  MockRestaurantApiService({
    this.shouldSucceed = true,
    this.mockRestaurants = const [],
  });

  @override
  Future<List<Restaurant>> getRestaurantList() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (shouldSucceed) {
      return mockRestaurants;
    } else {
      throw Exception('Failed to load restaurants');
    }
  }
}

void main() {
  group('RestaurantListProvider', () {
    test('initial state should be ResultLoading', () {
      final provider = RestaurantListProvider();

      expect(provider.state, isA<ResultLoading>());
    });

    test(
      'fetchRestaurantList should return ResultSuccess when API succeeds',
      () async {
        final mockRestaurants = [
          Restaurant(
            id: '1',
            name: 'Test Restaurant',
            description: 'Test Description',
            pictureId: 'pic1',
            city: 'Jakarta',
            rating: 4.5,
          ),
        ];

        final mockApiService = MockRestaurantApiService(
          shouldSucceed: true,
          mockRestaurants: mockRestaurants,
        );

        final provider = RestaurantListProvider(apiService: mockApiService);
        await provider.fetchRestaurantList();

        expect(provider.state, isA<ResultSuccess<List<Restaurant>>>());

        final successState = provider.state as ResultSuccess<List<Restaurant>>;
        expect(successState.data.length, 1);
        expect(successState.data[0].name, 'Test Restaurant');
      },
    );

    test(
      'fetchRestaurantList should return ResultError when API fails',
      () async {
        final mockApiService = MockRestaurantApiService(shouldSucceed: false);

        final provider = RestaurantListProvider(apiService: mockApiService);
        await provider.fetchRestaurantList();

        expect(provider.state, isA<ResultError<List<Restaurant>>>());

        final errorState = provider.state as ResultError<List<Restaurant>>;
        expect(errorState.message, contains('Failed to load restaurants'));
      },
    );

    test('fetchRestaurantList should emit loading state first', () async {
      final mockApiService = MockRestaurantApiService(
        shouldSucceed: true,
        mockRestaurants: [],
      );

      final provider = RestaurantListProvider(apiService: mockApiService);

      final states = <ResultState<List<Restaurant>>>[];
      provider.addListener(() {
        states.add(provider.state);
      });

      await provider.fetchRestaurantList();

      expect(states.first, isA<ResultLoading>());
      expect(states.last, isA<ResultSuccess<List<Restaurant>>>());
    });
  });
}
