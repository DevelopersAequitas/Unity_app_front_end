import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

typedef RazorpaySuccessCallback = void Function(
  PaymentSuccessResponse response,
);
typedef RazorpayErrorCallback = void Function(
  PaymentFailureResponse response,
);
typedef RazorpayWalletCallback = void Function(
  ExternalWalletResponse response,
);

class RazorpayService {
  RazorpayService._();
  static final RazorpayService instance = RazorpayService._();

  Razorpay? _razorpay;

  RazorpaySuccessCallback? _onSuccess;
  RazorpayErrorCallback? _onError;
  RazorpayWalletCallback? _onWallet;

  void init() {
    _razorpay ??= Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint('[RazorpayService] Payment Success: ${response.paymentId}');
    _onSuccess?.call(response);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint('[RazorpayService] Payment Error: ${response.code} - ${response.message}');
    _onError?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('[RazorpayService] External Wallet: ${response.walletName}');
    _onWallet?.call(response);
  }

  void openCheckout({
    required String key,
    required num amount,
    required String name,
    required String description,
    required String orderId,
    String? prefillName,
    String? prefillEmail,
    String? prefillContact,
    Map<String, dynamic>? notes,
    required RazorpaySuccessCallback onSuccess,
    required RazorpayErrorCallback onError,
    RazorpayWalletCallback? onWallet,
  }) {
    init();
    _onSuccess = onSuccess;
    _onError = onError;
    _onWallet = onWallet;

    final options = <String, dynamic>{
      'key': key,
      'amount': amount,
      'name': name,
      'description': description,
      'order_id': orderId,
      'timeout': 300,
      'prefill': {
        'contact': ?prefillContact,
        'email': ?prefillEmail,
        'name': ?prefillName,
      },
      'notes': ?notes,
    };

    try {
      _razorpay!.open(options);
    } catch (e) {
      debugPrint('[RazorpayService] Open checkout error: $e');
      onError(
        PaymentFailureResponse(
          0,
          'Failed to open Razorpay checkout: $e',
          null,
        ),
      );
    }
  }

  void clear() {
    _razorpay?.clear();
    _razorpay = null;
  }
}
