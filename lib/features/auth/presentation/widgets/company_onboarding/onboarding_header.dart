import 'package:flutter/material.dart';

class OnboardingHeader extends StatelessWidget {
  final int? currentStep;
  final int? totalSteps;
  final VoidCallback? onBack;

  const OnboardingHeader({
    super.key,
    this.currentStep,
    this.totalSteps,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: onBack != null
          ? IconButton(
              icon: const Icon(Icons.arrow_back_rounded, size: 22),
              onPressed: onBack,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            )
          : const SizedBox(height: 40),
    );
  }
}

