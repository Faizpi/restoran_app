import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/data/models/models.dart';

void main() {
  group('Restaurant Model', () {
    test('should create Restaurant from JSON', () {
      final json = {
        'id': '1',
        'name': 'Test Restaurant',
        'description': 'Test Description',
        'pictureId': 'pic1',
        'city': 'Jakarta',
        'rating': 4.5,
      };

      final restaurant = Restaurant.fromJson(json);

      expect(restaurant.id, '1');
      expect(restaurant.name, 'Test Restaurant');
      expect(restaurant.description, 'Test Description');
      expect(restaurant.pictureId, 'pic1');
      expect(restaurant.city, 'Jakarta');
      expect(restaurant.rating, 4.5);
    });

    test('should handle null values in JSON', () {
      final json = <String, dynamic>{
        'id': null,
        'name': null,
        'description': null,
        'pictureId': null,
        'city': null,
        'rating': null,
      };

      final restaurant = Restaurant.fromJson(json);

      expect(restaurant.id, '');
      expect(restaurant.name, '');
      expect(restaurant.description, '');
      expect(restaurant.pictureId, '');
      expect(restaurant.city, '');
      expect(restaurant.rating, 0.0);
    });

    test('should handle integer rating in JSON', () {
      final json = {
        'id': '1',
        'name': 'Test',
        'description': 'Desc',
        'pictureId': 'pic',
        'city': 'City',
        'rating': 4,
      };

      final restaurant = Restaurant.fromJson(json);

      expect(restaurant.rating, 4.0);
    });
  });

  group('RestaurantDetail Model', () {
    test('should create RestaurantDetail from JSON', () {
      final json = {
        'id': '1',
        'name': 'Test Restaurant',
        'description': 'Test Description',
        'city': 'Jakarta',
        'address': 'Test Address',
        'pictureId': 'pic1',
        'rating': 4.5,
        'categories': [
          {'name': 'Category 1'},
          {'name': 'Category 2'},
        ],
        'menus': {
          'foods': [
            {'name': 'Food 1'},
            {'name': 'Food 2'},
          ],
          'drinks': [
            {'name': 'Drink 1'},
          ],
        },
        'customerReviews': [
          {'name': 'Reviewer 1', 'review': 'Great food!', 'date': '2024-01-01'},
        ],
      };

      final detail = RestaurantDetail.fromJson(json);

      expect(detail.id, '1');
      expect(detail.name, 'Test Restaurant');
      expect(detail.categories.length, 2);
      expect(detail.menus.foods.length, 2);
      expect(detail.menus.drinks.length, 1);
      expect(detail.customerReviews.length, 1);
    });

    test('should handle empty menus in JSON', () {
      final json = {
        'id': '1',
        'name': 'Test',
        'description': 'Desc',
        'city': 'City',
        'address': 'Address',
        'pictureId': 'pic',
        'rating': 4.0,
        'categories': <dynamic>[],
        'menus': {'foods': <dynamic>[], 'drinks': <dynamic>[]},
        'customerReviews': <dynamic>[],
      };

      final detail = RestaurantDetail.fromJson(json);

      expect(detail.menus.foods, isEmpty);
      expect(detail.menus.drinks, isEmpty);
      expect(detail.customerReviews, isEmpty);
    });

    test('copyWith should create new instance with updated reviews', () {
      final json = {
        'id': '1',
        'name': 'Test',
        'description': 'Desc',
        'city': 'City',
        'address': 'Address',
        'pictureId': 'pic',
        'rating': 4.0,
        'categories': <dynamic>[],
        'menus': {'foods': <dynamic>[], 'drinks': <dynamic>[]},
        'customerReviews': <dynamic>[],
      };

      final detail = RestaurantDetail.fromJson(json);
      final newReviews = [
        CustomerReview(
          name: 'New Reviewer',
          review: 'New Review',
          date: '2024-01-02',
        ),
      ];

      final updatedDetail = detail.copyWith(customerReviews: newReviews);

      expect(updatedDetail.customerReviews.length, 1);
      expect(updatedDetail.customerReviews[0].name, 'New Reviewer');
      expect(updatedDetail.id, detail.id);
    });
  });

  group('CustomerReview Model', () {
    test('should create CustomerReview from JSON', () {
      final json = {
        'name': 'Test Reviewer',
        'review': 'Great restaurant!',
        'date': '2024-01-01',
      };

      final review = CustomerReview.fromJson(json);

      expect(review.name, 'Test Reviewer');
      expect(review.review, 'Great restaurant!');
      expect(review.date, '2024-01-01');
    });
  });

  group('MenuItem Model', () {
    test('should create MenuItem from JSON', () {
      final json = {'name': 'Test Item'};

      final item = MenuItem.fromJson(json);

      expect(item.name, 'Test Item');
    });
  });

  group('Category Model', () {
    test('should create Category from JSON', () {
      final json = {'name': 'Test Category'};

      final category = Category.fromJson(json);

      expect(category.name, 'Test Category');
    });
  });
}
