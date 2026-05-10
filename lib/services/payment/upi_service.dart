import 'package:upi_india/upi_india.dart';

enum UpiTransactionState { success, pending, failure, cancelled, unknown }

class UpiTransactionResult {
  UpiTransactionResult({
    required this.state,
    this.transactionId,
    this.referenceId,
    this.responseCode,
    this.status,
    this.approvalRefNo,
  });

  final UpiTransactionState state;
  final String? transactionId;
  final String? referenceId;
  final String? responseCode;
  final String? status;
  final String? approvalRefNo;
}

class UpiService {
  UpiService({UpiIndia? upiIndia}) : _upiIndia = upiIndia ?? UpiIndia();

  final UpiIndia _upiIndia;

  Future<List<UpiApp>> getInstalledApps() async {
    return _upiIndia.getAllUpiApps(mandatoryTransactionId: false);
  }

  Future<UpiTransactionResult> initiateTransaction({
    required UpiApp app,
    required String receiverUpiId,
    required String receiverName,
    required String transactionRefId,
    required String transactionNote,
    required double amount,
  }) async {
    final response = await _upiIndia.startTransaction(
      app: app,
      receiverUpiId: receiverUpiId,
      receiverName: receiverName,
      transactionRefId: transactionRefId,
      transactionNote: transactionNote,
      amount: amount,
    );

    final status = response.status?.toUpperCase().trim();
    final state = switch (status) {
      'SUCCESS' => UpiTransactionState.success,
      'SUBMITTED' => UpiTransactionState.pending,
      'PENDING' => UpiTransactionState.pending,
      'FAILURE' => UpiTransactionState.failure,
      'CANCELLED' => UpiTransactionState.cancelled,
      _ => UpiTransactionState.unknown,
    };

    return UpiTransactionResult(
      state: state,
      transactionId: response.transactionId,
      referenceId: response.transactionRefId,
      responseCode: response.responseCode,
      status: response.status,
      approvalRefNo: response.approvalRefNo,
    );
  }

  bool verifyTransaction(UpiTransactionResult result) {
    return result.state == UpiTransactionState.success &&
        (result.transactionId?.isNotEmpty ?? false);
  }
}
