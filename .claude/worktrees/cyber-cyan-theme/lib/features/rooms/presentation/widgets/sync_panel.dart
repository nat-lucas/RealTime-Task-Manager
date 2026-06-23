import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/semantic_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/room_member.dart';
import '../controllers/room_controller.dart';
import 'activity_feed.dart';

/// The sync/rooms bottom sheet: create, join, or manage the active room.
class SyncPanel extends StatelessWidget {
  const SyncPanel({super.key});

  /// Opens the panel via Get's bottom sheet.
  static Future<void> show() => Get.bottomSheet<void>(
    const SyncPanel(),
    isScrollControlled: true,
    ignoreSafeArea: false,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = Get.find<RoomController>();
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg + viewInsets,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.syncTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Obx(() {
                  if (!controller.isAvailable) {
                    return _Unavailable();
                  }
                  return controller.activeRoom.value == null
                      ? _LocalView(controller: controller)
                      : _ActiveRoomView(controller: controller);
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Text(
      l10n.syncUnavailable,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
    );
  }
}

class _LocalView extends StatefulWidget {
  const _LocalView({required this.controller});

  final RoomController controller;

  @override
  State<_LocalView> createState() => _LocalViewState();
}

class _LocalViewState extends State<_LocalView> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.syncLocalExplainer,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xl),
        TextField(
          controller: _name,
          decoration: InputDecoration(
            labelText: l10n.roomNameLabel,
            hintText: l10n.roomNameHint,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Obx(
          () => FilledButton(
            onPressed: widget.controller.isBusy.value
                ? null
                : () async {
                    if (_name.text.trim().isEmpty) return;
                    final ok = await widget.controller.createRoom(
                      _name.text.trim(),
                    );
                    if (ok) Get.back<void>();
                  },
            child: Text(l10n.roomCreate),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Divider(color: palette.hairline),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.roomCodeLabel,
            hintText: l10n.roomCodeHint,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Obx(
          () => OutlinedButton(
            onPressed: widget.controller.isBusy.value
                ? null
                : () async {
                    if (_code.text.trim().isEmpty) return;
                    final ok = await widget.controller.joinRoom(
                      _code.text.trim(),
                    );
                    if (ok) Get.back<void>();
                  },
            child: Text(l10n.roomJoin),
          ),
        ),
      ],
    );
  }
}

class _ActiveRoomView extends StatelessWidget {
  const _ActiveRoomView({required this.controller});

  final RoomController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final room = controller.activeRoom.value!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(room.name, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Text(
              room.id,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: palette.textSecondary,
                letterSpacing: 1.5,
              ),
            ),
            IconButton(
              tooltip: l10n.roomCopyCode,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: room.id));
                Get.snackbar('', l10n.roomCodeCopied);
              },
              icon: Icon(Icons.copy, size: 18, color: palette.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.roomMembers, style: theme.textTheme.labelMedium),
        const SizedBox(height: AppSpacing.sm),
        Obx(
          () => Column(
            children: [
              for (final member in controller.members)
                _MemberRow(member: member),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.roomActivity, style: theme.textTheme.labelMedium),
        Obx(() => ActivityFeed(events: controller.activity.toList())),
        const SizedBox(height: AppSpacing.xl),
        Obx(
          () => OutlinedButton(
            onPressed: controller.isBusy.value
                ? null
                : () async {
                    await controller.leaveRoom();
                    Get.back<void>();
                  },
            child: Text(l10n.roomLeave),
          ),
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member});

  final RoomMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final name = member.displayName.isEmpty ? member.uid : member.displayName;
    final initials = name.isEmpty ? '—' : name.substring(0, 1).toUpperCase();
    final role = member.role == MemberRole.owner
        ? l10n.roleOwner
        : l10n.roleMember;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: palette.background,
            child: Text(
              initials,
              style: theme.textTheme.labelSmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(name, style: theme.textTheme.bodyMedium)),
          Text(
            role,
            style: theme.textTheme.labelMedium?.copyWith(
              color: palette.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
