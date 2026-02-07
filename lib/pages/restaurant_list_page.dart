import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/result_state.dart';
import '../data/models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'restaurant_detail_page.dart';
import 'search_page.dart';

class RestaurantListPage extends StatefulWidget {
  const RestaurantListPage({super.key});

  @override
  State<RestaurantListPage> createState() => _RestaurantListPageState();
}

class _RestaurantListPageState extends State<RestaurantListPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<RestaurantListProvider>().fetchRestaurantList();
        context.read<FavoriteProvider>().loadFavorites();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Recommendation restaurant for you',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: Consumer2<RestaurantListProvider, FavoriteProvider>(
              builder: (context, provider, favoriteProvider, child) {
                return switch (provider.state) {
                  ResultLoading() => const LoadingIndicator(
                    message: 'Loading restaurants...',
                  ),
                  ResultError(message: final message) => ErrorView(
                    message: message,
                    onRetry: () => provider.fetchRestaurantList(),
                  ),
                  ResultSuccess(data: final restaurants) => RefreshIndicator(
                    onRefresh: () async {
                      await provider.fetchRestaurantList();
                      await favoriteProvider.loadFavorites();
                    },
                    child: restaurants.isEmpty
                        ? const Center(child: Text('No restaurants found'))
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 8, bottom: 16),
                            itemCount: restaurants.length,
                            itemBuilder: (context, index) {
                              final restaurant = restaurants[index];
                              final isFavorite = favoriteProvider
                                  .isFavoriteSync(restaurant.id);
                              return RestaurantCard(
                                restaurant: restaurant,
                                onTap: () => _navigateToDetail(restaurant),
                                showFavoriteButton: true,
                                isFavorite: isFavorite,
                                onFavoritePressed: () {
                                  favoriteProvider.toggleFavorite(restaurant);
                                },
                              );
                            },
                          ),
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(Restaurant restaurant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RestaurantDetailPage(
          restaurantId: restaurant.id,
          restaurantName: restaurant.name,
          pictureId: restaurant.pictureId,
        ),
      ),
    );
  }
}
