import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// Same shapes as the real dashboard, so nothing jumps when data arrives.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your dashboard',
      liveRegion: true,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(WmSpace.screen),
        children: const [
          Row(
            children: [
              WmSkeleton(width: WmSize.avatar, height: WmSize.avatar, radius: WmRadius.pill),
              SizedBox(width: WmSpace.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WmSkeleton(width: 96, height: 12),
                  SizedBox(height: WmSpace.sm),
                  WmSkeleton(width: 64, height: 16),
                ],
              ),
            ],
          ),
          SizedBox(height: WmSpace.xl),
          WmSkeleton(height: 132),
          SizedBox(height: WmSpace.lg),
          WmSkeleton(height: 56),
          SizedBox(height: WmSpace.xl),
          WmSkeleton(width: 100, height: 18),
          SizedBox(height: WmSpace.md),
          WmSkeleton(height: 68),
          SizedBox(height: WmSpace.xl),
          WmSkeleton(width: 130, height: 18),
          SizedBox(height: WmSpace.md),
          _RowSkeleton(),
          _RowSkeleton(),
          _RowSkeleton(),
        ],
      ),
    );
  }
}

class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: WmSpace.md),
      child: Row(
        children: [
          WmSkeleton(width: WmSize.avatar, height: WmSize.avatar, radius: WmRadius.pill),
          SizedBox(width: WmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WmSkeleton(width: 120, height: 14),
                SizedBox(height: WmSpace.sm),
                WmSkeleton(width: 80, height: 10),
              ],
            ),
          ),
          WmSkeleton(width: 72, height: 14),
        ],
      ),
    );
  }
}
