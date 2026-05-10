import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../controllers/app_controllers.dart';
import '../../widgets/buttons/ohho_buttons.dart';
import '../../widgets/common/ohho_widgets.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final cartController = Get.put(CartController());
  String _promoCode = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: OhhoAppBar(
        title: AppStrings.yourCart,
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Obx(() {
        if (cartController.cartItems.isEmpty) {
          return OhhoEmptyState(
            icon: Icons.shopping_cart_outlined,
            title: AppStrings.emptyCart,
            subtitle: 'Add items to your cart to get started',
            actionLabel: AppStrings.continueShopping,
            onActionPressed: () => Navigator.pop(context),
          );
        }

        return Column(
          children: [
            // Cart items
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: cartController.cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartController.cartItems[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.darkCharcoal,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusLarge,
                      ),
                      border: Border.all(
                        color: AppColors.neonOrange.withValues(alpha: 0.2),
                      ),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        // Image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLarge,
                          ),
                          child: Image.network(
                            item.food.imageUrl,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 100,
                                height: 100,
                                color: AppColors.metallic,
                                child: const Icon(
                                  Icons.restaurant,
                                  color: AppColors.neonOrange,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        // Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.food.name,
                                style: AppTextStyles.heading3,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '₹${item.food.price.toStringAsFixed(0)}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.neonOrange,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Quantity controls
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      cartController.updateQuantity(
                                        item.food.id,
                                        item.quantity - 1,
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.metallic,
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(
                                        Icons.remove,
                                        size: 16,
                                        color: AppColors.mediumGrey,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                    ),
                                    child: Text(
                                      '${item.quantity}',
                                      style: AppTextStyles.bodyMedium,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      cartController.updateQuantity(
                                        item.food.id,
                                        item.quantity + 1,
                                      );
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.neonOrange,
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(
                                        Icons.add,
                                        size: 16,
                                        color: AppColors.white,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () {
                                      cartController.removeFromCart(
                                        item.food.id,
                                      );
                                    },
                                    child: const Icon(
                                      Icons.delete_outline,
                                      color: AppColors.errorRed,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Promo code section
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.darkCharcoal,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                  border: Border.all(
                    color: AppColors.neonOrange.withValues(alpha: 0.2),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          _promoCode = value;
                        },
                        style: AppTextStyles.bodyMedium,
                        decoration: InputDecoration(
                          hintText: AppStrings.promoCode,
                          border: InputBorder.none,
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.darkGrey,
                          ),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        final isValid = cartController.applyPromoCode(
                          _promoCode,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isValid
                                  ? 'Promo code applied'
                                  : 'Invalid promo code',
                            ),
                            backgroundColor: isValid
                                ? AppColors.successGreen
                                : AppColors.errorRed,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.neonOrange,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                      ),
                      child: Text('Apply', style: AppTextStyles.buttonMedium),
                    ),
                  ],
                ),
              ),
            ),
            // Price summary
            Container(
              decoration: BoxDecoration(
                color: AppColors.darkCharcoal,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppSpacing.radiusXL),
                  topRight: Radius.circular(AppSpacing.radiusXL),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  PriceRow(
                    label: AppStrings.subtotal,
                    price: '₹${cartController.subtotal.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 12),
                  PriceRow(
                    label: AppStrings.tax,
                    price: '₹${cartController.tax.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 12),
                  PriceRow(
                    label: AppStrings.deliveryFee,
                    price: '₹${cartController.deliveryFee.toStringAsFixed(2)}',
                  ),
                  if (cartController.promoDiscount.value > 0) ...[
                    const SizedBox(height: 12),
                    PriceRow(
                      label: 'Discount',
                      price:
                          '-₹${cartController.promoDiscount.value.toStringAsFixed(2)}',
                      priceColor: AppColors.successGreen,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(height: 1, color: AppColors.darkGrey),
                  const SizedBox(height: 16),
                  PriceRow(
                    label: AppStrings.total,
                    price: '₹${cartController.total.toStringAsFixed(2)}',
                    priceColor: AppColors.neonOrange,
                    isBold: true,
                  ),
                  const SizedBox(height: 16),
                  OhhoButton(
                    label: AppStrings.checkout.toUpperCase(),
                    onPressed: () => Navigator.pushNamed(context, '/checkout'),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
