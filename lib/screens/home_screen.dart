import 'package:flutter/material.dart';
import '../controllers/game_controller.dart';
import '../controllers/game_scope.dart';
import '../models/player.dart';
import '../widgets/player_card.dart';
import '../widgets/center_control_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _gridGap = 7.0;
  static const List<String> _diceAssetPaths = [
    'assets/images/dice1.png',
    'assets/images/dice2.png',
    'assets/images/dice3.png',
    'assets/images/dice4.png',
    'assets/images/dice5.png',
    'assets/images/dice6.png',
    'assets/images/d20.png',
  ];

  bool _assetsPrecached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_assetsPrecached) {
      _assetsPrecached = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final path in _diceAssetPaths) {
          precacheImage(AssetImage(path), context, onError: (_, _) {});
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = GameScope.read(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          // Only rebuild grid structure when player list / layout version changes
          child: ValueListenableBuilder<int>(
            valueListenable: controller.layoutVersionNotifier,
            builder: (context, _, _) {
              final active = controller.activePlayers;
              final count = active.length;
              return count <= 2
                  ? _buildTwoPlayerDuelLayout(controller, active)
                  : _buildSurroundingTabletopLayout(controller, active);
            },
          ),
        ),
      ),
    );
  }

  /// 2 Players: Top (180°) + Center Control Bar + Bottom (0°)
  Widget _buildTwoPlayerDuelLayout(GameController controller, List<Player> active) {
    return Column(
      children: [
        Expanded(
          child: _PlayerCardSlot(
            key: ValueKey('slot_${active[0].id}'),
            controller: controller,
            player: active[0],
            quarterTurns: 2,
            isCompact: false,
          ),
        ),
        const CenterControlBar(),
        Expanded(
          child: _PlayerCardSlot(
            key: ValueKey('slot_${active[1].id}'),
            controller: controller,
            player: active[1],
            quarterTurns: 0,
            isCompact: false,
          ),
        ),
      ],
    );
  }

  /// 3–6 Players: All-Sides Tabletop Layout (บน–ซ้าย–ขวา–ล่าง) + Floating Center Hub
  Widget _buildSurroundingTabletopLayout(GameController controller, List<Player> active) {
    final count = active.length;

    if (count == 3) {
      const topFlex = 42;
      const bottomFlex = 58;
      const hubHeight = 52.0;

      return LayoutBuilder(
        builder: (context, constraints) {
          final availableH = constraints.maxHeight - _gridGap;
          final seamY = availableH * (topFlex / (topFlex + bottomFlex)) + (_gridGap / 2);

          return Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    flex: topFlex,
                    child: _PlayerCardSlot(
                      key: ValueKey('slot_${active[0].id}'),
                      controller: controller,
                      player: active[0],
                      quarterTurns: 2,
                      isCompact: true,
                      innerSafeInset: 24,
                    ),
                  ),
                  const SizedBox(height: _gridGap),
                  Expanded(
                    flex: bottomFlex,
                    child: Row(
                      children: [
                        Expanded(
                          child: _PlayerCardSlot(
                            key: ValueKey('slot_${active[1].id}'),
                            controller: controller,
                            player: active[1],
                            quarterTurns: 1,
                            isCompact: true,
                          ),
                        ),
                        const SizedBox(width: _gridGap),
                        Expanded(
                          child: _PlayerCardSlot(
                            key: ValueKey('slot_${active[2].id}'),
                            controller: controller,
                            player: active[2],
                            quarterTurns: 3,
                            isCompact: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Positioned(
                top: (seamY - hubHeight / 2).clamp(0.0, constraints.maxHeight - hubHeight),
                left: 0,
                right: 0,
                child: const Center(
                  child: CenterControlBar.floating(direction: Axis.horizontal),
                ),
              ),
            ],
          );
        },
      );
    }

    if (count == 4) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              Expanded(
                flex: 28,
                child: _PlayerCardSlot(
                  key: ValueKey('slot_${active[0].id}'),
                  controller: controller,
                  player: active[0],
                  quarterTurns: 2,
                  isCompact: true,
                ),
              ),
              const SizedBox(height: _gridGap),
              Expanded(
                flex: 44,
                child: Row(
                  children: [
                    Expanded(
                      child: _PlayerCardSlot(
                        key: ValueKey('slot_${active[1].id}'),
                        controller: controller,
                        player: active[1],
                        quarterTurns: 1,
                        isCompact: true,
                        innerSafeInset: 24,
                      ),
                    ),
                    const SizedBox(width: _gridGap),
                    Expanded(
                      child: _PlayerCardSlot(
                        key: ValueKey('slot_${active[2].id}'),
                        controller: controller,
                        player: active[2],
                        quarterTurns: 3,
                        isCompact: true,
                        innerSafeInset: 24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: _gridGap),
              Expanded(
                flex: 28,
                child: _PlayerCardSlot(
                  key: ValueKey('slot_${active[3].id}'),
                  controller: controller,
                  player: active[3],
                  quarterTurns: 0,
                  isCompact: true,
                ),
              ),
            ],
          ),
          const CenterControlBar.floating(direction: Axis.vertical),
        ],
      );
    }

    if (count == 5) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              Expanded(
                flex: 26,
                child: _PlayerCardSlot(
                  key: ValueKey('slot_${active[0].id}'),
                  controller: controller,
                  player: active[0],
                  quarterTurns: 2,
                  isCompact: true,
                ),
              ),
              const SizedBox(height: _gridGap),
              Expanded(
                flex: 48,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: _PlayerCardSlot(
                              key: ValueKey('slot_${active[1].id}'),
                              controller: controller,
                              player: active[1],
                              quarterTurns: 1,
                              isCompact: true,
                            ),
                          ),
                          const SizedBox(height: _gridGap),
                          Expanded(
                            child: _PlayerCardSlot(
                              key: ValueKey('slot_${active[3].id}'),
                              controller: controller,
                              player: active[3],
                              quarterTurns: 1,
                              isCompact: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: _gridGap),
                    Expanded(
                      child: _PlayerCardSlot(
                        key: ValueKey('slot_${active[2].id}'),
                        controller: controller,
                        player: active[2],
                        quarterTurns: 3,
                        isCompact: true,
                        innerSafeInset: 24,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: _gridGap),
              Expanded(
                flex: 26,
                child: _PlayerCardSlot(
                  key: ValueKey('slot_${active[4].id}'),
                  controller: controller,
                  player: active[4],
                  quarterTurns: 0,
                  isCompact: true,
                ),
              ),
            ],
          ),
          const CenterControlBar.floating(direction: Axis.vertical),
        ],
      );
    }

    // 6 Players
    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          children: [
            Expanded(
              flex: 25,
              child: _PlayerCardSlot(
                key: ValueKey('slot_${active[0].id}'),
                controller: controller,
                player: active[0],
                quarterTurns: 2,
                isCompact: true,
              ),
            ),
            const SizedBox(height: _gridGap),
            Expanded(
              flex: 50,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: _PlayerCardSlot(
                            key: ValueKey('slot_${active[1].id}'),
                            controller: controller,
                            player: active[1],
                            quarterTurns: 1,
                            isCompact: true,
                          ),
                        ),
                        const SizedBox(height: _gridGap),
                        Expanded(
                          child: _PlayerCardSlot(
                            key: ValueKey('slot_${active[3].id}'),
                            controller: controller,
                            player: active[3],
                            quarterTurns: 1,
                            isCompact: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: _gridGap),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: _PlayerCardSlot(
                            key: ValueKey('slot_${active[2].id}'),
                            controller: controller,
                            player: active[2],
                            quarterTurns: 3,
                            isCompact: true,
                          ),
                        ),
                        const SizedBox(height: _gridGap),
                        Expanded(
                          child: _PlayerCardSlot(
                            key: ValueKey('slot_${active[4].id}'),
                            controller: controller,
                            player: active[4],
                            quarterTurns: 3,
                            isCompact: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: _gridGap),
            Expanded(
              flex: 25,
              child: _PlayerCardSlot(
                key: ValueKey('slot_${active[5].id}'),
                controller: controller,
                player: active[5],
                quarterTurns: 0,
                isCompact: true,
              ),
            ),
          ],
        ),
        const CenterControlBar.floating(direction: Axis.vertical),
      ],
    );
  }
}

/// Isolated GPU layer & scoped listener for a single PlayerCard:
/// Tapping + / - on Player 1 NEVER rebuilds or repaints Players 2..6.
class _PlayerCardSlot extends StatefulWidget {
  final GameController controller;
  final Player player;
  final int quarterTurns;
  final bool isCompact;
  final double innerSafeInset;

  const _PlayerCardSlot({
    super.key,
    required this.controller,
    required this.player,
    required this.quarterTurns,
    required this.isCompact,
    this.innerSafeInset = 0.0,
  });

  @override
  State<_PlayerCardSlot> createState() => _PlayerCardSlotState();
}

class _PlayerCardSlotState extends State<_PlayerCardSlot> {
  late Listenable _mergedListenable;

  @override
  void initState() {
    super.initState();
    _bindListenable();
  }

  @override
  void didUpdateWidget(covariant _PlayerCardSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.player.id != widget.player.id ||
        oldWidget.controller != widget.controller) {
      _bindListenable();
    }
  }

  void _bindListenable() {
    _mergedListenable = Listenable.merge([
      widget.controller.lifeNotifierOf(widget.player.id),
      widget.controller.diceTickNotifier,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = widget.player;

    return RepaintBoundary(
      child: ListenableBuilder(
        listenable: _mergedListenable,
        builder: (context, _) {
          return PlayerCard(
            player: p,
            life: c.getPlayerLife(p),
            defaultStartingHp: c.defaultStartingHp,
            resetEpoch: c.resetEpoch,
            quarterTurns: widget.quarterTurns,
            isCompact: widget.isCompact,
            innerSafeInset: widget.innerSafeInset,
            onIncrement: () => c.changePlayerLife(p, 1),
            onDecrement: () => c.changePlayerLife(p, -1),
            onDirectLifeSet: (val) => c.setPlayerLife(p, val),
            showDiceMode: c.showDiceMode,
            isDiceRolling: c.isDiceRolling,
            diceValue: c.getPlayerDiceValue(p),
            diceType: c.diceType,
            isDiceWinner: c.isDiceWinner(p),
            isDiceTie: c.isDiceTie,
            onDismissDice: c.exitDiceMode,
          );
        },
      ),
    );
  }
}
