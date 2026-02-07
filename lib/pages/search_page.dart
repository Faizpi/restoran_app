import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/result_state.dart';
import '../data/models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';
import 'restaurant_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Search Restaurant')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Search restaurants...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Consumer<SearchProvider>(
                  builder: (context, provider, child) {
                    if (provider.query.isNotEmpty) {
                      return IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          provider.clearSearch();
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  context.read<SearchProvider>().searchRestaurants(
                    value.trim(),
                  );
                }
              },
              onChanged: (value) {
                if (value.isEmpty) {
                  context.read<SearchProvider>().clearSearch();
                }
              },
            ),
          ),
          Expanded(
            child: Consumer<SearchProvider>(
              builder: (context, provider, child) {
                if (provider.state == null) {
                  return _buildEmptyState(theme);
                }

                return switch (provider.state!) {
                  ResultLoading() => const LoadingIndicator(
                    message: 'Searching restaurants...',
                  ),
                  ResultError(message: final message) => ErrorView(
                    message: message,
                    onRetry: () => provider.searchRestaurants(provider.query),
                  ),
                  ResultSuccess(data: final restaurants) =>
                    restaurants.isEmpty
                        ? _buildNoResultsState(theme, provider.query)
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: restaurants.length,
                            itemBuilder: (context, index) {
                              final restaurant = restaurants[index];
                              return RestaurantCard(
                                restaurant: restaurant,
                                onTap: () => _navigateToDetail(restaurant),
                              );
                            },
                          ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_rounded,
            size: 80,
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 24),
          Text(
            'Find Your Favorite Restaurant',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Search by restaurant name, city, or menu',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(ThemeData theme, String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 80,
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 24),
          Text('No Results Found', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'No restaurants found for "$query"',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text('Try different keywords', style: theme.textTheme.bodySmall),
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
