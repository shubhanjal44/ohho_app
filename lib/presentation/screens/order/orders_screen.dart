import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_time_extensions.dart';
import '../../../controllers/app_controllers.dart';
import '../../../models/models.dart';
import '../../widgets/cards/ohho_cards.dart';
import '../../widgets/common/ohho_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({Key? key}) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  final orderController = Get.put(OrderController());
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: OhhoAppBar(
        title: AppStrings.orderHistory,
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: AppColors.neonOrange,
            unselectedLabelColor: AppColors.mediumGrey,
            indicator: UnderlineTabIndicator(
              borderSide: const BorderSide(
                color: AppColors.neonOrange,
                width: 3,
              ),
              insets: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            ),
            tabs: const [
              Tab(child: Text('Active', style: AppTextStyles.bodyLarge)),
              Tab(child: Text('Completed', style: AppTextStyles.bodyLarge)),
            ],
          ),
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Active orders
                _buildOrderList(
                  orderController.getActiveOrders(),
                  isEmpty: 'No active orders',
                ),
                // Completed orders
                _buildOrderList(
                  orderController.getCompletedOrders(),
                  isEmpty: 'No order history',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderList(List<Order> orders, {required String isEmpty}) {
    if (orders.isEmpty) {
      return OhhoEmptyState(
        icon: Icons.receipt_long,
        title: isEmpty,
        subtitle: 'Your orders will appear here',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, '/order-tracking', arguments: order);
          },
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.id.substring(3, 8)}',
                          style: AppTextStyles.bodyLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.createdAt.toFormattedDate(),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    StatusBadge(
                      status: order.status
                          .replaceFirst(
                            order.status[0],
                            order.status[0].toUpperCase(),
                          )
                          .replaceAll(RegExp(r'(?<=[a-z])(?=[A-Z])'), ' '),
                      backgroundColor: order.status == 'delivered'
                          ? AppColors.successGreen
                          : order.status == 'cancelled'
                          ? AppColors.errorRed
                          : AppColors.neonOrange,
                      textColor: AppColors.white,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${order.items.length} item${order.items.length > 1 ? 's' : ''}',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '₹${order.total.toStringAsFixed(0)}',
                          style: AppTextStyles.heading3.copyWith(
                            color: AppColors.neonOrange,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: AppColors.mediumGrey,
                      size: 16,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
