import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/common/ohho_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _shopOpen = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: OhhoAppBar(
        title: 'Franchise Dashboard',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            color: AppColors.errorRed,
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Shop status card
              Container(
                decoration: BoxDecoration(
                  gradient: _shopOpen
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.successGreen.withValues(alpha: 0.2),
                            AppColors.successGreen.withValues(alpha: 0.1),
                          ],
                        )
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.errorRed.withValues(alpha: 0.2),
                            AppColors.errorRed.withValues(alpha: 0.1),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                  border: Border.all(
                    color: _shopOpen
                        ? AppColors.successGreen
                        : AppColors.errorRed,
                    width: 2,
                  ),
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Shop Status', style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 8),
                        Text(
                          _shopOpen ? 'OPEN' : 'CLOSED',
                          style: AppTextStyles.displayMedium.copyWith(
                            color: _shopOpen
                                ? AppColors.successGreen
                                : AppColors.errorRed,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _shopOpen = !_shopOpen;
                        });
                      },
                      child: Container(
                        width: 70,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _shopOpen
                              ? AppColors.successGreen
                              : AppColors.darkGrey,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusRound,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (!_shopOpen) const Expanded(child: SizedBox()),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.white,
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 20,
                                color: AppColors.primaryBlack,
                              ),
                            ),
                            if (_shopOpen) const Expanded(child: SizedBox()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Stats
              Text('Today\'s Performance', style: AppTextStyles.heading2),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard('28', 'Orders', AppColors.neonOrange),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildStatCard(
                      '₹8,540',
                      'Revenue',
                      AppColors.neonPink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      '4.8',
                      'Rating',
                      AppColors.electricYellow,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildStatCard('156', 'Reviews', AppColors.neonCyan),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Menu sections
              Text('Management', style: AppTextStyles.heading2),
              const SizedBox(height: 16),
              _buildMenuCard(
                'Incoming Orders',
                Icons.receipt_long,
                'View and manage orders',
                () {},
              ),
              _buildMenuCard(
                'Inventory',
                Icons.inventory,
                'Update food availability',
                () {},
              ),
              _buildMenuCard(
                'Menu Items',
                Icons.restaurant_menu,
                'Edit prices and items',
                () {},
              ),
              _buildMenuCard(
                'Analytics',
                Icons.analytics,
                'View detailed reports',
                () {},
              ),
              _buildMenuCard(
                'Delivery Partners',
                Icons.two_wheeler,
                'Manage couriers',
                () {},
              ),
              _buildMenuCard(
                'Customer Feedback',
                Icons.feedback,
                'Read reviews and ratings',
                () {},
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkCharcoal,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            ),
            child: Icon(Icons.trending_up, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value, style: AppTextStyles.heading2.copyWith(color: color)),
          const SizedBox(height: 4),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    String title,
    IconData icon,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.darkCharcoal,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          border: Border.all(
            color: AppColors.neonOrange.withValues(alpha: 0.2),
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.neonOrange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
              ),
              child: Icon(icon, color: AppColors.neonOrange, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyLarge),
                  const SizedBox(height: 4),
                  Text(subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppColors.mediumGrey,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
