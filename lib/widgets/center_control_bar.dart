import 'package:flutter/material.dart';
import '../controllers/game_scope.dart';
import '../screens/setting_screen.dart';

class CenterControlBar extends StatelessWidget {
  final bool isFloating;
  final Axis direction;

  const CenterControlBar({
    super.key,
    this.isFloating = false,
    this.direction = Axis.horizontal,
  });

  const CenterControlBar.floating({
    super.key,
    this.direction = Axis.horizontal,
  }) : isFloating = true;

  @override
  Widget build(BuildContext context) {
    // Scoped read: 0 rebuilds during HP taps or dice rolling ticks
    final controller = GameScope.read(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);

    return RepaintBoundary(
      child: ValueListenableBuilder<bool>(
        valueListenable: controller.diceModeNotifier,
        builder: (context, diceActive, _) {
          final buttons = <Widget>[
            // 1. Dice Button (Direct In-Card Roll)
            _IconButtonCard(
              isFloating: isFloating,
              isActive: diceActive,
              onTap: controller.startDiceRoll,
              tooltip: 'สุ่มลูกเต๋า',
              child: _DiceIcon(
                size: isFloating ? 22 : 30,
                color: diceActive ? theme.colorScheme.primary : iconColor,
              ),
            ),
            SizedBox(
              width: direction == Axis.horizontal ? (isFloating ? 6 : 14) : 0,
              height: direction == Axis.vertical ? (isFloating ? 6 : 14) : 0,
            ),

            // 2. Reset Button (Double Tap to Reset)
            _IconButtonCard(
              isFloating: isFloating,
              onTap: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('แตะ 2 ครั้ง (Double Tap) เพื่อรีเซ็ตแต้มชีวิต'),
                    duration: Duration(milliseconds: 1200),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              onDoubleTap: () {
                controller.resetGame();
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'รีเซ็ตแต้มชีวิตเป็น ${controller.defaultStartingHp} เรียบร้อยแล้ว',
                    ),
                    duration: const Duration(milliseconds: 1600),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: Colors.green[700],
                  ),
                );
              },
              tooltip: 'แตะ 2 ครั้งเพื่อรีเซ็ต',
              child: Icon(
                Icons.sync_rounded,
                size: isFloating ? 24 : 34,
                color: iconColor,
              ),
            ),
            SizedBox(
              width: direction == Axis.horizontal ? (isFloating ? 6 : 14) : 0,
              height: direction == Axis.vertical ? (isFloating ? 6 : 14) : 0,
            ),

            // 3. Settings Button
            _IconButtonCard(
              isFloating: isFloating,
              onTap: () {
                controller.exitDiceMode();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (ctx) => const SettingScreen()),
                );
              },
              tooltip: 'การตั้งค่า',
              child: Icon(
                Icons.settings_rounded,
                size: isFloating ? 23 : 32,
                color: iconColor,
              ),
            ),
          ];

          if (isFloating) {
            final hubBg = isDark
                ? const Color(0xFF10131A).withValues(alpha: 0.92)
                : Colors.white.withValues(alpha: 0.95);

            return Container(
              key: const ValueKey('floating_center_hub'),
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: hubBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.20)
                      : const Color(0xFFCBD5E1),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.50 : 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Flex(
                direction: direction,
                mainAxisSize: MainAxisSize.min,
                children: buttons,
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: (theme.cardTheme.color ?? theme.colorScheme.surface)
                      .withValues(alpha: isDark ? 0.78 : 0.88),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.09)
                        : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : const Color(0xFF64748B))
                          .withValues(alpha: isDark ? 0.30 : 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: buttons,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _IconButtonCard extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback? onDoubleTap;
  final String? tooltip;
  final bool isFloating;
  final bool isActive;
  final Widget child;

  const _IconButtonCard({
    required this.onTap,
    this.onDoubleTap,
    this.tooltip,
    this.isFloating = false,
    this.isActive = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;

    final double btnW = isFloating ? 40 : 66;
    final double btnH = isFloating ? 40 : 56;
    final borderRadius = BorderRadius.circular(isFloating ? 999 : 18);

    final baseBg = isDark
        ? Colors.white.withValues(alpha: isActive ? 0.16 : (isFloating ? 0.08 : 0.06))
        : (isActive
            ? accent.withValues(alpha: 0.12)
            : (isFloating ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC)));

    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onDoubleTap: onDoubleTap,
          borderRadius: borderRadius,
          splashColor: accent.withValues(alpha: 0.20),
          highlightColor: accent.withValues(alpha: 0.10),
          child: Container(
            width: btnW,
            height: btnH,
            decoration: BoxDecoration(
              color: baseBg,
              borderRadius: borderRadius,
              border: Border.all(
                color: isActive
                    ? accent.withValues(alpha: 0.70)
                    : (isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : const Color(0xFFE2E8F0)),
                width: isActive ? 1.5 : 1.0,
              ),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _DiceIcon extends StatelessWidget {
  final Color color;
  final double size;

  const _DiceIcon({
    required this.color,
    this.size = 30,
  });

  @override
  Widget build(BuildContext context) {
    final dotSize = (size * 0.15).clamp(3.2, 5.0);
    final inset = (size * 0.12).clamp(2.6, 4.0);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: color, width: size < 25 ? 2.0 : 2.3),
        borderRadius: BorderRadius.circular(size * 0.26),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Positioned(
            top: inset,
            left: inset,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          Positioned(
            top: inset,
            right: inset,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          Positioned(
            bottom: inset,
            left: inset,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          Positioned(
            bottom: inset,
            right: inset,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}
