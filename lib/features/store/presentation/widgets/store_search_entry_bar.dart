// import 'package:flutter/material.dart';
// import '../../../../core/theme/app_color.dart';
// import '../../../../core/theme/app_typography.dart';

// class StoreSearchEntryBar extends StatelessWidget {
//   final VoidCallback onTap;

//   const StoreSearchEntryBar({super.key, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final cardBg = isDark ? AppColor.darkSurface : AppColor.lightSurface;
//     final borderColor = isDark ? AppColor.darkBorder : AppColor.lightBorder;
//     final textSecondary = isDark ? AppColor.darkTextSecondary : AppColor.lightTextSecondary;
//     final textPrimary = isDark ? AppColor.darkTextPrimary : AppColor.lightTextPrimary;

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Container(
//           height: 44,
//           padding: const EdgeInsets.symmetric(horizontal: 12),
//           decoration: BoxDecoration(
//             color: cardBg,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: borderColor, width: 1),
//           ),
//           child: Row(
//             children: [
//               Icon(Icons.search_rounded, size: 20, color: textSecondary),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   'Search products, stationery, merch...',
//                   style: AppTypography.bodySmall.copyWith(color: textSecondary),
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                 decoration: BoxDecoration(
//                   color: isDark ? AppColor.darkSurfaceSubtle : AppColor.lightSurfaceSubtle,
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Text(
//                   'BROWSE',
//                   style: AppTypography.labelSmall.copyWith(
//                     fontSize: 9.5,
//                     fontWeight: FontWeight.w500,
//                     color: textPrimary,
//                     letterSpacing: 0.4,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
