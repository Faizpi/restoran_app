import 'package:flutter/material.dart';
import '../core/utils/result_state.dart';
import '../data/models/models.dart';
import '../data/services/restaurant_api_service.dart';

class SearchProvider extends ChangeNotifier {
  final RestaurantApiService _apiService;

  SearchProvider({RestaurantApiService? apiService})
    : _apiService = apiService ?? RestaurantApiService();

  ResultState<List<Restaurant>>? _state;
  ResultState<List<Restaurant>>? get state => _state;

  String _query = '';
  String get query => _query;

  Future<void> searchRestaurants(String query) async {
    if (query.isEmpty) {
      _state = null;
      _query = '';
      notifyListeners();
      return;
    }

    _query = query;
    _state = const ResultLoading();
    notifyListeners();

    try {
      final restaurants = await _apiService.searchRestaurants(query);
      _state = ResultSuccess(restaurants);
    } catch (e) {
      _state = ResultError(_getErrorMessage(e));
    }
    notifyListeners();
  }

  void clearSearch() {
    _state = null;
    _query = '';
    notifyListeners();
  }

  String _getErrorMessage(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
