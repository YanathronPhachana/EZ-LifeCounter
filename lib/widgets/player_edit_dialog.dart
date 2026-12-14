import 'package:flutter/material.dart';
import '../models/player.dart';
import 'card_pattern_painter.dart';

class PlayerEditDialog extends StatefulWidget {
  final Player? player;
  final int defaultHp;
  final Color? suggestedColor;
  final void Function(String name, Color color, int startingLife, String pattern) onSave;

  const PlayerEditDialog({
    super.key,
    this.player,
    this.defaultHp = 10,
    this.suggestedColor,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    Player? player,
    int defaultHp = 10,
    Color? suggestedColor,
    required void Function(String name, Color color, int startingLife, String pattern) onSave,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => PlayerEditDialog(
        player: player,
        defaultHp: defaultHp,
        suggestedColor: suggestedColor,
        onSave: onSave,
      ),
    );
  }

  @override
  State<PlayerEditDialog> createState() => _PlayerEditDialogState();
}

class _PlayerEditDialogState extends State<PlayerEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _lifeController;
  late Color _selectedColor;
  late String _selectedPattern;
  int _paletteTabIndex = 0; // 0: Pastel, 1: Earth, 2: Classic

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.player?.name ?? '');
    _lifeController = TextEditingController(
      text: (widget.player?.startingLife ?? widget.defaultHp).toString(),
    );
    _selectedColor =
        widget.player?.color ?? widget.suggestedColor ?? PlayerPalettes.pastel.first;
    _selectedPattern = widget.player?.pattern ?? CardPatterns.none;
    _paletteTabIndex = _detectPaletteTab(_selectedColor);
  }

  int _detectPaletteTab(Color color) {
    final target = color.toARGB32();
    if (PlayerPalettes.pastel.any((c) => c.toARGB32() == target)) return 0;
    if (PlayerPalettes.earth.any((c) => c.toARGB32() == target)) return 1;
    if (PlayerPalettes.classic.any((c) => c.toARGB32() == target)) return 2;
    return 0;
  }

  List<Color> get _activePalette {
    switch (_paletteTabIndex) {
      case 0:
        return PlayerPalettes.pastel;
      case 1:
        return PlayerPalettes.earth;
      default:
        return PlayerPalettes.classic;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lifeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.player != null;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dialogBg =
        theme.dialogTheme.backgroundColor ?? (isDark ? const Color(0xFF1A1E28) : Colors.white);
    final fieldFill = isDark ? Colors.white.withValues(alpha: 0.06) : const Color(0xFFF8FAFC);
    final subtleBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : const Color(0xFFE2E8F0);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      backgroundColor: dialogBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      title: Text(
        isEditing ? 'แก้ไขผู้เล่น' : 'เพิ่มผู้เล่นใหม่',
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name & Starting HP side-by-side for compact layout
              Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'ชื่อผู้เล่น',
                        hintText: 'กรอกชื่อผู้เล่น',
                        isDense: true,
                        filled: true,
                        fillColor: fieldFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: subtleBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: subtleBorder),
                        ),
                        prefixIcon: const Icon(Icons.person_outline, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: TextField(
                      controller: _lifeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'HP เริ่มต้น',
                        hintText: '${widget.defaultHp}',
                        isDense: true,
                        filled: true,
                        fillColor: fieldFill,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: subtleBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: subtleBorder),
                        ),
                        prefixIcon: const Icon(Icons.favorite_outline, size: 19),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Color Selector Header + Palette Category Tabs
              const Text(
                'เลือกโทนสีประจำตัว',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 8),

              // Palette Category Tabs (พาสเทล / เอิร์ธโทน / คลาสสิก)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.25)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: subtleBorder, width: 1),
                ),
                child: Row(
                  children: [
                    _buildPaletteTab('พาสเทล', 0, isDark),
                    const SizedBox(width: 4),
                    _buildPaletteTab('เอิร์ธโทน', 1, isDark),
                    const SizedBox(width: 4),
                    _buildPaletteTab('คลาสสิก', 2, isDark),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Color Swatches
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _activePalette.map((color) {
                  final isSelected = _selectedColor.toARGB32() == color.toARGB32();
                  final isDarkSwatch =
                      ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedColor = color),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? (isDark ? Colors.white : const Color(0xFF0F172A))
                              : Colors.black.withValues(alpha: 0.12),
                          width: isSelected ? 2.8 : 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: isSelected ? 0.55 : 0.22),
                            blurRadius: isSelected ? 10 : 4,
                            spreadRadius: isSelected ? 1.5 : 0,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: isSelected
                          ? Icon(
                              Icons.check_rounded,
                              color: isDarkSwatch ? Colors.white : const Color(0xFF0F172A),
                              size: 20,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Decorative Pattern Selector
              const Text(
                'ลวดลายตกแต่งการ์ด',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 10),

              // 3x3 Pattern Grid (No Viewport needed -> supports Dialog intrinsics & fast layout)
              Column(
                children: [
                  for (int row = 0; row < (CardPatterns.all.length / 3).ceil(); row++) ...[
                    if (row > 0) const SizedBox(height: 8),
                    Row(
                      children: [
                        for (int col = 0; col < 3; col++) ...[
                          if (col > 0) const SizedBox(width: 8),
                          Expanded(
                            child: (row * 3 + col < CardPatterns.all.length)
                                ? SizedBox(
                                    height: 48,
                                    child: _PatternOptionTile(
                                      option: CardPatterns.all[row * 3 + col],
                                      baseColor: _selectedColor,
                                      isSelected: _selectedPattern ==
                                          CardPatterns.all[row * 3 + col].id,
                                      onTap: () => setState(
                                        () => _selectedPattern =
                                            CardPatterns.all[row * 3 + col].id,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ยกเลิก'),
        ),
        ElevatedButton(
          onPressed: () {
            final entered = _nameController.text.trim();
            final name = entered.isEmpty
                ? (widget.player?.name ?? 'ผู้เล่นใหม่')
                : entered;
            final life = int.tryParse(_lifeController.text) ?? widget.defaultHp;

            widget.onSave(name, _selectedColor, life, _selectedPattern);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? Colors.white : const Color(0xFF2563EB),
            foregroundColor: isDark ? Colors.black87 : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text('บันทึก', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildPaletteTab(String label, int index, bool isDark) {
    final isSelected = _paletteTabIndex == index;
    final accent = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _paletteTabIndex = index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? const Color(0xFF2A3140) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? accent.withValues(alpha: 0.45) : Colors.transparent,
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected
                  ? (isDark ? Colors.white : const Color(0xFF0F172A))
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
        ),
      ),
    );
  }
}

class _PatternOptionTile extends StatelessWidget {
  final CardPatternOption option;
  final Color baseColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _PatternOptionTile({
    required this.option,
    required this.baseColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkCard = ThemeData.estimateBrightnessForColor(baseColor) == Brightness.dark;
    final textColor = isDarkCard ? Colors.white : const Color(0xFF0F172A);
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (isDarkTheme ? Colors.white : const Color(0xFF0F172A))
                : Colors.black.withValues(alpha: 0.14),
            width: isSelected ? 2.4 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: baseColor.withValues(alpha: 0.45),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (option.id != CardPatterns.none)
                CustomPaint(
                  painter: CardPatternPainter(
                    patternId: option.id,
                    inkColor: isDarkCard
                        ? Colors.white.withValues(alpha: 0.24)
                        : const Color(0xFF0F172A).withValues(alpha: 0.16),
                    isPreview: true,
                  ),
                ),
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: isDarkCard
                        ? Colors.black.withValues(alpha: 0.34)
                        : Colors.white.withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      option.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
