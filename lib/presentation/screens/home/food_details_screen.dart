import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../controllers/app_controllers.dart';
import '../../../models/models.dart';
import '../../widgets/buttons/ohho_buttons.dart';

class FoodDetailsScreen extends StatefulWidget {
  final FoodItem food;

  const FoodDetailsScreen({Key? key, required this.food}) : super(key: key);

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  final cartController = Get.put(CartController());
  int _quantity = 1;
  final List<String> _selectedToppings = [];
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero image
                Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: 320,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.darkCharcoal,
                            AppColors.darkCharcoal.withValues(alpha: 0.5),
                          ],
                        ),
                      ),
                      child: Image.network(
                        widget.food.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppColors.metallic,
                            child: const Icon(
                              Icons.restaurant,
                              color: AppColors.neonOrange,
                              size: 80,
                            ),
                          );
                        },
                      ),
                    ),
                    // Back button
                    Positioned(
                      top: 16,
                      left: 16,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.darkCharcoal,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.arrow_back_ios,
                            color: AppColors.neonOrange,
                          ),
                        ),
                      ),
                    ),
                    // Wishlist button
                    Positioned(
                      top: 16,
                      right: 16,
                      child: GestureDetector(
                        onTap: () {},
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.darkCharcoal,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.favorite_border,
                            color: AppColors.neonPink,
                          ),
                        ),
                      ),
                    ),
                    // Rating badge
                    Positioned(
                      bottom: 12,
                      left: 12,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.darkCharcoal,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMedium,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: AppColors.electricYellow,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.food.rating.toStringAsFixed(1),
                              style: AppTextStyles.heading3.copyWith(
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${widget.food.reviews})',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.food.name,
                                  style: AppTextStyles.heading1,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.food.category,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.mediumGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${widget.food.price.toStringAsFixed(0)}',
                            style: AppTextStyles.displayMedium.copyWith(
                              color: AppColors.neonOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Description
                      Text(
                        widget.food.description,
                        style: AppTextStyles.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                      // Ingredients
                      if (widget.food.ingredients.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ingredients', style: AppTextStyles.heading3),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: widget.food.ingredients
                                  .map(
                                    (ingredient) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.darkCharcoal,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusMedium,
                                        ),
                                        border: Border.all(
                                          color: AppColors.neonOrange
                                              .withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(
                                        ingredient,
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      // Toppings section
                      Text('Add Toppings', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            ['Extra Cheese', 'Bacon', 'Jalapeños', 'Onions']
                                .map(
                                  (topping) => GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        if (_selectedToppings.contains(
                                          topping,
                                        )) {
                                          _selectedToppings.remove(topping);
                                        } else {
                                          _selectedToppings.add(topping);
                                        }
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.sm,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            _selectedToppings.contains(topping)
                                            ? AppColors.neonOrange
                                            : AppColors.darkCharcoal,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusMedium,
                                        ),
                                        border: Border.all(
                                          color:
                                              _selectedToppings.contains(
                                                topping,
                                              )
                                              ? AppColors.neonOrange
                                              : AppColors.darkGrey,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        topping,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color:
                                              _selectedToppings.contains(
                                                topping,
                                              )
                                              ? AppColors.white
                                              : AppColors.mediumGrey,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                      const SizedBox(height: 20),
                      // Special instructions
                      Text(
                        'Special Instructions',
                        style: AppTextStyles.heading3,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesController,
                        maxLines: 3,
                        style: AppTextStyles.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Add any special requests...',
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.darkGrey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Quantity selector
                      Row(
                        children: [
                          Text('Quantity', style: AppTextStyles.heading3),
                          const Spacer(),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (_quantity > 1) {
                                    setState(() {
                                      _quantity--;
                                    });
                                  }
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.darkCharcoal,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.neonOrange,
                                      width: 1.5,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: const Icon(
                                    Icons.remove,
                                    color: AppColors.neonOrange,
                                    size: 18,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                ),
                                child: Text(
                                  _quantity.toString(),
                                  style: AppTextStyles.heading2,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _quantity++;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.neonOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: const Icon(
                                    Icons.add,
                                    color: AppColors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Bottom button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primaryBlack.withValues(alpha: 0),
                    AppColors.primaryBlack,
                  ],
                ),
              ),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: OhhoButton(
                label:
                    'Add to Cart - ₹${(widget.food.price * _quantity).toStringAsFixed(0)}',
                onPressed: () {
                  cartController.addToCart(widget.food, quantity: _quantity);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${widget.food.name} x $_quantity added to cart',
                      ),
                      backgroundColor: AppColors.successGreen,
                      duration: const Duration(milliseconds: 800),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
