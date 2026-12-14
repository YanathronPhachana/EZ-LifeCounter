import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/player.dart';
import 'card_pattern_painter.dart';
import 'quick_hp_dialog.dart';

class PlayerCard extends StatefulWidget {
  final Player player;
  final int life;
  final int defaultStartingHp;
  final int resetEpoch;
  final int quarterTurns;
  final bool isCompact;
  final bool isVerticalStrip;
  final double innerSafeInset;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final ValueChanged<int>? onDirectLifeSet;

  // Dice Mode
  final bool showDiceMode;
  final bool isDiceRolling;
  final int? diceValue;
  final String diceType;
  final bool isDiceWinner;
  final bool isDiceTie;
  final VoidCallback? onDismissDice;

  const PlayerCard({
    super.key,
    required this.player,
    required this.life,
    this.defaultStartingHp = 10,
    this.resetEpoch = 0,
    this.quarterTurns = 0,
    bool? isRotated,
    this.isCompact = false,
    this.isVerticalStrip = false,
    this.innerSafeInset = 0.0,
    required this.onIncrement,
    required this.onDecrement,
    this.onDirectLifeSet,
    this.showDiceMode = false,
    this.isDiceRolling = false,
    this.diceValue,
    this.diceType = 'd6',
    this.isDiceWinner = false,
    this.isDiceTie = false,
    this.onDismissDice,
  }) : _legacyIsRotated = isRotated;

  final bool? _legacyIsRotated;

  int get effectiveQuarterTurns =>
      _legacyIsRotated != null ? (_legacyIsRotated ? 2 : 0) : quarterTurns;

  @override
  State<PlayerCard> createState() => _PlayerCardState();
}

class _PlayerCardState extends State<PlayerCard> with SingleTickerProviderStateMixin {
  int _comboDelta = 0;
  late final AnimationController _comboController;
  late final Animation<double> _comboOpacity;
  late final Animation<double> _comboScale;

  @override
  void initState() {
    super.initState();
    _comboController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _comboOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 12,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 63,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 25,
      ),
    ]).animate(_comboController);

    _comboScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.82, end: 1.06).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 16,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.06, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 14,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.0),
        weight: 70,
      ),
    ]).animate(_comboController);

    _comboController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() {
          _comboDelta = 0;
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant PlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.player.id != widget.player.id ||
        oldWidget.resetEpoch != widget.resetEpoch ||
        widget.showDiceMode) {
      if (_comboDelta != 0 || _comboController.isAnimating) {
        _comboController.stop();
        _comboController.reset();
        _comboDelta = 0;
      }
      return;
    }

    if (widget.life != oldWidget.life) {
      final diff = widget.life - oldWidget.life;
      _comboDelta += diff;
      if (_comboDelta == 0) {
        _comboController.stop();
        _comboController.reset();
      } else {
        _comboController.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _comboController.dispose();
    super.dispose();
  }

  void _showSetLifeDialog(BuildContext context) {
    if (widget.showDiceMode || widget.onDirectLifeSet == null) return;
    QuickHpDialog.show(
      context,
      title: widget.player.name,
      subtitle: 'ปรับแต้มพลังชีวิตด่วน',
      initialValue: widget.life,
      minValue: -999,
      maxValue: 9999,
      resetValue: widget.defaultStartingHp,
      accentColor: widget.player.color,
      confirmLabel: 'ตกลง',
      onConfirm: (val) => widget.onDirectLifeSet!(val),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.player.color;
    final hsl = HSLColor.fromColor(baseColor);
    final topColor = hsl
        .withLightness((hsl.lightness + 0.06).clamp(0.0, 0.92))
        .withSaturation((hsl.saturation + 0.04).clamp(0.0, 1.0))
        .toColor();
    final bottomColor = hsl
        .withLightness((hsl.lightness - 0.11).clamp(0.06, 1.0))
        .toColor();

    final isDarkCard = ThemeData.estimateBrightnessForColor(baseColor) == Brightness.dark;
    final textColor = isDarkCard ? Colors.white : const Color(0xFF0F172A);

    final decKey = widget.player.id == 'p1'
        ? const ValueKey('p1_decrement')
        : (widget.player.id == 'p2'
            ? const ValueKey('p2_decrement')
            : ValueKey('${widget.player.id}_decrement'));
    final incKey = widget.player.id == 'p1'
        ? const ValueKey('p1_increment')
        : (widget.player.id == 'p2'
            ? const ValueKey('p2_increment')
            : ValueKey('${widget.player.id}_increment'));

    final radiusVal = widget.isVerticalStrip ? 18.0 : (widget.isCompact ? 22.0 : 28.0);
    final borderRadius = BorderRadius.circular(radiusVal);

    final highlightWinner =
        widget.showDiceMode && !widget.isDiceRolling && widget.isDiceWinner;

    Widget cardContent = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0.0, 0.48, 1.0],
          colors: [
            topColor,
            baseColor,
            bottomColor,
          ],
        ),
        borderRadius: borderRadius,
        border: Border.all(
          color: highlightWinner
              ? const Color(0xFFFFE082)
              : Colors.white.withValues(alpha: isDarkCard ? 0.26 : 0.45),
          width: highlightWinner ? 2.8 : 1.5,
        ),
        boxShadow: [
          if (highlightWinner)
            BoxShadow(
              color: const Color(0xFFFFCA28).withValues(alpha: 0.55),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          BoxShadow(
            color: baseColor.withValues(alpha: 0.36),
            blurRadius: widget.isVerticalStrip ? 8 : (widget.isCompact ? 12 : 18),
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Decorative Background Pattern Layer
            if (widget.player.pattern != CardPatterns.none)
              IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: ValueKey('card_pattern_${widget.player.id}_${widget.player.pattern}'),
                    painter: CardPatternPainter(
                      patternId: widget.player.pattern,
                      inkColor: isDarkCard
                          ? Colors.white.withValues(alpha: 0.13)
                          : const Color(0xFF0F172A).withValues(alpha: 0.09),
                    ),
                  ),
                ),
              ),

            // Subtle Top-Left Specular Glass Highlight
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.42, 1.0],
                    colors: [
                      Colors.white.withValues(alpha: isDarkCard ? 0.16 : 0.28),
                      Colors.white.withValues(alpha: 0.02),
                      Colors.black.withValues(alpha: 0.08),
                    ],
                  ),
                ),
              ),
            ),

            // Active View (Dice or HP)
            widget.showDiceMode
                ? _buildDiceView(context, textColor, isDarkCard)
                : _buildNormalHpView(context, textColor, isDarkCard, decKey, incKey),
          ],
        ),
      ),
    );

    if (widget.effectiveQuarterTurns != 0) {
      return RotatedBox(
        quarterTurns: widget.effectiveQuarterTurns,
        child: cardContent,
      );
    }

    return cardContent;
  }

  // 1. Normal View: [-] [ HP ] [+] + Glass Name Pill + Combo Delta Badge
  Widget _buildNormalHpView(
    BuildContext context,
    Color textColor,
    bool isDarkCard,
    Key decKey,
    Key incKey,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardW = constraints.maxWidth;
        final cardH = constraints.maxHeight;
        final shortest = math.min(cardW, cardH);

        final double iconSize;
        final double maxFontSize;
        final double paddingHoriz;

        if (widget.isVerticalStrip) {
          iconSize = math.min(cardW * 0.20, cardH * 0.22).clamp(15.0, 22.0);
          maxFontSize = math.min(cardW * 0.40, cardH * 0.46).clamp(24.0, 42.0);
          paddingHoriz = (cardW * 0.05).clamp(4.0, 10.0);
        } else if (widget.isCompact) {
          iconSize = math.min(cardW * 0.14, shortest * 0.20).clamp(18.0, 28.0);
          maxFontSize = math.min(cardW * 0.28, cardH * 0.48).clamp(30.0, 62.0);
          paddingHoriz = (cardW * 0.06).clamp(8.0, 18.0);
        } else {
          iconSize = math.min(cardW * 0.11, shortest * 0.22).clamp(26.0, 44.0);
          maxFontSize = math.min(cardW * 0.26, cardH * 0.50).clamp(44.0, 96.0);
          paddingHoriz = (cardW * 0.07).clamp(14.0, 28.0);
        }

        final btnDiameter = iconSize + (widget.isVerticalStrip ? 8.0 : 12.0);
        final baseTop = widget.isVerticalStrip ? 6.0 : (widget.isCompact ? 7.0 : 11.0);
        final double safeTop = (baseTop + widget.innerSafeInset)
            .clamp(baseTop, math.max(baseTop, cardH * 0.22))
            .toDouble();

        return Stack(
          key: const ValueKey('normal_hp_view'),
          children: [
            // Frosted Glass Player Name Badge Header
            if (widget.player.name.isNotEmpty)
              Positioned(
                top: safeTop,
                left: 10,
                right: 10,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.isCompact || widget.isVerticalStrip ? 9 : 14,
                        vertical: widget.isCompact || widget.isVerticalStrip ? 2.5 : 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: isDarkCard
                            ? Colors.black.withValues(alpha: 0.22)
                            : Colors.white.withValues(alpha: 0.42),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: isDarkCard ? 0.22 : 0.55),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        widget.player.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: widget.isVerticalStrip ? 9.5 : (widget.isCompact ? 11.5 : 13.5),
                          fontWeight: FontWeight.w800,
                          color: textColor.withValues(alpha: 0.95),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Visual Layer: [-] [ HP ] [+]
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: paddingHoriz),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Minus Sign with Frosted Glass Circle
                      _buildGlassActionOrb(
                        icon: Icons.remove,
                        iconSize: iconSize,
                        diameter: btnDiameter,
                        textColor: textColor,
                        isDarkCard: isDarkCard,
                      ),

                      // Center Life Number with FittedBox & smooth transition
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 85),
                              transitionBuilder: (child, animation) {
                                return ScaleTransition(
                                  scale: Tween<double>(begin: 0.94, end: 1.0)
                                      .chain(CurveTween(curve: Curves.easeOutCubic))
                                      .animate(animation),
                                  child: FadeTransition(opacity: animation, child: child),
                                );
                              },
                              child: Text(
                                '${widget.life}',
                                key: ValueKey<int>(widget.life),
                                style: TextStyle(
                                  fontSize: maxFontSize,
                                  fontWeight: FontWeight.w900,
                                  color: textColor,
                                  height: 1.0,
                                  letterSpacing: -1.5,
                                  shadows: isDarkCard
                                      ? [
                                          Shadow(
                                            color: Colors.black.withValues(alpha: 0.22),
                                            blurRadius: 10,
                                            offset: const Offset(0, 3),
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Plus Sign with Frosted Glass Circle
                      _buildGlassActionOrb(
                        icon: Icons.add,
                        iconSize: iconSize,
                        diameter: btnDiameter,
                        textColor: textColor,
                        isDarkCard: isDarkCard,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Combo Delta Badge (e.g., -3, +2) when tapping rapidly
            if (_comboDelta != 0)
              Positioned(
                bottom: widget.isVerticalStrip ? 6 : (widget.isCompact ? 8 : 13),
                left: 8,
                right: 8,
                child: IgnorePointer(
                  child: Center(
                    child: FadeTransition(
                      opacity: _comboOpacity,
                      child: ScaleTransition(
                        scale: _comboScale,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            key: ValueKey('combo_badge_${widget.player.id}'),
                            padding: EdgeInsets.symmetric(
                              horizontal: widget.isVerticalStrip ? 8 : 12,
                              vertical: widget.isVerticalStrip ? 2 : 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDarkCard
                                  ? Colors.black.withValues(alpha: 0.42)
                                  : const Color(0xFF0F172A).withValues(alpha: 0.80),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: (_comboDelta > 0
                                        ? const Color(0xFF69F0AE)
                                        : const Color(0xFFFF8A80))
                                    .withValues(alpha: 0.65),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              _comboDelta > 0 ? '+$_comboDelta' : '$_comboDelta',
                              style: TextStyle(
                                fontSize: widget.isVerticalStrip
                                    ? 10.5
                                    : (widget.isCompact ? 12.5 : 15),
                                fontWeight: FontWeight.w900,
                                color: _comboDelta > 0
                                    ? const Color(0xFF69F0AE)
                                    : const Color(0xFFFFCDD2),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Interactive Touch Zones: 50% Left (Decrease) and 50% Right (Increase)
            Positioned.fill(
              child: Row(
                children: [
                  // Left 50% Half -> Decrement (-)
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: decKey,
                        splashColor: Colors.white.withValues(alpha: 0.14),
                        highlightColor: Colors.black.withValues(alpha: 0.08),
                        onTap: widget.onDecrement,
                        onLongPress: () => _showSetLifeDialog(context),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),

                  // Right 50% Half -> Increment (+)
                  Expanded(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: incKey,
                        splashColor: Colors.white.withValues(alpha: 0.14),
                        highlightColor: Colors.black.withValues(alpha: 0.08),
                        onTap: widget.onIncrement,
                        onLongPress: () => _showSetLifeDialog(context),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGlassActionOrb({
    required IconData icon,
    required double iconSize,
    required double diameter,
    required Color textColor,
    required bool isDarkCard,
  }) {
    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDarkCard
            ? Colors.white.withValues(alpha: 0.13)
            : Colors.black.withValues(alpha: 0.08),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: isDarkCard ? 0.22 : 0.40),
          width: 1,
        ),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: textColor.withValues(alpha: 0.96),
      ),
    );
  }

  // 2. Dice View: Assets + Automatic Winner Crown/Glow Highlight
  Widget _buildDiceView(BuildContext context, Color textColor, bool isDarkCard) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isD20 = widget.diceType == 'd20';
        final val = widget.diceValue ?? 1;
        final cardW = constraints.maxWidth;
        final cardH = constraints.maxHeight;
        final isWinner = !widget.isDiceRolling && widget.isDiceWinner;
        final isSettledNonWinner = !widget.isDiceRolling && !widget.isDiceWinner;

        final double imageSize;
        if (widget.isVerticalStrip) {
          imageSize = (cardW * 0.50).clamp(36.0, 52.0);
        } else if (widget.isCompact) {
          imageSize = (cardW * 0.42).clamp(46.0, 72.0);
        } else {
          imageSize = (cardH * 0.42).clamp(72.0, isD20 ? 132.0 : 122.0);
        }

        Widget diceGraphic;
        if (isD20) {
          final d20Val = val.clamp(1, 20);
          diceGraphic = SizedBox(
            width: imageSize,
            height: imageSize,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/images/d20.png',
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                  filterQuality: FilterQuality.medium,
                ),
                Positioned.fill(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: widget.isVerticalStrip ? 2 : (widget.isCompact ? 4 : 8),
                      ),
                      child: Text(
                        '$d20Val',
                        style: TextStyle(
                          fontSize: (imageSize * 0.26).clamp(12.0, 32.0),
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        } else {
          final d6Val = val.clamp(1, 6);
          diceGraphic = Image.asset(
            'assets/images/dice$d6Val.png',
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
          );
        }

        return Material(
          key: const ValueKey('dice_view'),
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.isDiceRolling ? null : widget.onDismissDice,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (isWinner)
                  IgnorePointer(
                    child: DecoratedBox(
                      decoration: RadialGradient(
                        center: Alignment.center,
                        radius: 0.72,
                        colors: [
                          const Color(0xFFFFEE58).withValues(alpha: 0.28),
                          Colors.transparent,
                        ],
                      ).let((g) => BoxDecoration(gradient: g)),
                    ),
                  ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 120),
                        opacity: isSettledNonWinner ? 0.80 : 1.0,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Winner Badge
                            if (isWinner) ...[
                              Container(
                                key: ValueKey('dice_winner_${widget.player.id}'),
                                padding: EdgeInsets.symmetric(
                                  horizontal: widget.isVerticalStrip ? 8 : 12,
                                  vertical: widget.isVerticalStrip ? 2.5 : 4,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.isDiceTie
                                          ? Icons.bolt_rounded
                                          : Icons.emoji_events_rounded,
                                      size: widget.isVerticalStrip ? 12 : 15,
                                      color: const Color(0xFF1E293B),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.isDiceTie ? 'แต้มสูงสุดร่วม!' : 'แต้มสูงสุด!',
                                      style: TextStyle(
                                        fontSize: widget.isVerticalStrip
                                            ? 9.5
                                            : (widget.isCompact ? 11 : 12.5),
                                        fontWeight: FontWeight.w900,
                                        color: const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: widget.isVerticalStrip ? 4 : 8),
                            ],

                            // Animated Dice Graphic with glow backing
                            Container(
                              padding: EdgeInsets.all(widget.isVerticalStrip ? 4 : 8),
                              decoration: BoxDecoration(
                                color: widget.isDiceRolling
                                    ? Colors.white.withValues(alpha: 0.18)
                                    : (isWinner
                                        ? Colors.white.withValues(alpha: 0.22)
                                        : Colors.transparent),
                                shape: BoxShape.circle,
                              ),
                              child: AnimatedScale(
                                scale: widget.isDiceRolling
                                    ? 1.07
                                    : (isWinner ? 1.05 : 1.0),
                                duration: const Duration(milliseconds: 90),
                                child: diceGraphic,
                              ),
                            ),

                            SizedBox(height: widget.isVerticalStrip ? 4 : (widget.isCompact ? 6 : 10)),

                            // Status Subtitle
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.24),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                widget.isDiceRolling ? 'กำลังสุ่ม...' : 'แตะเพื่อปิด',
                                style: TextStyle(
                                  fontSize: widget.isVerticalStrip ? 9 : (widget.isCompact ? 11 : 12.5),
                                  fontWeight: FontWeight.w700,
                                  color: textColor.withValues(alpha: 0.95),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

extension _LetExt<T> on T {
  R let<R>(R Function(T it) block) => block(this);
}
