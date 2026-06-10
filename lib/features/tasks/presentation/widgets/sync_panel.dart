import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/cosmic_theme.dart';
import '../../data/models/sync_config.dart';

/// Collapsible cloud-sync settings card.
///
/// Renders a join form in local mode and an active-room summary otherwise.
class SyncPanel extends StatefulWidget {
  /// Creates the sync panel.
  const SyncPanel({
    required this.config,
    required this.isSyncing,
    required this.onJoin,
    required this.onGenerate,
    required this.onDisconnect,
    super.key,
  });

  /// Current sync configuration.
  final SyncConfig config;

  /// Whether a foreground sync is running (disables the Join button).
  final bool isSyncing;

  /// Called with a typed room code to join.
  final ValueChanged<String> onJoin;

  /// Called to generate and join a new random room.
  final VoidCallback onGenerate;

  /// Called to leave the active room.
  final VoidCallback onDisconnect;

  @override
  State<SyncPanel> createState() => _SyncPanelState();
}

class _SyncPanelState extends State<SyncPanel> {
  final TextEditingController _roomInput = TextEditingController();

  @override
  void dispose() {
    _roomInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: CosmicColors.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CosmicColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '⚡ Cloud Real-time Synchronization',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: CosmicColors.tealPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Synchronize planning instantly across all emulators, browsers, '
              'or devices typing the same Code.',
              style: TextStyle(
                fontSize: 12,
                height: 1.33,
                color: CosmicColors.textMed,
              ),
            ),
            const SizedBox(height: 14),
            if (!widget.config.isSyncEnabled)
              _ConnectView(
                controller: _roomInput,
                isSyncing: widget.isSyncing,
                onJoin: widget.onJoin,
                onGenerate: widget.onGenerate,
              )
            else
              _ConnectedView(
                config: widget.config,
                onDisconnect: widget.onDisconnect,
              ),
          ],
        ),
      ),
    );
  }
}

class _ConnectView extends StatelessWidget {
  const _ConnectView({
    required this.controller,
    required this.isSyncing,
    required this.onJoin,
    required this.onGenerate,
  });

  final TextEditingController controller;
  final bool isSyncing;
  final ValueChanged<String> onJoin;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('room_input_field'),
                controller: controller,
                maxLength: 12,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: CosmicColors.textHigh),
                onSubmitted: onJoin,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: 'e.g. ALPHA-ROOM',
                  hintStyle: TextStyle(
                    color: CosmicColors.textMed.withValues(alpha: 0.5),
                  ),
                  filled: true,
                  fillColor: CosmicColors.deepMidnight,
                  border: _border(CosmicColors.cardBorder),
                  enabledBorder: _border(CosmicColors.cardBorder),
                  focusedBorder: _border(CosmicColors.tealPrimary),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                key: const Key('join_button'),
                onPressed: isSyncing ? null : () => onJoin(controller.text),
                style: ElevatedButton.styleFrom(
                  backgroundColor: CosmicColors.tealPrimary,
                  foregroundColor: CosmicColors.deepMidnight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Join',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onGenerate,
            icon: const Icon(Icons.share, size: 16),
            label: const Text(
              'Generate New Shared Room Code',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: CosmicColors.tealPrimary,
              side: const BorderSide(color: CosmicColors.tealDark),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
}

class _ConnectedView extends StatelessWidget {
  const _ConnectedView({required this.config, required this.onDisconnect});

  final SyncConfig config;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final timeStr = config.lastSyncTime > 0
        ? DateFormat(
            'hh:mm:ss a',
          ).format(DateTime.fromMillisecondsSinceEpoch(config.lastSyncTime))
        : 'never';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Active Room Code',
                    style: TextStyle(fontSize: 11, color: CosmicColors.textMed),
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          config.roomCode,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: CosmicColors.textHigh,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _CopyButton(roomCode: config.roomCode),
                    ],
                  ),
                ],
              ),
            ),
            OutlinedButton(
              key: const Key('disconnect_button'),
              onPressed: onDisconnect,
              style: OutlinedButton.styleFrom(
                foregroundColor: CosmicColors.critCrimson,
                side: BorderSide(
                  color: CosmicColors.critCrimson.withValues(alpha: 0.6),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Leave Room',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '✓ Live Polling: Connected. Auto-refreshing. Last sync: $timeStr',
          style: TextStyle(
            fontSize: 11,
            color: CosmicColors.tealPrimary.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _CopyButton extends StatelessWidget {
  const _CopyButton({required this.roomCode});

  final String roomCode;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 24,
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 16,
        tooltip: 'Copy code',
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: roomCode));
          Get.snackbar(
            'Copied',
            'Room code copied to clipboard!',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: CosmicColors.darkSurface,
            colorText: CosmicColors.textHigh,
            duration: const Duration(seconds: 2),
          );
        },
        icon: const Icon(Icons.content_copy, color: CosmicColors.tealPrimary),
      ),
    );
  }
}
