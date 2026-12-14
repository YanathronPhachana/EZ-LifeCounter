import 'package:flutter/material.dart';

class QuickHpDialog extends StatefulWidget {
  final String title;
  final String? subtitle;
  final int initialValue;
  final int minValue;
  final int maxValue;
  final int? resetValue;
  final Color accentColor;
  final String confirmLabel;
  final ValueChanged<int> onConfirm;

  const QuickHpDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.initialValue,
    this.minValue = -999,
    this.maxValue = 9999,
    this.resetValue,
    this.accentColor = const Color(0xFF388AF6),
    this.confirmLabel = 'ตกลง',
    required this.onConfirm,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    required int initialValue,
    int minValue = -999,
    int maxValue = 9999,
    int? resetValue,
    Color accentColor = const Color(0xFF388AF6),
    String confirmLabel = 'ตกลง',
    required ValueChanged<int> onConfirm,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => QuickHpDialog(
        title: title,
        subtitle: subtitle,
        initialValue: initialValue,
        minValue: minValue,
        maxValue: maxValue,
        resetValue: resetValue,
        accentColor: accentColor,
        confirmLabel: confirmLabel,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<QuickHpDialog> createState() => _QuickHpDialogState();
}

class _QuickHpDialogState extends State<QuickHpDialog> {
  late int _value;
  bool _freshOpen = true;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue.clamp(widget.minValue, widget.maxValue);
  }

  void _applyDelta(int delta) {
    setState(() {
      _freshOpen = false;
      _value = (_value + delta).clamp(widget.minValue, widget.maxValue);
    });
  }

  void _onDigitTap(int digit) {
    setState(() {
      if (_freshOpen) {
        _freshOpen = false;
        _value = digit.clamp(widget.minValue, widget.maxValue);
        return;
      }
      final isNegative = _value < 0;
      final absVal = _value.abs();
      final nextAbs = absVal * 10 + digit;
      final signed = isNegative ? -nextAbs : nextAbs;
      if (signed >= widget.minValue && signed <= widget.maxValue) {
        _value = signed;
      }
    });
  }

  void _onBackspace() {
    setState(() {
      _freshOpen = false;
      final isNegative = _value < 0;
      final absVal = _value.abs() ~/ 10;
      final next = isNegative ? -absVal : absVal;
      _value = next.clamp(widget.minValue, widget.maxValue);
    });
  }

  void _onClear() {
    setState(() {
      _freshOpen = false;
      _value = (widget.resetValue ?? (widget.minValue > 0 ? widget.minValue : 0))
          .clamp(widget.minValue, widget.maxValue);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceBg = isDark ? const Color(0xFF1A1D24) : Colors.white;
    final keyBg = isDark ? const Color(0xFF252A34) : const Color(0xFFF1F5F9);
    final borderCol = isDark
        ? Colors.white.withValues(alpha: 0.09)
        : const Color(0xFFE2E8F0);
    final accent = widget.accentColor;
    final deltaFromInitial = _value - widget.initialValue;

    return Dialog(
      backgroundColor: surfaceBg,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: borderCol, width: 1.2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.favorite_rounded, color: accent, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (widget.subtitle != null)
                          Text(
                            widget.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.resetValue != null && _value != widget.resetValue)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _freshOpen = true;
                          _value = widget.resetValue!.clamp(widget.minValue, widget.maxValue);
                        });
                      },
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      ),
                      icon: const Icon(Icons.restart_alt_rounded, size: 16),
                      label: Text(
                        '${widget.resetValue}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Value Display Screen
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      accent.withValues(alpha: isDark ? 0.20 : 0.10),
                      accent.withValues(alpha: isDark ? 0.07 : 0.03),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.35),
                    width: 1.4,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'แต้มพลังชีวิต (HP)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        if (deltaFromInitial != 0) ...[
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: (deltaFromInitial > 0 ? Colors.green : Colors.redAccent)
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              deltaFromInitial > 0 ? '+$deltaFromInitial' : '$deltaFromInitial',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: deltaFromInitial > 0 ? Colors.greenAccent[400] : Colors.redAccent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$_value',
                          key: const ValueKey('quick_hp_display_value'),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            letterSpacing: -1,
                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Quick Step Chips (-5, -1, +1, +5)
              Row(
                children: [
                  _buildDeltaChip('-5', () => _applyDelta(-5), isDark, isNegative: true),
                  const SizedBox(width: 8),
                  _buildDeltaChip('-1', () => _applyDelta(-1), isDark, isNegative: true),
                  const SizedBox(width: 8),
                  _buildDeltaChip('+1', () => _applyDelta(1), isDark, isNegative: false),
                  const SizedBox(width: 8),
                  _buildDeltaChip('+5', () => _applyDelta(5), isDark, isNegative: false),
                ],
              ),
              const SizedBox(height: 12),

              // Compact Tactile Numpad (3x4)
              _buildKeyRow(['1', '2', '3'], keyBg, borderCol),
              const SizedBox(height: 8),
              _buildKeyRow(['4', '5', '6'], keyBg, borderCol),
              const SizedBox(height: 8),
              _buildKeyRow(['7', '8', '9'], keyBg, borderCol),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _NumpadKey(
                      label: 'C',
                      backgroundColor: keyBg,
                      borderColor: borderCol,
                      textColor: Colors.orangeAccent,
                      onTap: _onClear,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _NumpadKey(
                      label: '0',
                      backgroundColor: keyBg,
                      borderColor: borderCol,
                      onTap: () => _onDigitTap(0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _NumpadKey(
                      icon: Icons.backspace_outlined,
                      backgroundColor: keyBg,
                      borderColor: borderCol,
                      onTap: _onBackspace,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: BorderSide(color: borderCol, width: 1.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'ยกเลิก',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        widget.onConfirm(_value);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: ThemeData.estimateBrightnessForColor(accent) == Brightness.dark
                            ? Colors.white
                            : Colors.black87,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        widget.confirmLabel,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeltaChip(
    String label,
    VoidCallback onTap,
    bool isDark, {
    required bool isNegative,
  }) {
    final tint = isNegative ? const Color(0xFFEF4444) : const Color(0xFF10B981);
    return Expanded(
      child: Material(
        color: tint.withValues(alpha: isDark ? 0.16 : 0.11),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: tint.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: isDark
                    ? (isNegative ? const Color(0xFFFCA5A5) : const Color(0xFF6EE7B7))
                    : (isNegative ? const Color(0xFFDC2626) : const Color(0xFF059669)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<String> digits, Color keyBg, Color borderCol) {
    return Row(
      children: [
        for (int i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _NumpadKey(
              label: digits[i],
              backgroundColor: keyBg,
              borderColor: borderCol,
              onTap: () => _onDigitTap(int.parse(digits[i])),
            ),
          ),
        ],
      ],
    );
  }
}

class _NumpadKey extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color? textColor;
  final VoidCallback onTap;

  const _NumpadKey({
    this.label,
    this.icon,
    required this.backgroundColor,
    required this.borderColor,
    this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: borderColor, width: 1),
          ),
          alignment: Alignment.center,
          child: icon != null
              ? Icon(icon, size: 20, color: textColor)
              : Text(
                  label ?? '',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
        ),
      ),
    );
  }
}
