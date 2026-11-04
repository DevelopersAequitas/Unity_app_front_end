import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unity_app/core/theme/app_color.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_bloc.dart';
import 'package:unity_app/features/circles/presentation/bloc/build_circle/build_circle_event.dart';

class CircleRequestDetailCancelButton extends StatelessWidget {
  final String requestId;

  const CircleRequestDetailCancelButton({super.key, required this.requestId});

  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Circle Request?'),
        content: const Text(
          'Are you sure you want to cancel this circle proposal? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep Proposal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.error,
              foregroundColor: AppColor.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<BuildCircleBloc>().add(
                    BuildCircleCancelRequested(requestId),
                  );
            },
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColor.error,
        side: const BorderSide(color: AppColor.error),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: const Icon(Icons.cancel_outlined, size: 18),
      label: const Text('Cancel Circle Proposal'),
      onPressed: () => _confirmCancel(context),
    );
  }
}

