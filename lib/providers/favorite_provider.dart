import 'package:flutter/material.dart';
import '../data/models/models.dart';
import '../data/services/database_service.dart';

class FavoriteProvider extends ChangeNotifier {
  final DatabaseService _databaseService;

  FavoriteProvider({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService();

  List<Restaurant> _favorites = [];
  List<Restaurant> get favorites => _favorites;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _favorites = await _databaseService.getFavorites();
      _isLoading = false;
    } catch (e) {
      _errorMessage = 'Failed to load favorites';
      _isLoading = false;
    }
    notifyListeners();
  }

  Future<void> addFavorite(Restaurant restaurant) async {
    try {
      await _databaseService.insertFavorite(restaurant);
      _favorites = await _databaseService.getFavorites();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to add favorite';
      notifyListeners();
    }
  }

  Future<void> removeFavorite(String id) async {
    try {
      await _databaseService.deleteFavorite(id);
      _favorites = await _databaseService.getFavorites();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to remove favorite';
      notifyListeners();
    }
  }

  Future<bool> isFavorite(String id) async {
    return await _databaseService.isFavorite(id);
  }

  bool isFavoriteSync(String id) {
    return _favorites.any((restaurant) => restaurant.id == id);
  }

  Future<void> toggleFavorite(Restaurant restaurant) async {
    final isCurrentlyFavorite = await isFavorite(restaurant.id);
    if (isCurrentlyFavorite) {
      await removeFavorite(restaurant.id);
    } else {
      await addFavorite(restaurant);
    }
  }
}
