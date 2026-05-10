import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/app_controllers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_time_extensions.dart';
import '../../../models/models.dart';
import '../../../services/notifications/notification_service.dart';
import '../../widgets/buttons/ohho_buttons.dart';
import '../../widgets/common/ohho_widgets.dart';

class OrderTrackingScreen extends StatefulWidget {
  final Order? order;

  const OrderTrackingScreen({Key? key, this.order}) : super(key: key);

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen>
    with SingleTickerProviderStateMixin {
  final orderController = Get.put(OrderController());
  final NotificationService _notificationService = NotificationService();

  late Order currentOrder;
  late AnimationController _animationController;
  Timer? _trackingTimer;
  double _estimatedDistanceKm = 4.2;

  @override
  void initState() {
    super.initState();
    currentOrder = _resolveOrder();
    orderController.trackOrderRealtime(currentOrder.id);
    orderController.ensureDeliveryPartnerInfo(currentOrder.id);
    _syncOrderFromController();
    _startLiveTracking();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  void _syncOrderFromController() {
    final order = orderController.orders.firstWhereOrNull(
      (entry) => entry.id == currentOrder.id,
    );
    if (order != null) {
      currentOrder = order;
    }
  }

  Order _resolveOrder() {
    final args = Get.arguments;
    if (args is Order) {
      return args;
    }
    if (widget.order != null) {
      return widget.order!;
    }
    if (orderController.currentOrder.value != null) {
      return orderController.currentOrder.value!;
    }
    return Order(
      id: '00000',
      userId: 'guest',
      franchiseId: 'unknown',
      items: const <CartItem>[],
      subtotal: 0,
      tax: 0,
      deliveryFee: 0,
      discount: 0,
      total: 0,
      status: 'preparing',
      deliveryAddress: 'Address not available',
      paymentMethod: 'Unknown',
      createdAt: DateTime.now(),
      estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 30)),
    );
  }

  void _startLiveTracking() {
    _trackingTimer = Timer.periodic(const Duration(seconds: 6), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (currentOrder.status == 'delivered' || currentOrder.status == 'cancelled') {
        timer.cancel();
        return;
      }

      final newDistance = (_estimatedDistanceKm - 0.5).clamp(0, 10);
      _estimatedDistanceKm = newDistance.toDouble();

      final nextStatus = newDistance <= 0.5
          ? 'delivered'
          : newDistance <= 2
          ? 'outForDelivery'
          : newDistance <= 3.5
          ? 'pickedUp'
          : 'preparing';

      final updatedOrder = Order(
        id: currentOrder.id,
        userId: currentOrder.userId,
        franchiseId: currentOrder.franchiseId,
        items: currentOrder.items,
        subtotal: currentOrder.subtotal,
        tax: currentOrder.tax,
        deliveryFee: currentOrder.deliveryFee,
        discount: currentOrder.discount,
        total: currentOrder.total,
        status: nextStatus,
        deliveryAddress: currentOrder.deliveryAddress,
        deliveryPartnerName: currentOrder.deliveryPartnerName,
        deliveryPartnerPhone: currentOrder.deliveryPartnerPhone,
        deliveryPartnerLatitude: currentOrder.deliveryPartnerLatitude + 0.0007,
        deliveryPartnerLongitude: currentOrder.deliveryPartnerLongitude + 0.0005,
        deliveryPartnerRating: currentOrder.deliveryPartnerRating,
        paymentMethod: currentOrder.paymentMethod,
        promoCode: currentOrder.promoCode,
        loyaltyPointsEarned: currentOrder.loyaltyPointsEarned,
        paymentStatus: currentOrder.paymentStatus,
        paymentTransactionId: currentOrder.paymentTransactionId,
        createdAt: currentOrder.createdAt,
        estimatedDeliveryTime: DateTime.now().add(
          Duration(minutes: (_estimatedDistanceKm * 6).round()),
        ),
        deliveredAt: nextStatus == 'delivered' ? DateTime.now() : null,
      );

      orderController.addOrder(updatedOrder);
      if (nextStatus != currentOrder.status) {
        await orderController.updateOrderStatus(currentOrder.id, nextStatus);
      }

      if (nextStatus == 'delivered') {
        await _notificationService.showLocalNotification(
          id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
          title: 'Order delivered',
          body: 'Your order ${currentOrder.id} has been delivered.',
          payload: {'orderId': currentOrder.id},
        );
      }

      setState(() {
        currentOrder = updatedOrder;
      });
    });
  }

  @override
  void dispose() {
    _trackingTimer?.cancel();
    orderController.stopRealtimeTracking();
    _animationController.dispose();
    _notificationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statuses = <String>['Preparing', 'Picked Up', 'Out for Delivery', 'Delivered'];
    final statusLabel = currentOrder.status == 'preparing'
        ? 'Preparing'
        : currentOrder.status == 'pickedUp'
        ? 'Picked Up'
        : currentOrder.status == 'outForDelivery'
        ? 'Out for Delivery'
        : 'Delivered';
    final statusIndex = statuses.indexOf(statusLabel).clamp(0, 3);
    final progress = (statusIndex + 1) / statuses.length;

    return Scaffold(
      backgroundColor: AppColors.primaryBlack,
      appBar: OhhoAppBar(
        title: 'Order Tracking',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.neonGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXL),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.neonOrange.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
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
                              'Order #${currentOrder.id}',
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              statusLabel,
                              style: AppTextStyles.heading1.copyWith(
                                color: AppColors.white,
                                fontSize: 20,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.2),
                          ),
                          child: const Icon(
                            Icons.delivery_dining,
                            color: AppColors.white,
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Est. Delivery',
                      style: AppTextStyles.label.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      currentOrder.estimatedDeliveryTime?.toFormattedTime() ?? '30 mins',
                      style: AppTextStyles.heading2.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: progress,
                      backgroundColor: AppColors.white.withValues(alpha: 0.25),
                      color: AppColors.white,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Live Delivery Tracking', style: AppTextStyles.heading2),
              const SizedBox(height: 12),
              Container(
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
                    Text(
                      'Rider is ${_estimatedDistanceKm.toStringAsFixed(1)} km away',
                      style: AppTextStyles.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Lat: ${currentOrder.deliveryPartnerLatitude.toStringAsFixed(5)}, '
                      'Lng: ${currentOrder.deliveryPartnerLongitude.toStringAsFixed(5)}',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Destination: ${currentOrder.deliveryAddress}',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Order Progress', style: AppTextStyles.heading2),
              const SizedBox(height: 16),
              OrderStatusTimeline(
                statuses: statuses,
                currentStatusIndex: statusIndex,
                timestamps: const <String>['Now', '10 mins', '25 mins', '35 mins'],
              ),
              const SizedBox(height: 24),
              Text('Delivery Partner', style: AppTextStyles.heading2),
              const SizedBox(height: 12),
              Container(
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
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.purpleGradient,
                      ),
                      child: const Center(
                        child: Icon(Icons.person, color: AppColors.white, size: 32),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentOrder.deliveryPartnerName.isNotEmpty
                                ? currentOrder.deliveryPartnerName
                                : 'Rider assigned',
                            style: AppTextStyles.bodyLarge,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: AppColors.electricYellow,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                currentOrder.deliveryPartnerRating.toStringAsFixed(1),
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.phone),
                      color: AppColors.neonOrange,
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.message),
                      color: AppColors.neonOrange,
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Order Items', style: AppTextStyles.heading2),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.darkCharcoal,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                ),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: List.generate(currentOrder.items.length, (index) {
                    final item = currentOrder.items[index];
                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.food.name, style: AppTextStyles.bodyLarge),
                                  const SizedBox(height: 4),
                                  Text('x${item.quantity}', style: AppTextStyles.caption),
                                ],
                              ),
                            ),
                            Text(
                              'Rs ${(item.food.price * item.quantity).toStringAsFixed(0)}',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.neonOrange,
                              ),
                            ),
                          ],
                        ),
                        if (index < currentOrder.items.length - 1) ...[
                          const SizedBox(height: 12),
                          Container(height: 1, color: AppColors.darkGrey),
                          const SizedBox(height: 12),
                        ],
                      ],
                    );
                  }),
                ),
              ),
              const SizedBox(height: 24),
              OhhoOutlineButton(label: 'Need Help?', onPressed: () {}),
              const SizedBox(height: 16),
              OhhoButton(
                label: 'Back to Home',
                onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
