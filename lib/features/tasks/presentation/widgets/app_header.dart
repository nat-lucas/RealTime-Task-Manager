import 'package:flutter/material.dart';
import '../../../../core/theme/cosmic_theme.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    required this.isSyncEnabled,
    required this.roomCode,
    required this.isSyncing,
    required this.onTogglePanel,
    required this.onManualSync,
    super.key,
  });

  final bool isSyncEnabled;
  final String roomCode;
  final bool isSyncing;
  final VoidCallback onTogglePanel;
  final VoidCallback onManualSync;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Orbit Plan',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: CosmicColors.textHigh,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  children: [
                    _PulsingDot(active: isSyncEnabled),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isSyncEnabled
                            ? 'Room: $roomCode'
                            : 'Local Secured Mode',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isSyncEnabled
                              ? CosmicColors.tealPrimary
                              : CosmicColors.textMed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            _IconBox(
              onTap: onTogglePanel,
              tooltip: 'Sync Room Settings',
              child: Icon(
                isSyncEnabled ? Icons.cloud_done : Icons.cloud_queue,
                color: isSyncEnabled
                    ? CosmicColors.tealPrimary
                    : CosmicColors.textMed,
              ),
            ),
            const SizedBox(width: 8),
            _IconBox(
              onTap: (isSyncEnabled && !isSyncing) ? onManualSync : null,
              tooltip: 'Sync Now',
              child: isSyncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: CosmicColors.tealPrimary,
                      ),
                    )
                  : Icon(
                      Icons.sync,
                      color: isSyncEnabled
                          ? CosmicColors.tealPrimary
                          : CosmicColors.textMed.withValues(alpha: 0.5),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.child,
    required this.onTap,
    required this.tooltip,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CosmicColors.darkSurface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CosmicColors.cardBorder),
      ),
      child: IconButton(onPressed: onTap, tooltip: tooltip, icon: child),
    );
  }
}

/// A small dot that gently pulses while a room is connected.
class _PulsingDot extends StatefulWidget {
  const _PulsingDot({required this.active});

  final bool active;

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.active
        ? CosmicColors.tealPrimary
        : CosmicColors.textMed;
    return FadeTransition(
      opacity: widget.active
          ? Tween<double>(begin: 0.4, end: 1).animate(_controller)
          : const AlwaysStoppedAnimation<double>(1),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
