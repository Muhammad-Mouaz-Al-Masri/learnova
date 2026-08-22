import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:learnova/core/config/api_config.dart';
import 'package:learnova/core/services/realtime_service.dart';
import 'package:learnova/screens/ip_config_screen.dart';
import 'package:learnova/state_mangment/Auth/auth_provider.dart';
import 'package:learnova/state_mangment/Auth/signup_screen_state.dart';
import 'package:learnova/state_mangment/course/download_manager_provider.dart';
import 'package:learnova/state_mangment/course_chat_state.dart';
import 'package:learnova/state_mangment/home_page/my_courses_provider.dart';
import 'package:learnova/state_mangment/theme_provider.dart';
import 'package:learnova/theme/theme.dart';
import 'package:provider/provider.dart';
/*
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]).then((_) {
    runApp(const DinoRunnerApp());
  });
}

class DinoRunnerApp extends StatelessWidget {
  const DinoRunnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Endless Horizon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const GameScreen(),
    );
  }
}

/// Enums for Game State and Entities
enum GameState { menu, playing, gameOver }

enum EntityType { lowObstacle, highObstacle, wall, enemy }

/// Represents the visual settings of each milestone
class GameTheme {
  final String name;
  final String weaponName;
  final Color skyColor;
  final Color groundColor;
  final Color obstacleColor;
  final Color enemyColor;
  final Color wallColor;
  final Color bulletColor;

  const GameTheme({
    required this.name,
    required this.weaponName,
    required this.skyColor,
    required this.groundColor,
    required this.obstacleColor,
    required this.enemyColor,
    required this.wallColor,
    required this.bulletColor,
  });
}

/// Dynamic game entities (Obstacles, Walls, Enemies)
class GameEntity {
  final EntityType type;
  double x;
  double y;
  double width;
  double height;
  int hp;
  final int maxHp;
  bool isAlive = true;
  double animTime = 0.0;

  GameEntity({
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.hp = 1,
  }) : maxHp = hp;

  void update(double dt, double baseSpeed) {
    double speed = baseSpeed;
    if (type == EntityType.enemy) {
      speed = baseSpeed * 1.35; // Enemies run faster toward the player
    }
    x -= speed * dt;
    animTime += dt;
  }
}

/// Bullets shot by the player
class Bullet {
  double x;
  double y;
  final double speed = 750.0;
  bool isAlive = true;

  Bullet(this.x, this.y);

  void update(double dt) {
    x += speed * dt;
  }
}

/// Juicy visual particles spawned on destruction
class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  Color color;
  double life = 1.0; // Fades from 1.0 down to 0.0

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
  });

  void update(double dt) {
    x += vx * dt;
    y += vy * dt;
    vy += 800.0 * dt; // Gravity effect on particles
    life -= dt * 2.0; // Live for ~0.5 seconds
  }
}

/// Main state controller handling all mathematical calculations and game loop events.
class GameEngine extends ChangeNotifier {
  double groundY = 0.0;
  double gameWidth = 800.0;
  double gameHeight = 400.0;

  // Player properties
  double playerX = 100.0;
  double playerY = 0.0;
  double playerWidth = 40.0;
  double playerHeight = 70.0;
  double playerVy = 0.0;
  bool isJumping = false;
  bool isSliding = false;
  double runAnimTime = 0.0;
  double muzzleFlashTime = 0.0;

  // Physics constants
  final double gravity = 1900.0;
  final double jumpForce = -680.0;

  // Game tracking variables
  GameState state = GameState.menu;
  double score = 0.0;
  double highScore = 0.0;
  double baseSpeed = 260.0;
  final double maxSpeed = 650.0;
  double spawnCooldown = 0.0;
  double tutorialFade = 1.0; // Fades tutorial out over time

  // Level Progression definitions
  final List<GameTheme> themes = const [
    GameTheme(
      name: "DESERT WASTES",
      weaponName: "Rusty Revolver",
      skyColor: Color(0xFFF9E7B9),
      groundColor: Color(0xFFD2B48C),
      obstacleColor: Color(0xFF2E7D32),
      enemyColor: Color(0xFFC62828),
      wallColor: Color(0xFF8D6E63),
      bulletColor: Color(0xFFFF9800),
    ),
    GameTheme(
      name: "NEON CITY METROPOLIS",
      weaponName: "Tactical Plasma",
      skyColor: Color(0xFF1F1A3A),
      groundColor: Color(0xFF37474F),
      obstacleColor: Color(0xFFFF7043),
      enemyColor: Color(0xFF00E5FF),
      wallColor: Color(0xFF78909C),
      bulletColor: Color(0xFFFFFF00),
    ),
    GameTheme(
      name: "JUNGLE CANOPY",
      weaponName: "Spore Blaster",
      skyColor: Color(0xFFE8F5E9),
      groundColor: Color(0xFF3E2723),
      obstacleColor: Color(0xFF1B5E20),
      enemyColor: Color(0xFFEF6C00),
      wallColor: Color(0xFF5D4037),
      bulletColor: Color(0xFF4CAF50),
    ),
    GameTheme(
      name: "CYBERPUNK NEURAL NET",
      weaponName: "Singularity Railgun",
      skyColor: Color(0xFF0A0118),
      groundColor: Color(0xFF21004B),
      obstacleColor: Color(0xFFFF007F),
      enemyColor: Color(0xFF39FF14),
      wallColor: Color(0xFF111111),
      bulletColor: Color(0xFF00FFFF),
    ),
  ];

  int currentThemeIndex = 0;
  double themeTransitionTime = 0.0;

  // Game state collections
  List<GameEntity> entities = [];
  List<Bullet> bullets = [];
  List<Particle> particles = [];

  // Parallax offsets
  double farBackgroundOffset = 0.0;
  double midBackgroundOffset = 0.0;

  GameTheme get currentTheme => themes[currentThemeIndex];

  void init(double width, double height) {
    gameWidth = width;
    gameHeight = height;
    groundY = height - 90.0;
    playerY = groundY - playerHeight;
  }

  void startNewGame() {
    score = 0;
    baseSpeed = 260.0;
    currentThemeIndex = 0;
    playerY = groundY - playerHeight;
    playerVy = 0.0;
    isJumping = false;
    isSliding = false;
    entities.clear();
    bullets.clear();
    particles.clear();
    state = GameState.playing;
    spawnCooldown = 1.0;
    tutorialFade = 1.0;
    notifyListeners();
  }

  void jump() {
    if (state != GameState.playing || isJumping || isSliding) return;
    isJumping = true;
    playerVy = jumpForce;
    notifyListeners();
  }

  void setSlide(bool active) {
    if (state != GameState.playing || isJumping) return;
    if (active && !isSliding) {
      isSliding = true;
      playerHeight = 35.0; // Lower hitbox height
      playerY = groundY - playerHeight;
    } else if (!active && isSliding) {
      isSliding = false;
      playerHeight = 70.0; // Reset normal shape
      playerY = groundY - playerHeight;
    }
    notifyListeners();
  }

  void shoot() {
    if (state != GameState.playing) return;
    double spawnX = playerX + playerWidth;
    double spawnY = isSliding ? playerY + 15 : playerY + 25;
    bullets.add(Bullet(spawnX, spawnY));
    muzzleFlashTime = 0.15;
    notifyListeners();
  }

  void checkProgress(double oldScore) {
    int oldTier = oldScore ~/ 2000;
    int newTier = score ~/ 2000;
    if (newTier > oldTier) {
      currentThemeIndex = (newTier).clamp(0, themes.length - 1);
      themeTransitionTime = 1.5;
    }
  }

  void update(double dt) {
    if (state != GameState.playing) return;

    baseSpeed = math.min(maxSpeed, baseSpeed + (0.9 * dt));
    double oldScore = score;
    score += dt * (baseSpeed * 0.05);
    checkProgress(oldScore);

    if (themeTransitionTime > 0) {
      themeTransitionTime -= dt;
    }

    if (tutorialFade > 0) {
      tutorialFade -= dt * 0.25; // Fades out completely over 4 seconds
    }

    // Background Parallax
    farBackgroundOffset = (farBackgroundOffset + (baseSpeed * 0.15) * dt) % gameWidth;
    midBackgroundOffset = (midBackgroundOffset + (baseSpeed * 0.45) * dt) % gameWidth;

    // Player Physics
    if (isJumping) {
      playerVy += gravity * dt;
      playerY += playerVy * dt;
      if (playerY >= groundY - playerHeight) {
        playerY = groundY - playerHeight;
        playerVy = 0.0;
        isJumping = false;
      }
    } else {
      runAnimTime += dt * (baseSpeed * 0.03);
    }

    if (muzzleFlashTime > 0) {
      muzzleFlashTime -= dt;
    }

    // Spawning Logic
    spawnCooldown -= dt;
    if (spawnCooldown <= 0.0) {
      _spawnRandomEntity();
      double dynamicDelay = (1.4 + math.max(0.1, 1.3 - (baseSpeed / 200.0)));
      spawnCooldown = dynamicDelay + (math.Random().nextDouble() * 0.8);
    }

    // Update Projectiles
    for (int i = bullets.length - 1; i >= 0; i--) {
      bullets[i].update(dt);
      if (bullets[i].x > gameWidth) {
        bullets.removeAt(i);
      }
    }

    // Update Obstacles
    for (int i = entities.length - 1; i >= 0; i--) {
      entities[i].update(dt, baseSpeed);
      if (entities[i].x < -entities[i].width) {
        entities.removeAt(i);
      }
    }

    // Update Particles
    for (int i = particles.length - 1; i >= 0; i--) {
      particles[i].update(dt);
      if (particles[i].life <= 0) {
        particles.removeAt(i);
      }
    }

    _resolveCollisions();
    notifyListeners();
  }

  void _spawnRandomEntity() {
    final rand = math.Random();
    double spawnX = gameWidth + 50.0;
    int roll = rand.nextInt(100);

    if (roll < 35) {
      entities.add(GameEntity(
        type: EntityType.lowObstacle,
        x: spawnX,
        y: groundY - 45.0,
        width: 30.0,
        height: 45.0,
      ));
    } else if (roll < 60) {
      entities.add(GameEntity(
        type: EntityType.highObstacle,
        x: spawnX,
        y: groundY - 80.0,
        width: 35.0,
        height: 35.0,
      ));
    } else if (roll < 80) {
      entities.add(GameEntity(
        type: EntityType.wall,
        x: spawnX,
        y: groundY - 80.0,
        width: 40.0,
        height: 80.0,
        hp: 3,
      ));
    } else {
      entities.add(GameEntity(
        type: EntityType.enemy,
        x: spawnX,
        y: groundY - 50.0,
        width: 35.0,
        height: 50.0,
      ));
    }
  }

  void _resolveCollisions() {
    double pLeft = playerX + 4;
    double pRight = playerX + playerWidth - 4;
    double pTop = playerY + 4;
    double pBottom = playerY + playerHeight;

    for (var entity in entities) {
      if (!entity.isAlive) continue;

      double eLeft = entity.x + 3;
      double eRight = entity.x + entity.width - 3;
      double eTop = entity.y + 3;
      double eBottom = entity.y + entity.height;

      if (pLeft < eRight && pRight > eLeft && pTop < eBottom && pBottom > eTop) {
        _triggerGameOver();
        return;
      }
    }

    for (var bullet in bullets) {
      if (!bullet.isAlive) continue;

      for (var entity in entities) {
        if (!entity.isAlive) continue;
        if (entity.type != EntityType.wall && entity.type != EntityType.enemy) continue;

        double eLeft = entity.x;
        double eRight = entity.x + entity.width;
        double eTop = entity.y;
        double eBottom = entity.y + entity.height;

        if (bullet.x > eLeft && bullet.x < eRight && bullet.y > eTop && bullet.y < eBottom) {
          bullet.isAlive = false;
          entity.hp--;

          _spawnImpactParticles(bullet.x, bullet.y, currentTheme.bulletColor);

          if (entity.hp <= 0) {
            entity.isAlive = false;
            score += entity.type == EntityType.wall ? 150 : 250;
            _spawnExplosionParticles(
              entity.x + entity.width / 2,
              entity.y + entity.height / 2,
              entity.type == EntityType.wall ? currentTheme.wallColor : currentTheme.enemyColor,
            );
          }
        }
      }
    }

    bullets.removeWhere((b) => !b.isAlive);
    entities.removeWhere((e) => !e.isAlive);
  }

  void _spawnImpactParticles(double x, double y, Color color) {
    final rand = math.Random();
    for (int i = 0; i < 6; i++) {
      particles.add(Particle(
        x: x,
        y: y,
        vx: (rand.nextDouble() - 0.7) * 200.0,
        vy: (rand.nextDouble() - 0.5) * 200.0,
        size: 3 + rand.nextDouble() * 3,
        color: color,
      ));
    }
  }

  void _spawnExplosionParticles(double x, double y, Color color) {
    final rand = math.Random();
    for (int i = 0; i < 16; i++) {
      particles.add(Particle(
        x: x,
        y: y,
        vx: (rand.nextDouble() - 0.5) * 350.0,
        vy: (rand.nextDouble() - 0.7) * 350.0,
        size: 4 + rand.nextDouble() * 5,
        color: color,
      ));
    }
  }

  void _triggerGameOver() {
    state = GameState.gameOver;
    if (score > highScore) {
      highScore = score;
    }
    notifyListeners();
  }
}

/// Root UI layout hosting controls and rendering
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late final GameEngine _engine;
  late final Ticker _gameLoop;
  Duration? _lastElapsed;

  // Shooting action state holding variables
  bool _isShooting = false;
  double _shootTimer = 0.0;
  final double _shootInterval = 0.18; // Fires approx. 5.5 bullets a second

  @override
  void initState() {
    super.initState();
    _engine = GameEngine();
    _gameLoop = createTicker(_onTick);
  }

  @override
  void dispose() {
    _gameLoop.dispose();
    _engine.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == null) {
      _lastElapsed = elapsed;
      return;
    }
    double dt = (elapsed.inMicroseconds - _lastElapsed!.inMicroseconds) / 1000000.0;
    _lastElapsed = elapsed;

    if (dt > 0.1) dt = 0.1;

    // Handle Weapon Fire loop
    if (_isShooting && _engine.state == GameState.playing) {
      _shootTimer += dt;
      if (_shootTimer >= _shootInterval) {
        _engine.shoot();
        _shootTimer = 0.0;
      }
    }

    _engine.update(dt);
  }

  void _startGame() {
    _lastElapsed = null;
    _engine.startNewGame();
    _gameLoop.start();
  }

  void _stopGameAndSetOver() {
    _gameLoop.stop();
    _lastElapsed = null;
    _isShooting = false;
  }

  // Right Side Touch Mechanics
  void _startContinuousShooting() {
    if (_engine.state != GameState.playing) return;
    _isShooting = true;
    _engine.shoot(); // Fire immediately upon finger placement
    _shootTimer = 0.0;
  }

  void _stopContinuousShooting() {
    _isShooting = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _engine.init(constraints.maxWidth, constraints.maxHeight);

            return ListenableBuilder(
              listenable: _engine,
              builder: (context, _) {
                if (_engine.state == GameState.gameOver && _gameLoop.isActive) {
                  _stopGameAndSetOver();
                }

                return Stack(
                  children: [
                    // Render Paint Canvas
                    Positioned.fill(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: GamePainter(engine: _engine),
                        ),
                      ),
                    ),

                    // Standard HUD Overlays
                    _buildHUD(),

                    // Invisible Mobile Touch Layer (No visual buttons)
                    if (_engine.state == GameState.playing) _buildFullPlaneTouchLayer(),

                    // Tutorial overlay fade-in helper
                    if (_engine.state == GameState.playing && _engine.tutorialFade > 0)
                      _buildTutorialBanner(),

                    // Centered Menu Panels
                    if (_engine.state == GameState.menu) _buildMenuOverlay(isRestart: false),
                    if (_engine.state == GameState.gameOver) _buildMenuOverlay(isRestart: true),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildHUD() {
    return Positioned(
      top: 15.0,
      left: 20.0,
      right: 20.0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _engine.currentTheme.name,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 3.0, color: Colors.black)],
                ),
              ),
              const SizedBox(height: 5.0),
              Container(
                width: 140.0,
                height: 8.0,
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(4.0),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: (_engine.score % 2000) / 2000,
                  child: Container(
                    decoration: BoxDecoration(
                      color: _engine.currentTheme.bulletColor,
                      borderRadius: BorderRadius.circular(4.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3.0),
              Text(
                "WEAPON: ${_engine.currentTheme.weaponName}",
                style: TextStyle(
                  fontSize: 10.0,
                  color: _engine.currentTheme.bulletColor,
                  fontWeight: FontWeight.w600,
                ),
              )
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "SCORE: ${_engine.score.toInt()}",
                style: const TextStyle(
                  fontSize: 18.0,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 3.0, color: Colors.black)],
                ),
              ),
              Text(
                "HI-SCORE: ${_engine.highScore.toInt()}",
                style: const TextStyle(
                  fontSize: 12.0,
                  fontFamily: 'monospace',
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Full screen Split-Pane Touch Input Handler
  Widget _buildFullPlaneTouchLayer() {
    return Positioned.fill(
      child: Row(
        children: [
          // Left Half Pane (Movement Gestures)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragUpdate: (details) {
                // Detect directional vector of swipes
                if (details.delta.dy < -6.0) {
                  _engine.jump();
                } else if (details.delta.dy > 6.0) {
                  _engine.setSlide(true);
                }
              },
              onVerticalDragEnd: (_) {
                // End crouch immediately when dragging stops
                _engine.setSlide(false);
              },
              onVerticalDragCancel: () {
                _engine.setSlide(false);
              },
              child: Container(color: Colors.transparent),
            ),
          ),
          // Right Half Pane (Press & Hold weapons loop)
          Expanded(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (_) => _startContinuousShooting(),
              onPointerUp: (_) => _stopContinuousShooting(),
              onPointerCancel: (_) => _stopContinuousShooting(),
              child: Container(color: Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTutorialBanner() {
    return Positioned(
      bottom: 40.0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Opacity(
          opacity: _engine.tutorialFade.clamp(0.0, 1.0),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(15.0),
                border: Border.all(color: Colors.white24, width: 1.0),
              ),
              child: const Text(
                "Swipe UP to Jump  •  Swipe DOWN to Slide  •  Hold RIGHT SIDE to Shoot",
                style: TextStyle(
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: Colors.white70,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuOverlay({required bool isRestart}) {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _startGame, // Tap anywhere to play/restart
        child: Container(
          color: Colors.black87,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isRestart ? "MISSION FAILURE" : "ENDLESS RUNNER HORIZON",
                  style: TextStyle(
                    fontSize: 26.0,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.0,
                    color: isRestart ? Colors.redAccent : Colors.amber,
                  ),
                ),
                const SizedBox(height: 10.0),
                if (isRestart) ...[
                  Text(
                    "FINAL SCORE: ${_engine.score.toInt()}",
                    style: const TextStyle(fontSize: 18.0, color: Colors.white70),
                  ),
                  const SizedBox(height: 20.0),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 12.0),
                  decoration: BoxDecoration(
                    color: isRestart ? Colors.redAccent : Colors.teal,
                    borderRadius: BorderRadius.circular(25.0),
                  ),
                  child: Text(
                    isRestart ? "TAP SCREEN TO RESTART" : "TAP SCREEN TO LAUNCH",
                    style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Canvas implementation to draw environment, dynamic models, parallax arrays and visual state
class GamePainter extends CustomPainter {
  final GameEngine engine;

  GamePainter({required this.engine});

  @override
  void paint(Canvas canvas, Size size) {
    _drawSkyBackground(canvas, size);
    _drawBackgroundParallax(canvas, size);
    _drawGround(canvas, size);
    _drawEntities(canvas);
    _drawBullets(canvas);
    _drawParticles(canvas);
    _drawPlayer(canvas);

    // Level Transition Flash Frame
    if (engine.themeTransitionTime > 0) {
      final double progress = (engine.themeTransitionTime / 1.5).clamp(0.0, 1.0);
      final transitionPaint = Paint()
        ..color = Colors.white.withOpacity(progress * 0.45);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), transitionPaint);
    }
  }

  void _drawSkyBackground(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          engine.currentTheme.skyColor,
          engine.currentTheme.skyColor.withOpacity(0.7),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _drawBackgroundParallax(Canvas canvas, Size size) {
    final double midH = size.height * 0.4;
    final double farH = size.height * 0.5;

    final farPaint = Paint()
      ..color = engine.currentTheme.groundColor.withOpacity(0.15)
      ..style = PaintingStyle.fill;

    final midPaint = Paint()
      ..color = engine.currentTheme.groundColor.withOpacity(0.35)
      ..style = PaintingStyle.fill;

    // Far hills/mountains
    for (int i = 0; i < 3; i++) {
      double startX = -engine.farBackgroundOffset + (i * size.width * 0.6);
      final path = Path()
        ..moveTo(startX, engine.groundY)
        ..lineTo(startX + size.width * 0.3, engine.groundY - farH)
        ..lineTo(startX + size.width * 0.6, engine.groundY)
        ..close();
      canvas.drawPath(path, farPaint);
    }

    // Midground structures
    for (int i = 0; i < 4; i++) {
      double startX = -engine.midBackgroundOffset + (i * size.width * 0.45);
      final path = Path()
        ..moveTo(startX, engine.groundY)
        ..lineTo(startX + size.width * 0.15, engine.groundY - midH)
        ..lineTo(startX + size.width * 0.3, engine.groundY - (midH * 0.5))
        ..lineTo(startX + size.width * 0.45, engine.groundY)
        ..close();
      canvas.drawPath(path, midPaint);
    }
  }

  void _drawGround(Canvas canvas, Size size) {
    final groundPaint = Paint()..color = engine.currentTheme.groundColor;
    canvas.drawRect(
      Rect.fromLTWH(0, engine.groundY, size.width, size.height - engine.groundY),
      groundPaint,
    );

    // Dynamic horizontal line vectors simulating forward movement speed
    final speedLinePaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..strokeWidth = 3.0;

    double offset = (engine.midBackgroundOffset * 1.5) % size.width;
    for (int i = 0; i < 6; i++) {
      double lineX = size.width - ((offset + (i * 180)) % size.width);
      double lineY = engine.groundY + 15 + (i * 10);
      canvas.drawLine(
        Offset(lineX, lineY),
        Offset(lineX + 35, lineY),
        speedLinePaint,
      );
    }
  }

  void _drawPlayer(Canvas canvas) {
    final double px = engine.playerX;
    final double py = engine.playerY;
    final double pw = engine.playerWidth;
    final double ph = engine.playerHeight;

    final playerPaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.fill;

    final armorPaint = Paint()
      ..color = engine.currentTheme.bulletColor
      ..style = PaintingStyle.fill;

    if (engine.isSliding) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(px, py, pw, ph), const Radius.circular(8)),
        playerPaint,
      );
      // Visor helmet details
      canvas.drawRect(
        Rect.fromLTWH(px + pw - 15, py + 8, 10, 6),
        armorPaint,
      );
      // Slide dust particles
      final smokePaint = Paint()..color = Colors.white24;
      canvas.drawCircle(Offset(px - 10, engine.groundY - 10), 8, smokePaint);
      canvas.drawCircle(Offset(px - 22, engine.groundY - 6), 5, smokePaint);
    } else {
      // Body torso silhouette
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(px + 6, py + 20, pw - 12, 32), const Radius.circular(4)),
        playerPaint,
      );
      // Head
      canvas.drawCircle(Offset(px + pw / 2, py + 11), 10, playerPaint);
      // Glowing helmet shield
      canvas.drawRect(
        Rect.fromLTWH(px + pw / 2 + 1, py + 5, 8, 5),
        armorPaint,
      );

      // Running animation leg simulation
      if (engine.isJumping) {
        final legPaint = Paint()
          ..color = Colors.black87
          ..strokeWidth = 5.0
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(px + 12, py + 52), Offset(px + 8, py + 68), legPaint);
        canvas.drawLine(Offset(px + 24, py + 52), Offset(px + 28, py + 64), legPaint);
      } else {
        final double leftLegExtension = math.sin(engine.runAnimTime) * 12.0;
        final double rightLegExtension = math.cos(engine.runAnimTime) * -12.0;

        final legPaint = Paint()
          ..color = Colors.black87
          ..strokeWidth = 6.0
          ..strokeCap = StrokeCap.round;

        canvas.drawLine(
          Offset(px + 12, py + 50),
          Offset(px + 12 + leftLegExtension, py + 69),
          legPaint,
        );
        canvas.drawLine(
          Offset(px + 26, py + 50),
          Offset(px + 26 + rightLegExtension, py + 69),
          legPaint,
        );
      }
    }

    // Active weapon system
    final double gunX = px + pw - 6;
    final double gunY = engine.isSliding ? py + 18 : py + 28;

    final gunPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.square;

    canvas.drawLine(Offset(gunX, gunY), Offset(gunX + 16, gunY), gunPaint);
    canvas.drawLine(Offset(gunX + 13, gunY), Offset(gunX + 13, gunY + 6), gunPaint);

    final corePaint = Paint()..color = engine.currentTheme.bulletColor;
    canvas.drawCircle(Offset(gunX + 8, gunY), 3.0, corePaint);

    // Muzzle Flash Effect
    if (engine.muzzleFlashTime > 0) {
      final flashPaint = Paint()
        ..color = engine.currentTheme.bulletColor.withOpacity(0.9)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(gunX + 22, gunY), 10.0, flashPaint);
      canvas.drawCircle(Offset(gunX + 27, gunY), 5.0, Paint()..color = Colors.white);
    }
  }

  void _drawEntities(Canvas canvas) {
    for (var entity in engine.entities) {
      if (!entity.isAlive) continue;

      final paint = Paint()..style = PaintingStyle.fill;

      switch (entity.type) {
        case EntityType.lowObstacle:
          paint.color = engine.currentTheme.obstacleColor;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(entity.x, entity.y, entity.width, entity.height),
              const Radius.circular(5),
            ),
            paint,
          );
          final detailPaint = Paint()
            ..color = Colors.black12
            ..strokeWidth = 2;
          canvas.drawLine(
            Offset(entity.x + entity.width / 2, entity.y),
            Offset(entity.x + entity.width / 2, entity.y + entity.height),
            detailPaint,
          );
          break;

        case EntityType.highObstacle:
          paint.color = engine.currentTheme.obstacleColor;
          canvas.drawOval(
            Rect.fromLTWH(entity.x, entity.y, entity.width, entity.height),
            paint,
          );
          final path = Path()
            ..moveTo(entity.x, entity.y + entity.height / 2)
            ..lineTo(entity.x + entity.width / 2, entity.y + entity.height + 8)
            ..lineTo(entity.x + entity.width, entity.y + entity.height / 2)
            ..close();
          canvas.drawPath(path, paint);
          break;

        case EntityType.wall:
          paint.color = engine.currentTheme.wallColor;
          canvas.drawRect(
            Rect.fromLTWH(entity.x, entity.y, entity.width, entity.height),
            paint,
          );

          final linePaint = Paint()
            ..color = Colors.black26
            ..strokeWidth = 2.0;
          canvas.drawLine(Offset(entity.x, entity.y + 25), Offset(entity.x + entity.width, entity.y + 25), linePaint);
          canvas.drawLine(Offset(entity.x, entity.y + 50), Offset(entity.x + entity.width, entity.y + 50), linePaint);
          canvas.drawLine(Offset(entity.x + 20, entity.y), Offset(entity.x + 20, entity.y + 25), linePaint);
          canvas.drawLine(Offset(entity.x + 10, entity.y + 25), Offset(entity.x + 10, entity.y + 50), linePaint);
          canvas.drawLine(Offset(entity.x + 30, entity.y + 25), Offset(entity.x + 30, entity.y + 50), linePaint);

          // Wall health bar above
          if (entity.hp > 0) {
            final double barW = entity.width;
            final double hpProgress = entity.hp / entity.maxHp;
            canvas.drawRect(
              Rect.fromLTWH(entity.x, entity.y - 12, barW, 4),
              Paint()..color = Colors.black26,
            );
            canvas.drawRect(
              Rect.fromLTWH(entity.x, entity.y - 12, barW * hpProgress, 4),
              Paint()..color = Colors.redAccent,
            );
          }
          break;

        case EntityType.enemy:
          paint.color = engine.currentTheme.enemyColor;
          final double ex = entity.x;
          final double ey = entity.y;
          final double ew = entity.width;
          final double eh = entity.height;

          canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromLTWH(ex, ey, ew, eh), const Radius.circular(8)),
            paint,
          );

          final eyePaint = Paint()..color = Colors.white;
          canvas.drawCircle(Offset(ex + 6, ey + 15), 3.5, eyePaint);
          canvas.drawCircle(Offset(ex + 5, ey + 15), 1.5, Paint()..color = Colors.red);

          final legPaint = Paint()
            ..color = Colors.black
            ..strokeWidth = 4.0;
          final double extension = math.sin(entity.animTime * 15.0) * 8.0;
          canvas.drawLine(Offset(ex + 8, ey + eh), Offset(ex + 8 + extension, ey + eh + 8), legPaint);
          canvas.drawLine(Offset(ex + ew - 8, ey + eh), Offset(ex + ew - 8 - extension, ey + eh + 8), legPaint);
          break;
      }
    }
  }

  void _drawBullets(Canvas canvas) {
    final bulletPaint = Paint()..color = engine.currentTheme.bulletColor;
    for (var bullet in engine.bullets) {
      if (!bullet.isAlive) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(bullet.x, bullet.y - 2, 12, 4), const Radius.circular(2)),
        bulletPaint,
      );
    }
  }

  void _drawParticles(Canvas canvas) {
    for (var particle in engine.particles) {
      final particlePaint = Paint()..color = particle.color.withOpacity(particle.life);
      canvas.drawCircle(Offset(particle.x, particle.y), particle.size, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) {
    return true;
  }
}


*/

///////////////////////////////////////////////////////
///
///
///
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await EasyLocalization.ensureInitialized();

  await ApiConfig.load();

  await RealtimeService.instance.init();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      saveLocale: true,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    RealtimeService.instance.onNotification = (data) {
      final title = data is Map
          ? (data['title'] ?? 'Notification')
          : 'Notification';

      final body = data is Map ? (data['body'] ?? '') : '';

      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text(
            body.isNotEmpty ? '$title: $body' : title,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.black87,
          duration: const Duration(seconds: 3),
        ),
      );
    };

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SignUpScreenState()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DownloadManagerProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CourseChatState()),
        ChangeNotifierProvider(create: (_) => MyCoursesProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,

            scaffoldMessengerKey: scaffoldMessengerKey,

            // EasyLocalization
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,

            home: const IpConfigScreen(),

            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,
          );
        },
      ),
    );
  }
}
