import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/app_theme.dart';

class MihaadSkeleton extends StatelessWidget {
  const MihaadSkeleton({super.key, this.height = 92});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.line,
      highlightColor: Colors.white,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
      ),
    );
  }
}
