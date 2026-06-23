import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../rooms/presentation/controllers/room_controller.dart';

/// A sober one-line sync status: "Local only" or "Synced · {code}".
class SyncStatusLine extends StatelessWidget {
  const SyncStatusLine({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final room = Get.find<RoomController>();
    return Obx(() {
      final active = room.activeRoom.value;
      final label = active == null
          ? l10n.syncLocalOnly
          : l10n.syncSyncedRoom(active.id);
      return Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: palette.textTertiary,
        ),
      );
    });
  }
}
