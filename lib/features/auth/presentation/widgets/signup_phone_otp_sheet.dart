import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_snack_bar.dart';

/// Verifies the phone number entered on the signup form with a WhatsApp OTP
/// before the account is created. Pops with the backend's
/// `phone_verification_token` on success, or `null` if the user cancels.
class SignupPhoneOtpSheet extends StatefulWidget {
  final String countryCode;
  final String phoneDigits;

  const SignupPhoneOtpSheet({
    super.key,
    required this.countryCode,
    required this.phoneDigits,
  });

  static Future<String?> show(
    BuildContext context, {
    required String countryCode,
    required String phoneDigits,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => SignupPhoneOtpSheet(
        countryCode: countryCode,
        phoneDigits: phoneDigits,
      ),
    );
  }

  @override
  State<SignupPhoneOtpSheet> createState() => _SignupPhoneOtpSheetState();
}

class _SignupPhoneOtpSheetState extends State<SignupPhoneOtpSheet> {
  final _otpController = TextEditingController();
  final _otpFocus = FocusNode();
  final Dio _dio = DioClient().dio;

  bool _isSending = true;
  bool _isVerifying = false;
  String? _error;
  int _resendSeconds = 0;
  Timer? _timer;

  String get _display => '${widget.countryCode} ${widget.phoneDigits}';

  String get _e164 =>
      '+${widget.countryCode.replaceAll(RegExp(r'\D'), '')}${widget.phoneDigits}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _sendOtp());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _resendSeconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        t.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  String _messageFrom(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> _sendOtp({bool isResend = false}) async {
    setState(() {
      _isSending = true;
      _error = null;
      if (isResend) _otpController.clear();
    });
    try {
      await _dio.post(
        ApiEndpoints.registerPhoneRequestOtp,
        data: {
          'phone': _e164,
          'mobile': _e164,
          'country_code': widget.countryCode,
          'channel': 'whatsapp',
        },
      );
      if (!mounted) return;
      setState(() => _isSending = false);
      _startCooldown();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _otpFocus.requestFocus();
      });
      AppSnackBar.showSuccess(context, 'WhatsApp OTP sent to $_display');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _error = _messageFrom(e);
      });
    }
  }

  Future<void> _verify() async {
    if (_isVerifying) return;
    final otp = _otpController.text.trim();
    if (otp.length < 4) {
      setState(() => _error = 'Please enter the OTP sent on WhatsApp');
      return;
    }
    setState(() {
      _isVerifying = true;
      _error = null;
    });
    try {
      final res = await _dio.post(
        ApiEndpoints.registerPhoneVerifyOtp,
        data: {
          'phone': _e164,
          'mobile': _e164,
          'country_code': widget.countryCode,
          'otp': otp,
        },
      );
      final data = res.data;
      String? token;
      if (data is Map) {
        final inner = data['data'];
        token = (data['phone_verification_token'] ??
                data['verification_token'] ??
                (inner is Map
                    ? (inner['phone_verification_token'] ??
                        inner['verification_token'] ??
                        inner['token'])
                    : null))
            ?.toString();
      }
      if (!mounted) return;
      // Fall back to the OTP itself if the backend verifies on register.
      Navigator.of(context).pop(
        (token != null && token.isNotEmpty) ? token : 'otp:$otp',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _error = _messageFrom(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSecondary =
        isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final borderColor = isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0);
    final busy = _isSending || _isVerifying;

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(
        bottom: MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          22,
          16,
          22,
          22 + MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColor.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.chat_rounded,
                    color: Color(0xFF1EA855),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verify your number',
                        style: AppTypography.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _isSending
                            ? 'Sending WhatsApp OTP to $_display…'
                            : 'Enter the 6-digit code sent to $_display on WhatsApp',
                        style: AppTypography.bodySmall.copyWith(
                          color: textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _otpController,
              focusNode: _otpFocus,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              enabled: !busy,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) {
                if (_error != null) setState(() => _error = null);
                if (v.length == 6) _verify();
              },
              onFieldSubmitted: (_) => _verify(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 8,
                color: textPrimary,
              ),
              decoration: InputDecoration(
                hintText: '••••••',
                counterText: '',
                filled: true,
                fillColor:
                    isDark ? AppColor.darkBackground : const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColor.primaryBlue,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _isVerifying
                      ? null
                      : () => Navigator.of(context).pop(null),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Change number',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColor.primaryBlue,
                    ),
                  ),
                ),
                if (_resendSeconds > 0)
                  Text(
                    'Resend OTP in ${_resendSeconds}s',
                    style: TextStyle(fontSize: 12, color: textSecondary),
                  )
                else
                  TextButton(
                    onPressed:
                        busy ? null : () => _sendOtp(isResend: true),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Resend OTP',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColor.primaryBlue,
                      ),
                    ),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColor.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: busy ? null : _verify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Verify & Create Account',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
