// import 'package:flutter/material.dart';
// import 'package:secondary_sales/core/theme/app_colors.dart';
// import 'package:secondary_sales/core/utils/ui_spacing.dart';
//
// class CountBadgeWidget extends StatelessWidget {
//   final int count;
//   final Color color;
//
//   const CountBadgeWidget({
//     super.key,
//     required this.count,
//     this.color = AppColors.danger,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       constraints: BoxConstraints(
//         minWidth: UISpace.space5,
//         minHeight: UISpace.space5,
//       ),
//       padding: const EdgeInsets.symmetric(
//         horizontal: 6,
//       ),
//       alignment: Alignment.center,
//       decoration: BoxDecoration(
//         color: color,
//         shape: BoxShape.circle,
//       ),
//       child: Text(
//         '$count',
//         style: const TextStyle(
//           color: Colors.white,
//           fontSize: 11,
//           fontWeight: FontWeight.w700,
//         ),
//       ),
//     );
//   }
// }
