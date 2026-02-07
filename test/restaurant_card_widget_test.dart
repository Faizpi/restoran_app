import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_app/data/models/models.dart';
import 'package:restaurant_app/widgets/restaurant_card.dart';

void main() {
  group('RestaurantCard Widget', () {
    testWidgets('should display restaurant information correctly', (
      tester,
    ) async {
      final restaurant = Restaurant(
        id: '1',
        name: 'Test Restaurant',
        description: 'Test Description',
        pictureId: 'pic1',
        city: 'Jakarta',
        rating: 4.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RestaurantCard(restaurant: restaurant, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Test Restaurant'), findsOneWidget);
      expect(find.text('Jakarta'), findsOneWidget);
      expect(find.text('4.5'), findsOneWidget);
    });

    testWidgets('should call onTap when card is tapped', (tester) async {
      bool tapped = false;
      final restaurant = Restaurant(
        id: '1',
        name: 'Test Restaurant',
        description: 'Test Description',
        pictureId: 'pic1',
        city: 'Jakarta',
        rating: 4.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RestaurantCard(
              restaurant: restaurant,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(RestaurantCard));
      await tester.pump();

      expect(tapped, true);
    });

    testWidgets('should show favorite icon when showFavoriteButton is true', (
      tester,
    ) async {
      final restaurant = Restaurant(
        id: '1',
        name: 'Test Restaurant',
        description: 'Test Description',
        pictureId: 'pic1',
        city: 'Jakarta',
        rating: 4.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RestaurantCard(
              restaurant: restaurant,
              onTap: () {},
              showFavoriteButton: true,
              isFavorite: false,
              onFavoritePressed: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    });

    testWidgets('should show filled favorite icon when isFavorite is true', (
      tester,
    ) async {
      final restaurant = Restaurant(
        id: '1',
        name: 'Test Restaurant',
        description: 'Test Description',
        pictureId: 'pic1',
        city: 'Jakarta',
        rating: 4.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RestaurantCard(
              restaurant: restaurant,
              onTap: () {},
              showFavoriteButton: true,
              isFavorite: true,
              onFavoritePressed: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });

    testWidgets('should call onFavoritePressed when favorite icon is tapped', (
      tester,
    ) async {
      bool favoritePressed = false;
      final restaurant = Restaurant(
        id: '1',
        name: 'Test Restaurant',
        description: 'Test Description',
        pictureId: 'pic1',
        city: 'Jakarta',
        rating: 4.5,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RestaurantCard(
              restaurant: restaurant,
              onTap: () {},
              showFavoriteButton: true,
              isFavorite: false,
              onFavoritePressed: () {
                favoritePressed = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pump();

      expect(favoritePressed, true);
    });
  });
}
