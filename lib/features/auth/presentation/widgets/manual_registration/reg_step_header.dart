import 'package:flutter/material.dart';

class RegStepHeader extends StatelessWidget {
  final int? currentStep;
  final int? totalSteps;
  final VoidCallback onBack;

  const RegStepHeader({
    super.key,
    this.currentStep,
    this.totalSteps,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, size: 22),
        onPressed: onBack,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }
}

