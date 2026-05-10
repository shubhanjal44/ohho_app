import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/app_controllers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../widgets/buttons/ohho_buttons.dart';
import '../../widgets/common/ohho_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final authController = Get.put(AuthController());
  final userController = Get.put(UserController());

  @override
  void initState() {
    super.initState();
    final userId = authController.currentUserId.value;
    if (userId != null && userId.isNotEmpty) {
      userController.loadProfile(userId);
    }
  }

  Future<void> _addAddress() async {
    final controller = TextEditingController();
    final address = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkCharcoal,
          title: Text('Add Address', style: AppTextStyles.heading3),
          content: TextField(
            controller: controller,
            minLines: 2,
            maxLines: 3,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white),
            decoration: const InputDecoration(hintText: 'Enter full address'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    if (address == null || address.isEmpty) {
      return;
    }
    await userController.addAddress(address);
  }

  Future<void> _addPaymentMethod() async {
    final controller = TextEditingController();
    final method = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkCharcoal,
          title: Text('Add Payment Method', style: AppTextStyles.heading3),
          content: TextField(
            controller: controller,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white),
            decoration: const InputDecoration(
              hintText: 'Example: Visa **** 1234 / UPI: yourid@bank',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (method == null || method.isEmpty) {
      return;
    }
    await userController.addPaymentMethod(method);
  }

  Future<void> _topUpWallet() async {
    final controller = TextEditingController(text: '500');
    final value = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkCharcoal,
          title: Text('Top Up Wallet', style: AppTextStyles.heading3),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white),
            decoration: const InputDecoration(hintText: 'Amount in Rs'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(controller.text.trim()) ?? 0;
                Navigator.pop(context, amount);
              },
              child: const Text('Top Up'),
            ),
          ],
        );
      },
    );

    if (value == null || value <= 0) {
      return;
    }
    await userController.creditWallet(value);
  }

  Future<void> _redeemPoints() async {
    try {
      await userController.redeemPoints(points: 500, walletCredit: 50);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Redeemed 500 points for Rs 50 wallet credit'),
            backgroundColor: AppColors.successGreen,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: OhhoAppBar(
        title: AppStrings.myProfile,
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Obx(() {
        final profile = userController.profile.value;
        final displayName = profile?.name ?? 'Guest User';
        final displayEmail = profile?.email ?? 'guest@ohho.app';
        final displayPhone = (profile?.phone.isNotEmpty ?? false)
            ? profile!.phone
            : 'Phone not added';
        final loyaltyPoints = profile?.loyaltyPoints ?? 0;
        final walletBalance = profile?.wallet ?? 0.0;
        final loyaltyTier = profile?.loyaltyTier ?? 'bronze';
        final addresses = profile?.addresses ?? const <String>[];
        final paymentMethods = profile?.paymentMethods ?? const <String>[];

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.neonGradient,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.white.withValues(alpha: 0.2),
                          border: Border.all(color: AppColors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: AppColors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: AppTextStyles.heading2.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              displayEmail,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              displayPhone,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlack.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          loyaltyTier.toUpperCase(),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: _buildStatCard('125', 'Total Orders')),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildStatCard('$loyaltyPoints', 'Loyalty Points'),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _buildStatCard(
                        'Rs ${walletBalance.toStringAsFixed(0)}',
                        'Wallet Balance',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OhhoOutlineButton(
                        label: 'Top Up Wallet',
                        onPressed: _topUpWallet,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: OhhoOutlineButton(
                        label: 'Redeem 500 pts',
                        onPressed: _redeemPoints,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildAddressSection(addresses, profile?.defaultAddress ?? ''),
                const SizedBox(height: 24),
                _buildPaymentMethodsSection(paymentMethods),
                const SizedBox(height: 24),
                _buildMenuSection('Support', [
                  _MenuItem('Help & Support', Icons.help, () {}),
                  _MenuItem('About Ohho', Icons.info, () {}),
                  _MenuItem('Rate App', Icons.star, () {}),
                ]),
                const SizedBox(height: 24),
                OhhoOutlineButton(
                  label: AppStrings.logout.toUpperCase(),
                  onPressed: () async {
                    await authController.logout();
                    if (mounted) {
                      Navigator.pushReplacementNamed(context, '/login');
                    }
                  },
                  borderColor: AppColors.errorRed,
                  textColor: AppColors.errorRed,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildAddressSection(List<String> addresses, String defaultAddress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Saved Addresses', style: AppTextStyles.heading3),
            TextButton(onPressed: _addAddress, child: const Text('Add')),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.darkCharcoal,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          child: addresses.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text('No saved address', style: AppTextStyles.bodySmall),
                )
              : Column(
                  children: addresses.map((address) {
                    final isDefault = address == defaultAddress;
                    return ListTile(
                      title: Text(address, style: AppTextStyles.bodyMedium),
                      subtitle: isDefault
                          ? Text(
                              'Default',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.neonOrange,
                              ),
                            )
                          : null,
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.mediumGrey,
                        ),
                        onSelected: (value) {
                          if (value == 'default') {
                            userController.setDefaultAddress(address);
                          } else if (value == 'delete') {
                            userController.removeAddress(address);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'default',
                            child: Text('Set as default'),
                          ),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodsSection(List<String> paymentMethods) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Payment Methods', style: AppTextStyles.heading3),
            TextButton(onPressed: _addPaymentMethod, child: const Text('Add')),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.darkCharcoal,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          child: paymentMethods.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    'No payment methods saved',
                    style: AppTextStyles.bodySmall,
                  ),
                )
              : Column(
                  children: paymentMethods.map((method) {
                    return ListTile(
                      leading: const Icon(
                        Icons.credit_card,
                        color: AppColors.neonOrange,
                      ),
                      title: Text(method, style: AppTextStyles.bodyMedium),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.errorRed,
                        ),
                        onPressed: () => userController.removePaymentMethod(method),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkCharcoal,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: AppColors.neonOrange.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.heading3.copyWith(color: AppColors.neonOrange),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.heading3),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.darkCharcoal,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              return Column(
                children: [
                  GestureDetector(
                    onTap: item.onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Icon(item.icon, color: AppColors.neonOrange, size: 20),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(item.label, style: AppTextStyles.bodyLarge),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: AppColors.mediumGrey,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (index < items.length - 1)
                    Container(height: 1, color: AppColors.darkGrey),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _MenuItem {
  const _MenuItem(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}
