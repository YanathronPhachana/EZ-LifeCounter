import 'package:flutter/material.dart';
import '../controllers/game_scope.dart';
import '../widgets/card_pattern_painter.dart';
import '../widgets/player_edit_dialog.dart';
import '../widgets/feedback_dialog.dart';
import '../widgets/quick_hp_dialog.dart';
import 'history_screen.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  void _showCustomHpDialog(BuildContext context) {
    final controller = GameScope.of(context);
    final accent = Theme.of(context).colorScheme.primary;

    QuickHpDialog.show(
      context,
      title: 'กำหนด HP เริ่มต้น',
      subtitle: 'ใช้สำหรับเริ่มเกมและการกด Reset เลือด',
      initialValue: controller.defaultStartingHp,
      minValue: 1,
      maxValue: 9999,
      resetValue: 10,
      accentColor: accent,
      confirmLabel: 'บันทึก',
      onConfirm: (val) {
        if (val > 0) {
          controller.setDefaultStartingHp(val);
        }
      },
    );
  }

  void _showPatchLogDialog(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dialogBg =
        theme.dialogTheme.backgroundColor ?? (isDark ? const Color(0xFF1A1E28) : Colors.white);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.amber, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Patch Log', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Version 3.0.0 (Major Release)',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('💎 ดีไซน์ UI/UX โฉมใหม่คลีนสบายตา พร้อมตั้งค่า Slate Gray เป็นธีมเริ่มต้น'),
              SizedBox(height: 4),
              Text('🧭 จัดเรียงเลย์เอาต์ 3–6 ผู้เล่นใหม่แบบนั่งล้อมครบทุกทิศ (บน–ซ้าย–ขวา–ล่าง) หันการ์ดตรงตามที่นั่งจริงรอบโต๊ะ'),
              SizedBox(height: 4),
              Text('🎛️ เพิ่ม Floating Center Hub ย่อแผงควบคุมกลางเป็นแคปซูลลอยตัวเมื่อเล่น 3–6 คน ให้การ์ดขยายเต็มหน้าจอ'),
              SizedBox(height: 4),
              Text('🪑 แสดงป้ายบอกตำแหน่งที่นั่งจริงในหน้า Setting (เช่น P1 • บน, P2 • ซ้าย) ลากสลับที่นั่งได้แม่นยำ'),
              SizedBox(height: 4),
              Text('🎨 ขยายคลังสีผู้เล่นเป็น 28 เฉดสี แยกหมวด พาสเทล (Pastel), เอิร์ธโทน (Earth Tone) และคลาสสิก'),
              SizedBox(height: 4),
              Text('✨ เพิ่มระบบลวดลายตกแต่งการ์ด 9 รูปแบบ (เส้นทแยง, รังผึ้ง, ตารางเพชร, คลื่นน้ำ, จุดดอท, รัศมีพลัง, วงเวทมนตร์, สายฟ้า/ไซเบอร์)'),
              SizedBox(height: 4),
              Text('🔥 เพิ่ม Combo Delta Badge แสดงผลรวมแต้มสะสมชั่วคราวบนการ์ด (เช่น -3, +2) เวลากดรัว ๆ'),
              SizedBox(height: 4),
              Text('👑 เพิ่ม Dice Winner Highlight ไฮไลต์กรอบสีทองและป้ายแต้มสูงสุดอัตโนมัติหลังทอยลูกเต๋า'),
              SizedBox(height: 4),
              Text('🔢 อัปเกรดหน้าต่างตั้งค่าแต้มเป็น Modern Quick HP Dialog พร้อมแป้นตัวเลขและปุ่มกดด่วน (-5, -1, +1, +5)'),
              SizedBox(height: 4),
              Text('⚡ รีดความเร็วระดับ 120Hz แยกการวาดการ์ดรายผู้เล่น (Scoped Rebuild & GPU RepaintBoundary) พร้อม Pre-cache รูปภาพลูกเต๋าล่วงหน้า'),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              Text(
                'Version 2.0.0',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
              ),
              SizedBox(height: 6),
              Text('🎲 ระบบสุ่มลูกเต๋า True Random (CSPRNG) รองรับ D6 และ D20'),
              Text('👥 ระบบจำนวนผู้เล่นอัตโนมัติ 2–6 คน เชื่อมต่อกับรายชื่อผู้เล่นโดยตรง'),
              Text('🛡️ ระบบ Double Tap เพื่อ Reset แต้ม ป้องกันการกดพลาดระหว่างแข่งขัน'),
              Text('📜 ระบบบันทึกประวัติการเล่น (History Log) และฟอร์มส่ง Feedback'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ปิด', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    FeedbackDialog.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = theme.cardTheme.color ?? theme.colorScheme.surface;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Setting',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        children: [
          // 1. SECTION: รายชื่อผู้เล่น
          _buildSectionHeader(
            context,
            icon: Icons.people_alt_outlined,
            title: 'รายชื่อผู้เล่น (${controller.players.length} คน)',
            subtitle: 'จำนวนผู้เล่นในเกมจะเปลี่ยนตามรายชื่อ (2–6 คน)',
            action: TextButton.icon(
              onPressed: controller.canAddPlayer
                  ? () {
                      final usedColors =
                          controller.players.map((p) => p.color.toARGB32()).toSet();
                      final nextSuggested = PlayerPalettes.all.firstWhere(
                        (c) => !usedColors.contains(c.toARGB32()),
                        orElse: () => PlayerPalettes.pastel.first,
                      );
                      PlayerEditDialog.show(
                        context,
                        defaultHp: controller.defaultStartingHp,
                        suggestedColor: nextSuggested,
                        onSave: (name, color, life, pattern) {
                          controller.addPlayer(
                            name,
                            color,
                            startingLife: life,
                            pattern: pattern,
                          );
                        },
                      );
                    }
                  : null,
              style: TextButton.styleFrom(
                backgroundColor: controller.canAddPlayer
                    ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.10)
                    : Colors.grey.withValues(alpha: 0.12),
                foregroundColor: controller.canAddPlayer
                    ? theme.colorScheme.primary
                    : Colors.grey,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              ),
              icon: const Text(
                'เพิ่มผู้เล่น',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              label: const Icon(Icons.add, size: 16),
            ),
          ),
          const SizedBox(height: 12),

          // Player list items (Clean Flat Cards - No border / No glow)
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.players.length,
            onReorderItem: (oldIndex, newIndex) {
              controller.reorderPlayerItem(oldIndex, newIndex);
            },
            itemBuilder: (context, index) {
              final player = controller.players[index];
              final slotNum = index + 1;
              final seatLabel = controller.getSeatPositionLabel(index);

              return Container(
                key: ValueKey(player.id),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    // Drag Handle
                    ReorderableDragStartListener(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          size: 22,
                          color: isDark ? Colors.grey[500] : Colors.grey[400],
                        ),
                      ),
                    ),

                    // Slot & Tabletop Seat Indicator
                    Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
                      decoration: BoxDecoration(
                        color: player.color.withValues(alpha: isDark ? 0.22 : 0.24),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        'P$slotNum • $seatLabel',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w900,
                          color: isDark
                              ? Color.lerp(player.color, Colors.white, 0.30)
                              : Color.lerp(player.color, const Color(0xFF0F172A), 0.35),
                        ),
                      ),
                    ),

                    // Player Name, HP & Pattern
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            player.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            player.pattern == CardPatterns.none
                                ? 'HP เริ่มต้น: ${player.startingLife}'
                                : 'HP เริ่มต้น: ${player.startingLife} • ${CardPatterns.labelOf(player.pattern)}',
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

                    // Clean flat color & pattern swatch (no border / no glow)
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: player.color,
                        shape: BoxShape.circle,
                      ),
                      child: player.pattern == CardPatterns.none
                          ? null
                          : ClipOval(
                              child: CustomPaint(
                                painter: CardPatternPainter(
                                  patternId: player.pattern,
                                  inkColor: ThemeData.estimateBrightnessForColor(player.color) ==
                                          Brightness.dark
                                      ? Colors.white.withValues(alpha: 0.35)
                                      : const Color(0xFF0F172A).withValues(alpha: 0.25),
                                  isPreview: true,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 4),

                    // Edit button
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: 'แก้ไขผู้เล่น',
                      onPressed: () {
                        PlayerEditDialog.show(
                          context,
                          player: player,
                          defaultHp: controller.defaultStartingHp,
                          onSave: (name, color, life, pattern) {
                            controller.updatePlayer(
                              player.id,
                              name,
                              color,
                              life,
                              pattern: pattern,
                            );
                          },
                        );
                      },
                    ),

                    // Delete button
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: controller.canDeletePlayer ? 'ลบผู้เล่น' : 'ต้องมีอย่างน้อย 2 คน',
                      color: controller.canDeletePlayer
                          ? Colors.redAccent
                          : Colors.grey.withValues(alpha: 0.35),
                      onPressed: controller.canDeletePlayer
                          ? () {
                              controller.deletePlayer(player.id);
                            }
                          : null,
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 18),

          // 2. SECTION: HP เริ่มต้น (Clean Flat Card)
          _buildSectionHeader(
            context,
            icon: Icons.favorite_outline,
            title: 'HP เริ่มต้น',
            subtitle: 'กำหนดค่า HP สำหรับเริ่มเกมและการ Reset เลือด',
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showCustomHpDialog(context),
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            Icons.dialpad_rounded,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'กำหนดค่า HP เอง',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : const Color(0xFF1E293B),
                                ),
                              ),
                              Text(
                                'แตะเพื่อเปิดแป้นกดด่วน',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? Colors.grey[400] : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Stepper [-] [ HP ] [+]
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, size: 26),
                      tooltip: 'ลด HP เริ่มต้น 1',
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      onPressed: controller.defaultStartingHp > 1
                          ? () => controller.setDefaultStartingHp(controller.defaultStartingHp - 1)
                          : null,
                    ),
                    GestureDetector(
                      onTap: () => _showCustomHpDialog(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${controller.defaultStartingHp}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, size: 26),
                      tooltip: 'เพิ่ม HP เริ่มต้น 1',
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(4),
                      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                      onPressed: () =>
                          controller.setDefaultStartingHp(controller.defaultStartingHp + 1),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 3. SECTION: ธีม (Theme - Clean Flat Buttons, No Glow / No Border)
          _buildSectionHeader(
            context,
            icon: Icons.palette_outlined,
            title: 'ธีม',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _ThemeOptionButton(
                title: 'Slate Gray',
                color: const Color(0xFF2E3644),
                textColor: Colors.white,
                isSelected: controller.themeMode == 'gray',
                onTap: () => controller.setThemeMode('gray'),
              ),
              const SizedBox(width: 10),
              _ThemeOptionButton(
                title: 'Dark',
                color: const Color(0xFF141720),
                textColor: Colors.white,
                isSelected: controller.themeMode == 'dark',
                onTap: () => controller.setThemeMode('dark'),
              ),
              const SizedBox(width: 10),
              _ThemeOptionButton(
                title: 'Light',
                color: Colors.white,
                textColor: const Color(0xFF0F172A),
                isSelected: controller.themeMode == 'light',
                onTap: () => controller.setThemeMode('light'),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // 4. SECTION: ประเภทลูกเต๋า (Clean Flat Segmented Control)
          _buildSectionHeader(
            context,
            icon: Icons.casino_outlined,
            title: 'ประเภทลูกเต๋า',
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.22)
                  : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DiceTypeSegment(
                    icon: Icons.casino_rounded,
                    label: 'ลูกเต๋า 6 หน้า (D6)',
                    isSelected: controller.diceType == 'd6',
                    selectedBg: cardBg,
                    onTap: () => controller.setDiceType('d6'),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _DiceTypeSegment(
                    icon: Icons.hexagon_outlined,
                    label: 'ลูกเต๋า 20 หน้า (D20)',
                    isSelected: controller.diceType == 'd20',
                    selectedBg: cardBg,
                    onTap: () => controller.setDiceType('d20'),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 5. GROUPED SECTION: ข้อมูลทั่วไปและการนำทาง (Clean Flat Card)
          Material(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            elevation: 0,
            child: Column(
              children: [
                // ประวัติการเล่น
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.purple.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.history_rounded, color: Colors.purpleAccent, size: 20),
                  ),
                  title: const Text(
                    'ประวัติการเล่น',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (ctx) => const HistoryScreen()),
                    );
                  },
                ),
                const Divider(indent: 56, height: 1),

                // Version
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.info_outline_rounded, color: Colors.blueAccent, size: 20),
                  ),
                  title: const Text(
                    'Version',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '3.0.0',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.grey[300] : Colors.grey[700],
                      ),
                    ),
                  ),
                ),
                const Divider(indent: 56, height: 1),

                // Patch Log
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.article_outlined, color: Colors.amber, size: 20),
                  ),
                  title: const Text(
                    'Patch Log',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                  onTap: () => _showPatchLogDialog(context),
                ),
                const Divider(indent: 56, height: 1),

                // Feedback
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.email_outlined, color: Colors.redAccent, size: 20),
                  ),
                  title: const Text(
                    'Feedback',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                  onTap: () => _showFeedbackDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? action,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(icon, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: 8),
              action,
            ],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: isDark ? Colors.grey[400] : Colors.grey[600]),
          ),
        ],
      ],
    );
  }
}

class _DiceTypeSegment extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final Color selectedBg;
  final VoidCallback onTap;

  const _DiceTypeSegment({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.selectedBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: isSelected ? accent : null),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeOptionButton extends StatelessWidget {
  final String title;
  final Color color;
  final Color textColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionButton({
    required this.title,
    required this.color,
    required this.textColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected) ...[
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 11),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: textColor,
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
