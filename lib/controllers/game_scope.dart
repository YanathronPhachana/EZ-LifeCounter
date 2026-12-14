import 'package:flutter/material.dart';
import 'game_controller.dart';

class GameScope extends InheritedNotifier<GameController> {
  const GameScope({
    super.key,
    required GameController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Subscribes [context] to all [GameController] changes.
  static GameController of(BuildContext context) {
    final GameScope? scope = context.dependOnInheritedWidgetOfExactType<GameScope>();
    assert(scope != null, 'No GameScope found in context');
    return scope!.notifier!;
  }

  /// Reads [GameController] without subscribing [context] to global rebuilds.
  /// Use with fine-grained ValueNotifiers on hot paths (e.g. HomeScreen, PlayerCard).
  static GameController read(BuildContext context) {
    final GameScope? scope = context.getInheritedWidgetOfExactType<GameScope>();
    assert(scope != null, 'No GameScope found in context');
    return scope!.notifier!;
  }
}
