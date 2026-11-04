// import 'package:flutter/material.dart';
// import 'package:unity_app/core/theme/app_color.dart';
// import 'package:unity_app/core/theme/app_typography.dart';

// class BuildCircleHeroCard extends StatelessWidget {
//   final int minRequired;

//   const BuildCircleHeroCard({super.key, required this.minRequired});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: AppColor.brandGradient,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColor.primaryPink.withValues(alpha: 0.25),
//             blurRadius: 14,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.all(18),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               // Container(
//               //   padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
//               //   decoration: BoxDecoration(
//               //     color: AppColor.white.withValues(alpha: 0.22),
//               //     borderRadius: BorderRadius.circular(20),
//               //   ),
//               // child: Row(
//               //   mainAxisSize: MainAxisSize.min,
//               //   children: [
//               //     const Icon(
//               //       Icons.auto_awesome,
//               //       color: AppColor.white,
//               //       size: 13,
//               //     ),
//               //     const SizedBox(width: 5),
//               //     Text(
//               //       'FOUNDING LEADER',
//               //       style: AppTypography.labelSmall.copyWith(
//               //         color: AppColor.white,
//               //         fontWeight: FontWeight.w700,
//               //         letterSpacing: 0.8,
//               //         fontSize: 10,
//               //       ),
//               //     ),
//               //   ],
//               // ),
//               // ),
//               const Spacer(),
//               // Container(
//               //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//               //   decoration: BoxDecoration(
//               //     color: AppColor.white.withValues(alpha: 0.18),
//               //     borderRadius: BorderRadius.circular(12),
//               //   ),
//               // child: Text(
//               //   'Min $minRequired Peers',
//               //   style: AppTypography.labelSmall.copyWith(
//               //     color: AppColor.white,
//               //     fontWeight: FontWeight.w600,
//               //   ),
//               // ),
//               // ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Text(
//             'Lead & Build Your Own Circle',
//             style: AppTypography.titleMedium.copyWith(
//               color: AppColor.white,
//               fontWeight: FontWeight.w700,
//               fontSize: 18,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             'Create Circle',
//             style: AppTypography.bodySmall.copyWith(
//               color: AppColor.white.withValues(alpha: 0.92),
//               fontSize: 12,
//               height: 1.4,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
