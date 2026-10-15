import 'package:flutter/material.dart';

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
    final hint = widget.phoneHint != null ? ' ending in ${widget.phoneHint}' : '';
    return AlertDialog(
      title: const Text('Security Verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Enter the 6-digit OTP sent to your registered phone$hint to authorize this coin redemption.',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              hintText: '• • • • • •',
              counterText: '',
              border: OutlineInputBorder(),
            ),
            onChanged: (val) {
              if (val.trim().length == 6) {
                widget.onVerify(val.trim());
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: widget.onResend,
          child: const Text('Resend OTP', style: TextStyle(fontSize: 12)),
        ),
        ElevatedButton(
          onPressed: () {
            if (_controller.text.trim().length == 6) {
              widget.onVerify(_controller.text.trim());
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Colors.white),
          child: const Text('Verify & Confirm', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
