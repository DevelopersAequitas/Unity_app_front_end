// import 'package:flutter/material.dart';
// import '../../../../core/theme/app_color.dart';
// import '../../../../core/theme/app_typography.dart';

// class StoreTrustStrip extends StatelessWidget {
//   const StoreTrustStrip({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
//     final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
//     final textPri = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;
//     final iconColor = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;

//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       decoration: BoxDecoration(
//         color: cardBg,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: borderColor, width: 1),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: [
//           _badge(Icons.verified_outlined, 'Peer Verified', textPri, iconColor),
//           Container(width: 1, height: 18, color: borderColor),
//           _badge(Icons.local_shipping_outlined, 'Doorstep & Hub', textPri, iconColor),
//           Container(width: 1, height: 18, color: borderColor),
//           _badge(Icons.monetization_on_outlined, '100% Coins', textPri, iconColor),
//         ],
//       ),
//     );
//   }

//   Widget _badge(IconData icon, String label, Color textColor, Color iconColor) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(icon, size: 14, color: iconColor),
//         const SizedBox(width: 4),
//         Text(
//           label,
//           style: AppTypography.labelSmall.copyWith(
//             fontSize: 10.5,
//             fontWeight: FontWeight.w500,
//             color: textColor,
//           ),
//         ),
//       ],
//     );
//   }
// }
