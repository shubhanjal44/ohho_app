import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

enum RazorpayPaymentStatus { success, failure, cancelled, externalWallet }

class RazorpayPaymentResult {
  RazorpayPaymentResult({
    required this.status,
    this.paymentId,
    this.orderId,
    this.signature,
    this.code,
    this.message,
    this.walletName,
  });

  final RazorpayPaymentStatus status;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final int? code;
  final String? message;
  final String? walletName;
}

class RazorpayService {
  RazorpayService() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  late final Razorpay _razorpay;
  String? _keyId;
  Completer<RazorpayPaymentResult>? _paymentCompleter;

  void initialize({required String keyId}) {
    _keyId = keyId;
  }

  Future<RazorpayPaymentResult> startPayment({
    required double amount,
    required String description,
    required String prefillContact,
    required String prefillEmail,
    String currency = 'INR',
    String? merchantName,
    String? receiptId,
    Duration timeout = const Duration(minutes: 5),
  }) async {
    if (_keyId == null || _keyId!.isEmpty) {
      throw StateError('Razorpay key is not initialized.');
    }

    _paymentCompleter = Completer<RazorpayPaymentResult>();

    final options = {
      'key': _keyId,
      'amount': (amount * 100).round(),
      'name': merchantName ?? 'Ohho',
      'description': description,
      'currency': currency,
      'prefill': {'contact': prefillContact, 'email': prefillEmail},
      if (receiptId != null && receiptId.isNotEmpty) 'receipt': receiptId,
    };

    try {
      _razorpay.open(options);
      return _paymentCompleter!.future.timeout(timeout);
    } on TimeoutException {
      return RazorpayPaymentResult(
        status: RazorpayPaymentStatus.cancelled,
        message: 'Payment timed out.',
      );
    } catch (error) {
      if (!_paymentCompleter!.isCompleted) {
        _paymentCompleter!.complete(
          RazorpayPaymentResult(
            status: RazorpayPaymentStatus.failure,
            message: error.toString(),
          ),
        );
      }
      return _paymentCompleter!.future;
    }
  }

  bool verifyPayment({
    required String paymentId,
    required String orderId,
    required String signature,
  }) {
    return paymentId.isNotEmpty && orderId.isNotEmpty && signature.isNotEmpty;
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    if (_paymentCompleter == null || _paymentCompleter!.isCompleted) {
      return;
    }
    _paymentCompleter!.complete(
      RazorpayPaymentResult(
        status: RazorpayPaymentStatus.success,
        paymentId: response.paymentId,
        orderId: response.orderId,
        signature: response.signature,
      ),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (_paymentCompleter == null || _paymentCompleter!.isCompleted) {
      return;
    }
    _paymentCompleter!.complete(
      RazorpayPaymentResult(
        status: response.code == Razorpay.PAYMENT_CANCELLED
            ? RazorpayPaymentStatus.cancelled
            : RazorpayPaymentStatus.failure,
        code: response.code,
        message: response.message,
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (_paymentCompleter == null || _paymentCompleter!.isCompleted) {
      return;
    }
    _paymentCompleter!.complete(
      RazorpayPaymentResult(
        status: RazorpayPaymentStatus.externalWallet,
        walletName: response.walletName,
      ),
    );
  }

  void dispose() {
    _razorpay.clear();
  }
}
