import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/pages/brick_breaker_game_page.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/domain/enums/game_state.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/widgets/overlays/initial_overlay.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/widgets/overlays/paused_overlay.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/widgets/overlays/game_over_overlay.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/widgets/overlays/level_won_overlay.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/widgets/overlays/final_victory_overlay.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/pages/login_screen.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/pages/registration_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enable immersive sticky mode globally (hides system bars until user swipes).
  // This makes the game full-screen on supported platforms.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  await Supabase.initialize(
    url: 'https://oukfgosghacgbtvfmsxz.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im91a2Znb3NnaGFjZ2J0dmZtc3h6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjE3MTM4NTEsImV4cCI6MjA3NzI4OTg1MX0.Wcl-61vAhgWaXRGhWPcMtWssWyU1jemi4lHHxewHy-8',
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _supabase = Supabase.instance.client;
  bool _showRegistrationPage = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brick Slayer',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange, // DOOM fire theme
        scaffoldBackgroundColor: const Color(0xFF0D0208), // Deep black background
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1C0A00), // Dark brown (hell)
          foregroundColor: Color(0xFFFF6600), // Infernal orange text
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B0000), // Blood red buttons
            foregroundColor: const Color(0xFFFF6600), // Infernal orange text
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFFF4500), // Fire orange
          ),
        ),
        textTheme: GoogleFonts.pressStart2pTextTheme(Theme.of(context).textTheme).apply(
          bodyColor: const Color(0xFFFF6600), // Infernal orange text
          displayColor: const Color(0xFFFF4500), // Fire orange for displays
        ),
      ),
      home: StreamBuilder<AuthState>(
        stream: _supabase.auth.onAuthStateChange,
        builder: (context, snapshot) {
          // Si el stream todavía está esperando datos, muestra un indicador de carga.
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final session = snapshot.data?.session;
          // Si hay una sesión activa, el usuario está logueado.
          if (session != null) {
            return const GameScreen();
          } 
          // Si no hay sesión, decide si mostrar Login o Registro.
          else {
            if (_showRegistrationPage) {
              return RegistrationScreen(
                onRegistrationSuccess: () {
                  // Después del registro, volvemos a la pantalla de login.
                  // El StreamBuilder detectará la nueva sesión y mostrará el juego.
                  setState(() => _showRegistrationPage = false);
                },
                onLoginPressed: () {
                  setState(() => _showRegistrationPage = false);
                },
              );
            } else {
              return LoginScreen(
                onLoginSuccess: () {}, // El StreamBuilder se encarga de todo.
                onRegisterPressed: () => setState(() => _showRegistrationPage = true),
              );
            }
          }
        },
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final BrickBreakerGamePage _game = BrickBreakerGamePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(
            game: _game,
            overlayBuilderMap: {
              'InitialOverlay': (context, game) => InitialOverlay(
                onPlayPressed: () => _game.gameState = GameState.playing,
                onLogoutPressed: () async {
                  await _game.authService.signOut();
                },
              ),
              'PausedOverlay': (context, game) => PausedOverlay(onResumePressed: () => _game.gameState = GameState.playing),
              'GameOverOverlay': (context, game) => GameOverOverlay(score: _game.score, onRestartPressed: () => _game.restartGame()),
              'LevelWonOverlay': (context, game) => LevelWonOverlay(onNextLevelPressed: () => _game.nextLevel()),
              'FinalVictoryOverlay': (context, game) => FinalVictoryOverlay(score: _game.score, onRestartPressed: () => _game.restartGame()),
            },
          ),
        ],
      ),
    );
  }
}