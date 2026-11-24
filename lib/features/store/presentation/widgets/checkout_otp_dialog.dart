import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color.dart';

class CheckoutOtpDialog extends StatefulWidget {
  final String? phoneHint;
  final ValueChanged<String> onVerify;
  final VoidCallback onResend;

  const CheckoutOtpDialog({
    super.key,
    this.phoneHint,
    required this.onVerify,
    required this.onResend,
  });

  @override
  State<CheckoutOtpDialog> createState() => _CheckoutOtpDialogState();
}

class _CheckoutOtpDialogState extends State<CheckoutOtpDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
    final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
    final textSec = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
    final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
    final hint = widget.phoneHint != null ? ' ending in ${widget.phoneHint}' : '';

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: math.max(
          MediaQuery.of(context).viewInsets.bottom,
          math.max(
            MediaQuery.viewPaddingOf(context).bottom,
            MediaQuery.paddingOf(context).bottom,
          ),
        ) + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColor.primaryPink.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 20,
                  color: AppColor.primaryPink,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Security Verification',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textPri,
                      ),
                    ),
                    Text(
                      'Authorize coin redemption',
                      style: TextStyle(fontSize: 12, color: textSec),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Enter the 6-digit OTP sent to your registered phone$hint.',
            style: TextStyle(fontSize: 12.5, color: textSec, height: 1.35),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              letterSpacing: 6,
              fontWeight: FontWeight.w500,
              color: textPri,
            ),
            decoration: InputDecoration(
              hintText: '• • • • • •',
              hintStyle: TextStyle(
                letterSpacing: 4,
                color: textSec.withValues(alpha: 0.5),
              ),
              counterText: '',
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColor.primaryPink, width: 1.5),
              ),
            ),
            onChanged: (val) {
              if (val.trim().length == 6) {
                widget.onVerify(val.trim());
              }
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton(
                onPressed: widget.onResend,
                child: const Text('Resend OTP', style: TextStyle(fontSize: 12.5)),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  if (_controller.text.trim().length == 6) {
                    widget.onVerify(_controller.text.trim());
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: const Text('Verify & Confirm', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
