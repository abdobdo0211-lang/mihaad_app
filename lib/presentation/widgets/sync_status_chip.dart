import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_status.dart';
import '../../core/app_theme.dart';
import '../providers/app_providers.dart';

class SyncStatusChip extends ConsumerWidget {
  const SyncStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(networkStatusProvider).valueOrNull;
    final label = switch (status) {
      NetworkStatus.online => 'Online',
      NetworkStatus.offline => 'Offline',
      NetworkStatus.syncing => 'Syncing',
      null => 'Checking',
    };
    final color = switch (status) {
      NetworkStatus.online => AppColors.primary,
      NetworkStatus.offline => AppColors.rose,
      NetworkStatus.syncing => AppColors.gold,
      null => AppColors.textMuted,
    };
    return Chip(
      visualDensity: VisualDensity.compact,
      side: BorderSide(color: color.withValues(alpha: .25)),
      backgroundColor: color.withValues(alpha: .08),
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
    );
  }
}
