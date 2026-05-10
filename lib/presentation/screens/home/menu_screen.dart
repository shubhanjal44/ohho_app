import 'package:flutter/material.dart' hide MenuController;
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/responsive_helper.dart';
import '../../../controllers/app_controllers.dart';
import '../../../models/models.dart';
import '../../widgets/cards/ohho_cards.dart';
import '../../widgets/buttons/ohho_buttons.dart';
import '../../widgets/common/ohho_widgets.dart';
import 'food_details_screen.dart';

class MenuScreen extends StatefulWidget {
  final Franchise franchise;

  const MenuScreen({Key? key, required this.franchise}) : super(key: key);

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final menuController = Get.put(MenuController());
  final cartController = Get.put(CartController());

  @override
  void initState() {
    super.initState();
    menuController.loadFoodItems(franchiseId: widget.franchise.id);
    menuController.enableRealtimeStockUpdates(franchiseId: widget.franchise.id);
  }

  @override
  void dispose() {
    menuController.disableRealtimeStockUpdates();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: OhhoAppBar(
        title: widget.franchise.name,
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            color: AppColors.neonOrange,
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Franchise info header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                color: AppColors.darkCharcoal,
              ),
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.franchise.name,
                              style: AppTextStyles.heading3,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: AppColors.electricYellow,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  widget.franchise.rating.toStringAsFixed(1),
                                  style: AppTextStyles.bodySmall,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '(${widget.franchise.reviews} reviews)',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  color: AppColors.neonOrange,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${widget.franchise.minDeliveryTime} - ${widget.franchise.maxDeliveryTime} mins',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: widget.franchise.isOpen
                              ? AppColors.successGreen
                              : AppColors.errorRed,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMedium,
                          ),
                        ),
                        child: Text(
                          widget.franchise.isOpen ? 'Open' : 'Closed',
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Category filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SizedBox(
              height: 50,
              child: Obx(() {
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: menuController.categories.length,
                  itemBuilder: (context, index) {
                    final category = menuController.categories[index];
                    final isSelected =
                        category == menuController.selectedCategory.value;

                    return GestureDetector(
                      onTap: () {
                        menuController.filterByCategory(category);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: AppSpacing.md),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.neonOrange
                              : AppColors.darkCharcoal,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMedium,
                          ),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.neonOrange
                                : AppColors.darkGrey,
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            category,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.mediumGrey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          // Food items grid
          Expanded(
            child: Obx(() {
              if (menuController.isLoading.value) {
                return const OhhoLoadingIndicator();
              }

              final items = menuController.filteredItems;

              if (items.isEmpty) {
                return OhhoEmptyState(
                  icon: Icons.restaurant_menu,
                  title: 'No items found',
                  subtitle: 'Try selecting a different category',
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: ResponsiveHelper.getCrossAxisCount(context),
                  childAspectRatio: 0.8,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final food = items[index];

                  return FoodCardSmall(
                    imageUrl: food.imageUrl,
                    title: food.name,
                    price: '₹${food.price.toStringAsFixed(0)}',
                    rating: food.rating,
                    inStock: food.inStock,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => FoodDetailsScreen(food: food),
                        ),
                      );
                    },
                    onAddToCart: () {
                      cartController.addToCart(food);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${food.name} added to cart'),
                          backgroundColor: AppColors.successGreen,
                          duration: const Duration(milliseconds: 800),
                        ),
                      );
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return const SizedBox();
        }

        return OhhoFloatingButton(
          icon: Icons.shopping_cart,
          onPressed: () => Navigator.pushNamed(context, '/cart'),
          backgroundColor: AppColors.neonOrange,
          hasGlow: true,
        );
      }),
    );
  }
}
