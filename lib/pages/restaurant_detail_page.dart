import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/constants/api_constants.dart';
import '../core/utils/result_state.dart';
import '../data/models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

class RestaurantDetailPage extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;
  final String pictureId;

  const RestaurantDetailPage({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
    required this.pictureId,
  });

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  final _nameController = TextEditingController();
  final _reviewController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<RestaurantDetailProvider>().fetchRestaurantDetail(
          widget.restaurantId,
        );
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Consumer<RestaurantDetailProvider>(
        builder: (context, provider, child) {
          return switch (provider.state) {
            ResultLoading() => _buildLoadingView(theme),
            ResultError(message: final message) => _buildErrorView(
              message,
              provider,
            ),
            ResultSuccess(data: final detail) => _buildDetailView(
              theme,
              detail,
              provider,
            ),
          };
        },
      ),
    );
  }

  Widget _buildLoadingView(ThemeData theme) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(theme, null),
        const SliverFillRemaining(
          child: LoadingIndicator(message: 'Loading restaurant details...'),
        ),
      ],
    );
  }

  Widget _buildErrorView(String message, RestaurantDetailProvider provider) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 250,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(title: Text(widget.restaurantName)),
        ),
        SliverFillRemaining(
          child: ErrorView(
            message: message,
            onRetry: () => provider.fetchRestaurantDetail(widget.restaurantId),
          ),
        ),
      ],
    );
  }

  Widget _buildAppBar(ThemeData theme, RestaurantDetail? detail) {
    return SliverAppBar(
      expandedHeight: 250,
      pinned: true,
      actions: [
        Consumer<FavoriteProvider>(
          builder: (context, favoriteProvider, child) {
            final isFavorite = favoriteProvider.isFavoriteSync(
              widget.restaurantId,
            );
            return IconButton(
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite ? Colors.red : Colors.white,
              ),
              onPressed: () {
                if (detail != null) {
                  final restaurant = Restaurant(
                    id: detail.id,
                    name: detail.name,
                    description: detail.description,
                    pictureId: detail.pictureId,
                    city: detail.city,
                    rating: detail.rating,
                  );
                  favoriteProvider.toggleFavorite(restaurant);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isFavorite
                            ? '${detail.name} removed from favorites'
                            : '${detail.name} added to favorites',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          detail?.name ?? widget.restaurantName,
          style: const TextStyle(
            shadows: [
              Shadow(
                offset: Offset(0, 1),
                blurRadius: 3,
                color: Colors.black54,
              ),
            ],
          ),
        ),
        background: Hero(
          tag: 'restaurant_image_${widget.restaurantId}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: ApiConstants.imageUrl(
                  detail?.pictureId ?? widget.pictureId,
                  size: 'large',
                ),
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: theme.colorScheme.surface,
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: theme.colorScheme.surface,
                  child: const Icon(Icons.restaurant_rounded, size: 80),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailView(
    ThemeData theme,
    RestaurantDetail detail,
    RestaurantDetailProvider provider,
  ) {
    return CustomScrollView(
      slivers: [
        _buildAppBar(theme, detail),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection(theme, detail),
                const SizedBox(height: 24),
                _buildDescriptionSection(theme, detail),
                const SizedBox(height: 24),
                _buildMenuSection(
                  theme,
                  'Foods',
                  detail.menus.foods,
                  Icons.restaurant_menu_rounded,
                ),
                const SizedBox(height: 24),
                _buildMenuSection(
                  theme,
                  'Drinks',
                  detail.menus.drinks,
                  Icons.local_cafe_rounded,
                ),
                const SizedBox(height: 24),
                _buildReviewSection(theme, detail, provider),
                const SizedBox(height: 24),
                _buildReviewForm(theme, detail, provider),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection(ThemeData theme, RestaurantDetail detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.location_on_rounded,
              color: theme.colorScheme.secondary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${detail.address}, ${detail.city}',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star_rounded, color: Colors.amber[700], size: 20),
                  const SizedBox(width: 4),
                  Text(
                    detail.rating.toStringAsFixed(1),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: detail.categories.map((category) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category.name,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(ThemeData theme, RestaurantDetail detail) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Description', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(
          detail.description,
          style: theme.textTheme.bodyMedium,
          maxLines: 10,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildMenuSection(
    ThemeData theme,
    String title,
    List<MenuItem> items,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 36) / 3;
            final cardWidth = itemWidth.clamp(100.0, 120.0);
            return SizedBox(
              height: 105,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: cardWidth,
                    child: MenuItemCard(
                      name: items[index].name,
                      icon: icon,
                      iconColor: title == 'Foods' ? Colors.orange : Colors.teal,
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReviewSection(
    ThemeData theme,
    RestaurantDetail detail,
    RestaurantDetailProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Reviews', style: theme.textTheme.titleLarge),
            Text(
              '${detail.customerReviews.length} reviews',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (detail.customerReviews.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'No reviews yet. Be the first to review!',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: detail.customerReviews.length > 5
                ? 5
                : detail.customerReviews.length,
            itemBuilder: (context, index) {
              return ReviewCard(review: detail.customerReviews[index]);
            },
          ),
        if (detail.customerReviews.length > 5)
          TextButton(
            onPressed: () => _showAllReviews(theme, detail.customerReviews),
            child: Text('View all ${detail.customerReviews.length} reviews'),
          ),
      ],
    );
  }

  Widget _buildReviewForm(
    ThemeData theme,
    RestaurantDetail detail,
    RestaurantDetailProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Write a Review', style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Your Name',
                  hintText: 'Enter your name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _reviewController,
                decoration: const InputDecoration(
                  labelText: 'Your Review',
                  hintText: 'Share your experience...',
                  prefixIcon: Icon(Icons.rate_review_outlined),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your review';
                  }
                  return null;
                },
              ),
              if (provider.reviewError != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.reviewError!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: provider.isSubmittingReview
                      ? null
                      : () => _submitReview(detail.id, provider),
                  child: provider.isSubmittingReview
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Submit Review'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _submitReview(
    String restaurantId,
    RestaurantDetailProvider provider,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    provider.clearReviewError();

    final success = await provider.submitReview(
      id: restaurantId,
      name: _nameController.text.trim(),
      review: _reviewController.text.trim(),
    );

    if (success && mounted) {
      _nameController.clear();
      _reviewController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showAllReviews(ThemeData theme, List<CustomerReview> reviews) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'All Reviews (${reviews.length})',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: reviews.length,
                    itemBuilder: (context, index) {
                      return ReviewCard(review: reviews[index]);
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
