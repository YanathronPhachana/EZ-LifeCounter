import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'controllers/game_controller.dart';
import 'controllers/game_scope.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BuddyFightLifeCounterApp());
}

class BuddyFightLifeCounterApp extends StatefulWidget {
  const BuddyFightLifeCounterApp({super.key});

  @override
  State<BuddyFightLifeCounterApp> createState() => _BuddyFightLifeCounterAppState();
}

class _BuddyFightLifeCounterAppState extends State<BuddyFightLifeCounterApp> {
  final GameController _gameController = GameController();

  static final SnackBarThemeData _snackBarTheme = SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );

  static const PageTransitionsTheme _fastPageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: ZoomPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: ZoomPageTransitionsBuilder(),
    },
  );

  // Pre-built static themes: zero ThemeData allocations during gameplay
  static final ThemeData _darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    splashFactory: InkRipple.splashFactory,
    pageTransitionsTheme: _fastPageTransitions,
    scaffoldBackgroundColor: const Color(0xFF0D0F14),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF3B82F6),
      secondary: Color(0xFF10B981),
      surface: Color(0xFF171B24),
      onSurface: Color(0xFFF1F5F9),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0D0F14),
      foregroundColor: Color(0xFFF1F5F9),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF171B24),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF1A1E28),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF262C3A),
      thickness: 1,
    ),
    snackBarTheme: _snackBarTheme,
  );

  static final ThemeData _grayTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    splashFactory: InkRipple.splashFactory,
    pageTransitionsTheme: _fastPageTransitions,
    scaffoldBackgroundColor: const Color(0xFF232934),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF60A5FA),
      secondary: Color(0xFF34D399),
      surface: Color(0xFF2E3644),
      onSurface: Color(0xFFF8FAFC),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF232934),
      foregroundColor: Color(0xFFF8FAFC),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF2E3644),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF2E3644),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFF3E495B),
      thickness: 1,
    ),
    snackBarTheme: _snackBarTheme,
  );

  static final ThemeData _lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    splashFactory: InkRipple.splashFactory,
    pageTransitionsTheme: _fastPageTransitions,
    scaffoldBackgroundColor: const Color(0xFFF3F5F9),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF2563EB),
      secondary: Color(0xFF10B981),
      surface: Colors.white,
      onSurface: Color(0xFF0F172A),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF3F5F9),
      foregroundColor: Color(0xFF0F172A),
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFE2E8F0),
      thickness: 1,
    ),
    snackBarTheme: _snackBarTheme,
  );

  static ThemeData _resolveTheme(String themeMode) {
    if (themeMode == 'dark') return _darkTheme;
    if (themeMode == 'gray') return _grayTheme;
    return _lightTheme;
  }

  @override
  void dispose() {
    _gameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameScope(
      controller: _gameController,
      child: ValueListenableBuilder<String>(
        valueListenable: _gameController.themeModeNotifier,
        child: const HomeScreen(),
        builder: (context, themeMode, homeChild) {
          return MaterialApp(
            title: 'Buddy Fight Life Counter',
            debugShowCheckedModeBanner: false,
            theme: _resolveTheme(themeMode),
            themeAnimationDuration: const Duration(milliseconds: 140),
            home: homeChild,
          );
        },
      ),
    );
  }
}
