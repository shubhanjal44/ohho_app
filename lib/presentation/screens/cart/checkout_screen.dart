import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../../controllers/app_controllers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/models.dart';
import '../../../services/notifications/notification_service.dart';
import '../../../services/payment/razorpay_service.dart';
import '../../../services/payment/upi_service.dart';
import '../../widgets/buttons/ohho_buttons.dart';
import '../../widgets/common/ohho_widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({Key? key}) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final cartController = Get.put(CartController());
  final orderController = Get.put(OrderController());
  final authController = Get.put(AuthController());
  final userController = Get.put(UserController());

  final RazorpayService _razorpayService = RazorpayService();
  final UpiService _upiService = UpiService();
  final NotificationService _notificationService = NotificationService();
  final Uuid _uuid = const Uuid();

  String _selectedPaymentMethod = 'upi';
  String _deliveryAddress = '123 Main Street, Apartment 4B, City - 110001';
  bool _isProcessing = false;
  bool _acceptedTerms = false;

  @override
  void initState() {
    super.initState();
    final userId = authController.currentUserId.value;
    if (userId != null && userId.isNotEmpty) {
      userController.loadProfile(userId);
    }
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    _notificationService.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (_deliveryAddress.trim().length < 10) {
      _showError('Please enter a valid delivery address');
      return;
    }

    if (!_acceptedTerms) {
      _showError('Please accept terms and conditions before placing order');
      return;
    }

    if (cartController.cartItems.isEmpty) {
      _showError('Your cart is empty');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final paymentOutcome = await _runSelectedPayment();
      if (!paymentOutcome.success) {
        _showError(paymentOutcome.message ?? 'Payment failed');
        return;
      }

      final order = Order(
        id: 'ORD${DateTime.now().millisecondsSinceEpoch}',
        userId: authController.currentUserId.value ?? 'guest_user',
        franchiseId: cartController.cartItems.first.food.franchiseId,
        items: cartController.cartItems.toList(),
        subtotal: cartController.subtotal,
        tax: cartController.tax,
        deliveryFee: cartController.deliveryFee,
        discount: cartController.promoDiscount.value,
        total: cartController.total,
        status: 'preparing',
        deliveryAddress: _deliveryAddress,
        paymentMethod: _selectedPaymentMethod,
        paymentStatus: paymentOutcome.status,
        paymentTransactionId: paymentOutcome.transactionId ?? '',
        promoCode: cartController.appliedPromoCode.value,
        createdAt: DateTime.now(),
        estimatedDeliveryTime: DateTime.now().add(const Duration(minutes: 40)),
        loyaltyPointsEarned: (cartController.total * 0.1).round(),
      );

      final createdOrder = await orderController.createOrder(order);

      if (_selectedPaymentMethod == 'wallet') {
        await userController.debitWallet(cartController.total);
      }
      await userController.updateLoyaltyPoints(createdOrder.loyaltyPointsEarned);

      await _notificationService.showLocalNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: 'Order placed',
        body: 'Your order ${createdOrder.id} is now being prepared.',
        payload: {'orderId': createdOrder.id},
      );

      cartController.clearCart();

      if (!mounted) {
        return;
      }
      Navigator.pushReplacementNamed(
        context,
        '/order-tracking',
        arguments: createdOrder,
      );
    } catch (_) {
      _showError(
        orderController.errorMessage.value ??
            'Unable to place order. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<_PaymentOutcome> _runSelectedPayment() async {
    switch (_selectedPaymentMethod) {
      case 'cod':
        return const _PaymentOutcome(
          success: true,
          status: 'cash_on_delivery',
          message: 'Cash on delivery selected',
        );
      case 'wallet':
        final walletBalance = userController.profile.value?.wallet ?? 0;
        if (walletBalance < cartController.total) {
          return const _PaymentOutcome(
            success: false,
            status: 'failed',
            message: 'Insufficient wallet balance',
          );
        }
        return _PaymentOutcome(
          success: true,
          status: 'wallet_paid',
          transactionId: 'WALLET-${_uuid.v4()}',
          message: 'Wallet payment successful',
        );
      case 'upi':
        return _processUpiPayment();
      case 'card':
        return _processCardPayment();
      default:
        return const _PaymentOutcome(
          success: false,
          status: 'failed',
          message: 'Unsupported payment method selected',
        );
    }
  }

  Future<_PaymentOutcome> _processUpiPayment() async {
    try {
      final apps = await _upiService.getInstalledApps();
      if (apps.isEmpty) {
        return const _PaymentOutcome(
          success: false,
          status: 'failed',
          message: 'No UPI app found on this device',
        );
      }

      final response = await _upiService.initiateTransaction(
        app: apps.first,
        receiverUpiId: AppConfigs.upiReceiverId,
        receiverName: AppConfigs.upiReceiverName,
        transactionRefId: 'OHHO-${DateTime.now().millisecondsSinceEpoch}',
        transactionNote: 'Ohho food order payment',
        amount: cartController.total,
      );

      if (!_upiService.verifyTransaction(response)) {
        return _PaymentOutcome(
          success: false,
          status: 'failed',
          transactionId: response.transactionId,
          message: 'UPI payment was not completed',
        );
      }

      return _PaymentOutcome(
        success: true,
        status: 'paid',
        transactionId: response.transactionId ?? 'UPI-${_uuid.v4()}',
        message: 'UPI payment successful',
      );
    } catch (error) {
      return _PaymentOutcome(
        success: false,
        status: 'failed',
        message: 'UPI payment failed: $error',
      );
    }
  }

  Future<_PaymentOutcome> _processCardPayment() async {
    if (AppConfigs.razorpayTestKey.isEmpty) {
      return const _PaymentOutcome(
        success: false,
        status: 'failed',
        message:
            'Razorpay key missing. Set --dart-define=RAZORPAY_KEY_ID=rzp_test_xxx',
      );
    }

    try {
      _razorpayService.initialize(keyId: AppConfigs.razorpayTestKey);
      final result = await _razorpayService.startPayment(
        amount: cartController.total,
        description: 'Ohho order payment',
        prefillContact: userController.profile.value?.phone ?? '',
        prefillEmail:
            userController.profile.value?.email ??
            authController.currentUserEmail.value ??
            '',
        receiptId: 'RCPT-${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result.status != RazorpayPaymentStatus.success &&
          result.status != RazorpayPaymentStatus.externalWallet) {
        return _PaymentOutcome(
          success: false,
          status: 'failed',
          transactionId: result.paymentId,
          message: result.message ?? 'Card payment failed',
        );
      }

      final verified = result.paymentId != null &&
          result.orderId != null &&
          result.signature != null &&
          _razorpayService.verifyPayment(
            paymentId: result.paymentId!,
            orderId: result.orderId!,
            signature: result.signature!,
          );

      if (!verified && result.status == RazorpayPaymentStatus.success) {
        return const _PaymentOutcome(
          success: false,
          status: 'failed',
          message: 'Payment verification failed',
        );
      }

      return _PaymentOutcome(
        success: true,
        status: 'paid',
        transactionId: result.paymentId ?? 'RAZOR-${_uuid.v4()}',
        message: 'Card payment successful',
      );
    } catch (error) {
      return _PaymentOutcome(
        success: false,
        status: 'failed',
        message: 'Card payment failed: $error',
      );
    }
  }

  Future<void> _editAddress() async {
    final controller = TextEditingController(text: _deliveryAddress);
    final newAddress = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkCharcoal,
          title: Text('Update Delivery Address', style: AppTextStyles.heading3),
          content: TextField(
            controller: controller,
            minLines: 2,
            maxLines: 3,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.white),
            decoration: const InputDecoration(
              hintText: 'Enter complete address',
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

    if (newAddress == null || newAddress.isEmpty) {
      return;
    }

    setState(() {
      _deliveryAddress = newAddress;
    });

    await userController.addAddress(newAddress);
    await userController.setDefaultAddress(newAddress);
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.errorRed),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => !_isProcessing,
      child: Scaffold(
        backgroundColor: AppColors.primaryBlack,
        appBar: OhhoAppBar(
          title: 'Checkout',
          showBackButton: true,
          onBackPressed: _isProcessing ? null : () => Navigator.pop(context),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Delivery Address', style: AppTextStyles.heading2),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.darkCharcoal,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                    border: Border.all(
                      color: AppColors.neonOrange.withValues(alpha: 0.3),
                    ),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Home', style: AppTextStyles.bodyLarge),
                          GestureDetector(
                            onTap: _isProcessing ? null : _editAddress,
                            child: Text(
                              'Change',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.neonOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_deliveryAddress, style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(AppStrings.selectPayment, style: AppTextStyles.heading2),
                const SizedBox(height: 12),
                _buildPaymentOption(
                  'upi',
                  'UPI',
                  Icons.smartphone,
                  'Google Pay, PhonePe, Paytm',
                ),
                _buildPaymentOption(
                  'card',
                  'Credit / Debit Card',
                  Icons.credit_card,
                  'Razorpay card checkout',
                ),
                _buildPaymentOption(
                  'wallet',
                  'Ohho Wallet',
                  Icons.account_balance_wallet,
                  'Use your wallet balance',
                ),
                _buildPaymentOption(
                  'cod',
                  'Cash on Delivery',
                  Icons.money,
                  'Pay when you receive',
                ),
                const SizedBox(height: 24),
                Text('Order Summary', style: AppTextStyles.heading2),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.darkCharcoal,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    children: [
                      PriceRow(
                        label: 'Subtotal',
                        price: 'Rs ${cartController.subtotal.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 12),
                      PriceRow(
                        label: 'Tax (5%)',
                        price: 'Rs ${cartController.tax.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 12),
                      PriceRow(
                        label: 'Delivery Fee',
                        price:
                            'Rs ${cartController.deliveryFee.toStringAsFixed(2)}',
                      ),
                      if (cartController.promoDiscount.value > 0) ...[
                        const SizedBox(height: 12),
                        PriceRow(
                          label: 'Discount (${cartController.appliedPromoCode.value})',
                          price:
                              '- Rs ${cartController.promoDiscount.value.toStringAsFixed(2)}',
                          priceColor: AppColors.successGreen,
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(height: 1, color: AppColors.darkGrey),
                      const SizedBox(height: 16),
                      PriceRow(
                        label: 'Total Amount',
                        price: 'Rs ${cartController.total.toStringAsFixed(2)}',
                        priceColor: AppColors.neonOrange,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Checkbox(
                      value: _acceptedTerms,
                      onChanged: _isProcessing
                          ? null
                          : (value) {
                              setState(() {
                                _acceptedTerms = value ?? false;
                              });
                            },
                      activeColor: AppColors.neonOrange,
                    ),
                    Expanded(
                      child: Text(
                        'I agree to the terms and conditions',
                        style: AppTextStyles.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                OhhoButton(
                  label: 'Place Order'.toUpperCase(),
                  onPressed: _processPayment,
                  isLoading: _isProcessing,
                  isEnabled: !_isProcessing,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
    String id,
    String title,
    IconData icon,
    String subtitle,
  ) {
    final isSelected = _selectedPaymentMethod == id;

    return GestureDetector(
      onTap: _isProcessing
          ? null
          : () {
              setState(() {
                _selectedPaymentMethod = id;
              });
            },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.darkCharcoal,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          border: Border.all(
            color: isSelected ? AppColors.neonOrange : AppColors.darkGrey,
            width: 2,
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.metallic,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.neonOrange : AppColors.mediumGrey,
                size: 24,
              ),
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
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.neonOrange : AppColors.darkGrey,
                  width: 2,
                ),
                color: isSelected ? AppColors.neonOrange : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 14, color: AppColors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentOutcome {
  const _PaymentOutcome({
    required this.success,
    required this.status,
    this.message,
    this.transactionId,
  });

  final bool success;
  final String status;
  final String? message;
  final String? transactionId;
}
