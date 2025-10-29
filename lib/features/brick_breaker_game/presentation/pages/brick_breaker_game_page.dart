import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'dart:async';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/ball.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/paddle.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/brick.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/bottom_shield.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/domain/enums/game_state.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/presentation/components/power_up.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/domain/enums/power_up_type.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/data/services/audio_service.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/data/services/supabase_game_service.dart';
import 'package:brick_breaker_game/features/brick_breaker_game/data/services/supabase_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BrickBreakerGamePage extends FlameGame with KeyboardEvents, DragCallbacks, HasCollisionDetection {
  late Ball ball;
  late Paddle paddle;
  final double paddleSpeed = 300;
  Vector2 initialBallVelocity = Vector2(150, -150);

  int score = 0;
  int lives = 3;
  int currentLevel = 1;
  final int maxLevels = 5;
  bool invertedControls = false;
  bool paddleFrozen = false;
  int scoreMultiplier = 1;
  int nextLifeScore = 10000;

  late TextComponent scoreText;
  late TextComponent livesText;
  late TextComponent levelText;

  final AudioService audioService = AudioService();
  final SupabaseAuthService authService = SupabaseAuthService();
  final SupabaseGameService _supabaseGameService = SupabaseGameService();
  final SupabaseClient _supabase = Supabase.instance.client;

  GameState _gameState = GameState.initial;
  GameState get gameState => _gameState;
  set gameState(GameState newState) {
    _gameState = newState;
    switch (newState) {
      case GameState.initial:
        overlays.add('InitialOverlay');
        pauseEngine();
        audioService.stopBGM();
        break;
      case GameState.playing:
        overlays.removeAll(['InitialOverlay', 'GameOverOverlay', 'FinalVictoryOverlay']);
        resumeEngine();
  audioService.playBGM('audio_v2/background_retro.mp3');
        break;
      case GameState.paused:
        pauseEngine();
        audioService.stopBGM();
        break;
      case GameState.levelWon:
        overlays.add('LevelWonOverlay');
        pauseEngine();
        audioService.stopBGM();
        _saveGameResult(won: true); // Save game result on level won
        break;
      case GameState.gameOver:
        overlays.add('GameOverOverlay');
        pauseEngine();
        audioService.stopBGM();
        _saveGameResult(won: false); // Save game result on game over
        break;
      case GameState.finalVictory:
        overlays.add('FinalVictoryOverlay');
        pauseEngine();
        audioService.stopBGM();
        _saveGameResult(won: true); // Save game result on final victory
        break;
    }
  }

  @override
  Future<void> onLoad() async {
    super.onLoad();

    await audioService.init();

    // Set up camera and viewport
    camera.viewfinder.anchor = Anchor.topLeft;

    _initializeGameComponents();

    // Initialize game state
    gameState = GameState.initial;
  }

  void _initializeGameComponents() {
    // Remove existing components if any
    removeAll(children.whereType<Ball>());
    removeAll(children.whereType<Paddle>());
    removeAll(children.whereType<Brick>());
    removeAll(children.whereType<PowerUp>());
    removeAll(children.whereType<BottomShield>());
    removeAll(children.whereType<TextComponent>());

    // Reset score and lives for a new game, but not for next level
    if (gameState == GameState.initial || gameState == GameState.gameOver || gameState == GameState.finalVictory) {
      score = 0;
      lives = 3;
      currentLevel = 1;
      scoreMultiplier = 1;
      paddleFrozen = false;
      nextLifeScore = 10000; // Reset score threshold for extra life
    }

    // Add ball
    ball = Ball(position: size / 2, radius: 10, velocity: initialBallVelocity.clone(), game: this);
    add(ball);

    // Add paddle
    paddle = Paddle(
      position: Vector2(size.x / 2, size.y * 0.9),
      size: Vector2(100, 20),
      game: this,
    );
    add(paddle);

    // Add bricks based on current level
    _addBricks();

    // Add score, lives and level display
    final textStyle = TextStyle(
      color: const Color(0xFFFF6600), // DOOM infernal orange text
      fontSize: 22,
      shadows: [
        Shadow(
          blurRadius: 4.0, // ignore: use_build_context_synchronously
          color: const Color(0xFF8B0000).withAlpha(200), // Blood red shadow
          offset: const Offset(2.0, 2.0),
        ),
      ],
    );

    scoreText = TextComponent(
      text: 'Score: $score',
      position: Vector2(20, 30),
      textRenderer: TextPaint(style: textStyle),
    );
    add(scoreText);

    livesText = TextComponent(
      text: 'Lives: $lives',
      position: Vector2(size.x - 20, 30),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(style: textStyle),
    );
    add(livesText);

    levelText = TextComponent(
      text: 'Level: $currentLevel',
      position: Vector2(size.x - 20, 60), // Positioned below the lives text
      anchor: Anchor.topRight,
      textRenderer: TextPaint(style: textStyle),
    );
    add(levelText);
  }

  void _addBricks() {
    // Clear existing bricks before adding new ones for the next level
    removeAll(children.whereType<Brick>());

    final brickWidth = size.x / 10;
    final brickHeight = 20.0;
    final brickPadding = 5.0;
    // DOOM theme: blood red, fire orange, dark brown, toxic green, metallic gray
    final brickColors = [
      const Color(0xFF8B0000), // Blood red
      const Color(0xFFFF4500), // Fire orange
      const Color(0xFF5C4033), // Dark brown
      const Color(0xFF39FF14), // Toxic green
      const Color(0xFF4A4A4A), // Metallic gray
    ];
    final numBricksHorizontal = (size.x / (brickWidth + brickPadding)).floor();

    void createBrick(int i, int j, Color color) {
      add(Brick(
        position: Vector2(
          (j * (brickWidth + brickPadding)) + brickWidth / 2 + brickPadding,
          (i * (brickHeight + brickPadding)) + brickHeight / 2 + 80,
        ),
        size: Vector2(brickWidth, brickHeight),
        color: color,
        game: this,
      ));
    }

    switch (currentLevel) {
      case 1: // Classic Wall
        for (int i = 0; i < 5; i++) {
          for (int j = 0; j < numBricksHorizontal; j++) {
            createBrick(i, j, brickColors[i]);
          }
        }
        break;
      case 2: // Pyramid
        for (int i = 0; i < 5; i++) {
          for (int j = i; j < numBricksHorizontal - i; j++) {
            createBrick(i, j, brickColors[i]);
          }
        }
        break;
      case 3: // Checkerboard
        for (int i = 0; i < 5; i++) {
          for (int j = 0; j < numBricksHorizontal; j++) {
            if ((i + j) % 2 == 0) {
              createBrick(i, j, brickColors[i]);
            }
          }
        }
        break;
      case 4: // Columns
        for (int i = 0; i < 6; i++) {
          for (int j = 0; j < numBricksHorizontal; j++) {
            if (j % 3 != 1) { // Leave a gap every 3rd column
              createBrick(i, j, brickColors[i % brickColors.length]);
            }
          }
        }
        break;
      case 5: // The Fortress
        for (int i = 0; i < 7; i++) {
          for (int j = 0; j < numBricksHorizontal; j++) {
            // Create a border with a hole in the middle
            if (i == 0 || i == 6 || j == 0 || j == numBricksHorizontal - 1 || (i > 1 && i < 5 && j > 1 && j < numBricksHorizontal - 2)) {
               if (!(i > 2 && i < 4 && j > 3 && j < numBricksHorizontal - 4)) {
                 createBrick(i, j, brickColors[i % brickColors.length]);
               }
            }
          }
        }
        break;
      default: // Default to level 1 layout if something goes wrong
        for (int i = 0; i < 5; i++) {
          for (int j = 0; j < numBricksHorizontal; j++) {
            createBrick(i, j, brickColors[i]);
          }
        }
    }
  }
  void _resetBallAndPaddle() {
    // Resets paddle to center and adds a new ball.
    paddle.position = Vector2(size.x / 2, size.y * 0.9);
    
    // Create and add a new ball
    ball = Ball(
      position: size / 2,
      radius: 10,
      velocity: initialBallVelocity.clone(),
      game: this,
    );
    add(ball);
  }

  void onBrickBroken(Brick brick) {
    final points = 100 * scoreMultiplier;
    score += points;
    scoreText.text = 'Score: $score';

    // Check for extra life
    if (score >= nextLifeScore) {
      lives++;
      livesText.text = 'Lives: $lives';
      nextLifeScore += 10000; // Set the next score target
  audioService.playSFX('audio_v2/power_up.mp3'); // Play a sound for the extra life
    }
  }


  void _saveGameResult({required bool won}) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId != null) {
      await _supabaseGameService.saveGameResult(
        userId: userId,
        score: score,
        level: currentLevel, 
        won: won,
      );
    }
  }

  void applyPowerUp(PowerUpType type) {
  audioService.playSFX('audio_v2/power_up.mp3'); // Placeholder for power-up sound
    switch (type) {
      case PowerUpType.ballFast:
        ball.velocity *= 1.2; // Increase ball speed by 20%
        break;
      case PowerUpType.ballSlow:
        ball.velocity *= 0.8; // Decrease ball speed by 20%
        break;
      case PowerUpType.paddleLong:
        paddle.size.x *= 1.5; // Increase paddle length by 50%
        break;
      case PowerUpType.paddleShort:
        paddle.size.x *= 0.7; // Decrease paddle length by 30%
        break;
      case PowerUpType.fireBall:
        ball.isFireBall = true;
        // Set a timer to revert fire ball state after a duration
        add(TimerComponent(
          period: 5, // 5 seconds
          onTick: () {
            ball.isFireBall = false;
          },
          removeOnFinish: true,
        ));
        break;
      case PowerUpType.extraBall:
        // Add another ball with a slight offset and random velocity
        final newBall = Ball(
          position: ball.position + Vector2(10, 10),
          radius: ball.radius,
          velocity: Vector2(-initialBallVelocity.x, initialBallVelocity.y).normalized() * initialBallVelocity.length,
          game: this,
        );
        add(newBall);
        break;
      case PowerUpType.bottomShield:
        final shield = BottomShield(
          position: Vector2(size.x / 2, size.y - 10),
          size: Vector2(size.x, 20),
        );
        add(shield);
        add(TimerComponent(
          period: 10, // 10 seconds
          onTick: () {
            shield.removeFromParent();
          },
          removeOnFinish: true,
        ));
        break;
      case PowerUpType.invertedControls:
        invertedControls = true;
        add(TimerComponent(
          period: 10, // 10 seconds
          onTick: () {
            invertedControls = false;
          },
          removeOnFinish: true,
        ));
        break;
      case PowerUpType.heavyBall:
        ball.isHeavyBall = true;
        ball.velocity *= 0.7; // Make ball slower
        add(TimerComponent(
          period: 7, // 7 seconds
          onTick: () {
            ball.isHeavyBall = false;
            ball.velocity /= 0.7; // Revert ball speed
          },
          removeOnFinish: true,
        ));
        break;
      case PowerUpType.scoreMultiplier:
        scoreMultiplier = 2;
        add(TimerComponent(
          period: 10, // 10 seconds
          onTick: () {
            scoreMultiplier = 1;
          },
          removeOnFinish: true,
        ));
        break;
      case PowerUpType.shrinkBall:
        ball.radius /= 2;
        add(TimerComponent(
          period: 10, // 10 seconds
          onTick: () {
            ball.radius *= 2;
          },
          removeOnFinish: true,
        ));
        break;
      case PowerUpType.paddleFreeze:
        paddleFrozen = true;
        add(TimerComponent(
          period: 2, // 2 seconds
          onTick: () {
            paddleFrozen = false;
          },
          removeOnFinish: true,
        ));
        break;
      case PowerUpType.ballInvisible:
        ball.isInvisible = true;
        add(TimerComponent(
          period: 4, // 4 seconds
          onTick: () {
            ball.isInvisible = false;
          },
          removeOnFinish: true,
        ));
        break;
    }
  }

  void restartGame() {
    _initializeGameComponents();
    gameState = GameState.playing;
  }

  void nextLevel() {
    overlays.remove('LevelWonOverlay');
    if (currentLevel < maxLevels) {
      currentLevel++;
      levelText.text = 'Level: $currentLevel';
      _initializeGameComponents(); // Re-initialize components for the new level
      gameState = GameState.playing;
    } else {
      gameState = GameState.finalVictory;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (gameState == GameState.playing) {
      // Update ball position
      // Iterate over all balls in the game
      children.whereType<Ball>().forEach((ball) {
        ball.position += ball.velocity * dt;

        // Ball collision with walls
        if (ball.position.x - ball.radius < 0 && ball.velocity.x < 0) {
          ball.velocity.x = -ball.velocity.x;
        } else if (ball.position.x + ball.radius > size.x && ball.velocity.x > 0) {
          ball.velocity.x = -ball.velocity.x;
        }

        if (ball.position.y - ball.radius < 0 && ball.velocity.y < 0) {
          ball.velocity.y = -ball.velocity.y;
        } else if (ball.position.y + ball.radius > size.y) {
          // Ball went out of bounds
          ball.removeFromParent(); // Remove the ball
          // If this was the last ball, lose a life
          if (children.whereType<Ball>().where((b) => !b.isRemoving).isEmpty) {
            lives--;
            livesText.text = 'Lives: $lives';
            audioService.playSFX('audio_v2/lose_life.mp3'); // Placeholder for lose life sound
            if (lives <= 0) {
              gameState = GameState.gameOver;
            } else {
              _resetBallAndPaddle(); // This will add a new ball
            }
          }
        }
      });

      // Check if all bricks are destroyed
      if (children.whereType<Brick>().isEmpty) {
        gameState = GameState.levelWon;
      }
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    final isKeyDown = event is KeyDownEvent;

    if (isKeyDown) {
      double direction = invertedControls ? -1 : 1;
      if (keysPressed.contains(LogicalKeyboardKey.arrowLeft)) {
        paddle.position.x -= paddleSpeed * 0.1 * direction; // Move left
      } else if (keysPressed.contains(LogicalKeyboardKey.arrowRight)) {
        paddle.position.x += paddleSpeed * 0.1 * direction; // Move right
      } else if (keysPressed.contains(LogicalKeyboardKey.keyP)) {
        if (gameState == GameState.playing) {
          gameState = GameState.paused;
        } else if (gameState == GameState.paused) {
          gameState = GameState.playing;
        }
      }
    }
    return super.onKeyEvent(event, keysPressed);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (gameState == GameState.playing && !paddleFrozen) {
      double direction = invertedControls ? -1 : 1;
      paddle.position.x += event.localDelta.x * direction;
      // Keep paddle within bounds
      paddle.position.x =
          paddle.position.x.clamp(paddle.size.x / 2, size.x - paddle.size.x / 2);
    }
  }

  @override
  void onRemove() {
    audioService.dispose();
    super.onRemove();
  }
}