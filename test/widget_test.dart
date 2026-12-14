import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:buddy_fight_lifecounter/controllers/game_controller.dart';
import 'package:buddy_fight_lifecounter/main.dart';
import 'package:buddy_fight_lifecounter/widgets/player_card.dart';

void main() {
  testWidgets('Buddy Fight Life Counter smoke test, double tap reset, and in-card dice roll', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BuddyFightLifeCounterApp());
    await tester.pumpAndSettle();

    // Verify initial life values (10)
    expect(find.text('10'), findsNWidgets(2));

    // Verify '-' and '+' icons exist on both cards
    expect(find.byIcon(Icons.remove), findsNWidgets(2));
    expect(find.byIcon(Icons.add), findsNWidgets(2));

    // Tap right half (increment key) of Player 2 card to increment life
    await tester.tap(find.byKey(const ValueKey('p2_increment')));
    await tester.pumpAndSettle();

    expect(find.text('11'), findsOneWidget);

    // Tap left half (decrement key) of Player 1 card
    await tester.tap(find.byKey(const ValueKey('p1_decrement')));
    await tester.pumpAndSettle();

    expect(find.text('9'), findsOneWidget);

    // Test in-card dice roll
    final diceBtn = find.byTooltip('สุ่มลูกเต๋า');
    await tester.tap(diceBtn);
    // Pump past transition
    await tester.pump(const Duration(milliseconds: 350));

    // While in dice mode, '-' and '+' are hidden
    expect(find.byIcon(Icons.remove), findsNothing);
    expect(find.byIcon(Icons.add), findsNothing);

    // Advance timer to complete dice rolling
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Tap card to dismiss dice mode
    await tester.tap(find.byKey(const ValueKey('dice_view')).first);
    await tester.pumpAndSettle();

    // Verify '-' and '+' icons reappear
    expect(find.byIcon(Icons.remove), findsNWidgets(2));
    expect(find.byIcon(Icons.add), findsNWidgets(2));

    // Double tap the Reset button (sync_rounded icon)
    final resetBtn = find.byIcon(Icons.sync_rounded);
    await tester.tap(resetBtn);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(resetBtn);
    await tester.pumpAndSettle();

    // Verify both are back to 10
    expect(find.text('10'), findsNWidgets(2));
    expect(find.text('11'), findsNothing);
    expect(find.text('9'), findsNothing);
  });

  testWidgets('Dynamic player count test via Add and Delete in SettingScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const BuddyFightLifeCounterApp());
    await tester.pumpAndSettle();

    // 1. Starts with 2 players
    expect(find.byIcon(Icons.remove), findsNWidgets(2));
    expect(find.byIcon(Icons.add), findsNWidgets(2));

    // Navigate to Settings
    final settingsBtn = find.byTooltip('การตั้งค่า');
    await tester.tap(settingsBtn);
    await tester.pumpAndSettle();

    // 2. Add 3rd player
    final addBtn = find.text('เพิ่มผู้เล่น');
    await tester.tap(addBtn);
    await tester.pumpAndSettle();

    // Save default in PlayerEditDialog
    final saveBtn = find.text('บันทึก');
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Back to Home
    final backBtn = find.byType(BackButton);
    await tester.tap(backBtn);
    await tester.pumpAndSettle();

    // Verify 3 cards exist (3 minus and 3 plus icons)
    expect(find.byIcon(Icons.remove), findsNWidgets(3));
    expect(find.byIcon(Icons.add), findsNWidgets(3));

    // 3. Add 4th player
    await tester.tap(find.byTooltip('การตั้งค่า'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('เพิ่มผู้เล่น'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('บันทึก'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Verify 4 cards exist
    expect(find.byIcon(Icons.remove), findsNWidgets(4));
    expect(find.byIcon(Icons.add), findsNWidgets(4));

    // 4. Delete 4th player
    await tester.tap(find.byTooltip('การตั้งค่า'));
    await tester.pumpAndSettle();
    final deleteButtons = find.byTooltip('ลบผู้เล่น');
    await tester.tap(deleteButtons.last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Verify back to 3 cards
    expect(find.byIcon(Icons.remove), findsNWidgets(3));
    expect(find.byIcon(Icons.add), findsNWidgets(3));
  });

  testWidgets('Combo Delta Badge, Dice Winner Highlight, and Quick HP Dialog test', (WidgetTester tester) async {
    await tester.pumpWidget(const BuddyFightLifeCounterApp());
    await tester.pumpAndSettle();

    // 1. Rapid taps show accumulated Combo Delta Badge (-3)
    final p1Dec = find.byKey(const ValueKey('p1_decrement'));
    await tester.tap(p1Dec);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(p1Dec);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(p1Dec);
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.text('7'), findsOneWidget);
    expect(find.text('-3'), findsOneWidget);

    // Let combo badge fade out cleanly
    await tester.pumpAndSettle();
    expect(find.text('-3'), findsNothing);

    // 2. Long press opens Modern Quick HP Dialog & applies +5 quick chip
    await tester.longPress(find.byKey(const ValueKey('p2_increment')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('quick_hp_display_value')), findsOneWidget);
    await tester.tap(find.text('+5'));
    await tester.pump();
    await tester.tap(find.text('ตกลง'));
    await tester.pumpAndSettle();

    expect(find.text('15'), findsOneWidget);

    // 3. Dice roll highlights winner or tie automatically once settled
    await tester.tap(find.byTooltip('สุ่มลูกเต๋า'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    final hasSoleWinner = find.text('แต้มสูงสุด!').evaluate().isNotEmpty;
    final hasTiedWinner = find.text('แต้มสูงสุดร่วม!').evaluate().isNotEmpty;
    expect(hasSoleWinner || hasTiedWinner, isTrue);
  });

  testWidgets('Surrounding tabletop layout (3 to 6 players) with Floating Center Hub test', (WidgetTester tester) async {
    await tester.pumpWidget(const BuddyFightLifeCounterApp());
    await tester.pumpAndSettle();

    // 2 players: uses docked bar, no floating hub
    expect(find.byKey(const ValueKey('floating_center_hub')), findsNothing);

    Future<void> addOnePlayer() async {
      await tester.tap(find.byTooltip('การตั้งค่า'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('เพิ่มผู้เล่น'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('บันทึก'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }

    // 3 players: Top (2), Left (1), Right (3) + Floating Hub
    await addOnePlayer();
    expect(find.byKey(const ValueKey('floating_center_hub')), findsOneWidget);
    var cards = tester.widgetList<PlayerCard>(find.byType(PlayerCard)).toList();
    expect(cards.map((c) => c.quarterTurns).toList(), [2, 1, 3]);

    // 4 players: Top (2), Left (1), Right (3), Bottom (0) + Floating Hub
    await addOnePlayer();
    expect(find.byKey(const ValueKey('floating_center_hub')), findsOneWidget);
    cards = tester.widgetList<PlayerCard>(find.byType(PlayerCard)).toList();
    expect(cards.map((c) => c.quarterTurns).toList(), [2, 1, 3, 0]);

    // 5 players: Top (2), Left x2 (1, 1), Right (3), Bottom (0) + Floating Hub
    await addOnePlayer();
    expect(find.byKey(const ValueKey('floating_center_hub')), findsOneWidget);
    cards = tester.widgetList<PlayerCard>(find.byType(PlayerCard)).toList();
    expect(cards.length, 5);
    expect(cards.map((c) => c.quarterTurns).toList(), [2, 1, 1, 3, 0]);

    // 6 players: Top (2), Left x2 (1, 1), Right x2 (3, 3), Bottom (0) + Floating Hub
    await addOnePlayer();
    expect(find.byKey(const ValueKey('floating_center_hub')), findsOneWidget);
    cards = tester.widgetList<PlayerCard>(find.byType(PlayerCard)).toList();
    expect(cards.length, 6);
    expect(cards.map((c) => c.quarterTurns).toList(), [2, 1, 1, 3, 3, 0]);
  });

  testWidgets('Pastel & Earth color palettes and decorative card pattern selection test', (WidgetTester tester) async {
    await tester.pumpWidget(const BuddyFightLifeCounterApp());
    await tester.pumpAndSettle();

    // Open Settings -> Edit Player 1
    await tester.tap(find.byTooltip('การตั้งค่า'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('แก้ไขผู้เล่น').first);
    await tester.pumpAndSettle();

    // Switch palette tab to Earth Tone and Pastel, then select Magic Circle pattern
    await tester.tap(find.text('เอิร์ธโทน'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('พาสเทล'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('วงเวทมนตร์'));
    await tester.tap(find.text('วงเวทมนตร์'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('บันทึก'));
    await tester.pumpAndSettle();

    // Verify pattern label shows in SettingScreen player row
    expect(find.textContaining('วงเวทมนตร์'), findsOneWidget);

    // Verify Version 3.0.0 badge and Patch Log dialog in SettingScreen
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('3.0.0'), findsOneWidget);
    await tester.tap(find.text('Patch Log'));
    await tester.pumpAndSettle();
    expect(find.text('Version 3.0.0 (Major Release)'), findsOneWidget);
    await tester.tap(find.text('ปิด'));
    await tester.pumpAndSettle();

    // Return to HomeScreen and verify pattern CustomPaint is rendered on Player 1 card
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('card_pattern_p1_magic_circle')), findsOneWidget);
  });

  test('Fine-grained GameController notifiers isolate per-player HP updates', () {
    final controller = GameController();
    expect(controller.themeMode, 'gray');
    int p1Notifies = 0;
    int p2Notifies = 0;
    int layoutNotifies = 0;
    int themeNotifies = 0;

    controller.lifeNotifierOf('p1').addListener(() => p1Notifies++);
    controller.lifeNotifierOf('p2').addListener(() => p2Notifies++);
    controller.layoutVersionNotifier.addListener(() => layoutNotifies++);
    controller.themeModeNotifier.addListener(() => themeNotifies++);

    // Changing P1 life notifies ONLY P1's lifeNotifier (0 P2, 0 layout, 0 theme)
    controller.changePlayerLife(controller.player1, 1);
    expect(p1Notifies, 1);
    expect(p2Notifies, 0);
    expect(layoutNotifies, 0);
    expect(themeNotifies, 0);

    controller.dispose();
  });
}
