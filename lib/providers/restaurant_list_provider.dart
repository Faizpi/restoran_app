import 'package:flutter/material.dart';
import '../core/utils/result_state.dart';
import '../data/models/models.dart';
import '../data/services/restaurant_api_service.dart';

class RestaurantListProvider extends ChangeNotifier {
  final RestaurantApiService _apiService;

  RestaurantListProvider({RestaurantApiService? apiService})
    : _apiService = apiService ?? RestaurantApiService();

  ResultState<List<Restaurant>> _state = const ResultLoading();
  ResultState<List<Restaurant>> get state => _state;

  Future<void> fetchRestaurantList() async {
    _state = const ResultLoading();
    notifyListeners();

    try {
      final restaurants = await _apiService.getRestaurantList();
      _state = ResultSuccess(restaurants);
    } catch (e) {
      _state = ResultError(_getErrorMessage(e));
    }
    notifyListeners();
  }

  String _getErrorMessage(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
