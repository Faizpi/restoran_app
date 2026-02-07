import 'package:flutter/material.dart';
import '../core/utils/result_state.dart';
import '../data/models/models.dart';
import '../data/services/restaurant_api_service.dart';

class RestaurantDetailProvider extends ChangeNotifier {
  final RestaurantApiService _apiService;

  RestaurantDetailProvider({RestaurantApiService? apiService})
    : _apiService = apiService ?? RestaurantApiService();

  ResultState<RestaurantDetail> _state = const ResultLoading();
  ResultState<RestaurantDetail> get state => _state;

  bool _isSubmittingReview = false;
  bool get isSubmittingReview => _isSubmittingReview;

  String? _reviewError;
  String? get reviewError => _reviewError;

  Future<void> fetchRestaurantDetail(String id) async {
    _state = const ResultLoading();
    notifyListeners();

    try {
      final detail = await _apiService.getRestaurantDetail(id);
      _state = ResultSuccess(detail);
    } catch (e) {
      _state = ResultError(_getErrorMessage(e));
    }
    notifyListeners();
  }

  Future<bool> submitReview({
    required String id,
    required String name,
    required String review,
  }) async {
    _isSubmittingReview = true;
    _reviewError = null;
    notifyListeners();

    try {
      final updatedReviews = await _apiService.postReview(
        id: id,
        name: name,
        review: review,
      );

      if (_state is ResultSuccess<RestaurantDetail>) {
        final currentDetail = (_state as ResultSuccess<RestaurantDetail>).data;
        _state = ResultSuccess(
          currentDetail.copyWith(customerReviews: updatedReviews),
        );
      }

      _isSubmittingReview = false;
      notifyListeners();
      return true;
    } catch (e) {
      _reviewError = _getErrorMessage(e);
      _isSubmittingReview = false;
      notifyListeners();
      return false;
    }
  }

  void clearReviewError() {
    _reviewError = null;
    notifyListeners();
  }

  String _getErrorMessage(dynamic error) {
    if (error is Exception) {
      return error.toString().replaceAll('Exception: ', '');
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
