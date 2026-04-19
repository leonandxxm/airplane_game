import 'dart:async';
import 'dart:math';
import 'dart:ui';
import '../models/player.dart';

class GameManager {
  // 游戏状态
  bool isPlaying = false;
  bool isPaused = false;
  bool isGameOver = false;
  int score = 0;
  int level = 1;
  double screenWidth = 0;
  double screenHeight = 0;

  // 游戏对象
  late Player player;
  List<Bullet> bullets = [];
  List<Enemy> enemies = [];
  List<Explosion> explosions = [];
  List<PowerUp> powerUps = []; // 掉落装备

  // 定时器
  Timer? gameLoopTimer;
  Timer? enemySpawnTimer;
  Timer? shootTimer;
  Timer? bossSpawnTimer;

  // 难度设置
  int enemySpawnInterval = 800; // 加快敌机生成
  double enemySpeedMultiplier = 1.0;
  int enemyHealthBase = 1;

  // 回调函数
  Function? onUpdate;
  Function? onGameOver;

  GameManager({required this.screenWidth, required this.screenHeight}) {
    initPlayer();
  }

  void initPlayer() {
    player = Player(
      x: screenWidth / 2 - 25,
      y: screenHeight - 100,
      width: 50,
      height: 50,
      speed: screenWidth * 0.015,
      weaponLevel: 1,
    );
  }

  void startGame() {
    isPlaying = true;
    isPaused = false;
    isGameOver = false;
    score = 0;
    level = 1;
    bullets.clear();
    enemies.clear();
    explosions.clear();
    powerUps.clear();
    initPlayer();

    // 恢复默认难度
    enemySpawnInterval = 800;
    enemySpeedMultiplier = 1.0;
    enemyHealthBase = 1;

    // 启动游戏循环
    gameLoopTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!isPaused) {
        update();
      }
    });

    // 启动敌机生成
    startEnemySpawner();

    // 启动Boss生成
    startBossSpawner();

    // 启动自动射击
    startAutoShoot();

    onUpdate?.call();
  }

  void startEnemySpawner() {
    enemySpawnTimer?.cancel();
    enemySpawnTimer = Timer.periodic(
      Duration(milliseconds: enemySpawnInterval),
      (_) {
        if (!isPaused && isPlaying) {
          spawnEnemy();
        }
      },
    );
  }

  void startBossSpawner() {
    bossSpawnTimer?.cancel();
    bossSpawnTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!isPaused && isPlaying) {
        spawnBoss();
      }
    });
  }

  void startAutoShoot() {
    shootTimer?.cancel();
    shootTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!isPaused && isPlaying) {
        shoot();
      }
    });
  }

  void spawnEnemy() {
    final random = Random();
    final enemyType = random.nextInt(3);

    double width = 40;
    double height = 40;
    double speed = 2 * enemySpeedMultiplier;
    int health = enemyHealthBase;

    // 小敌机添加摇摆参数
    double swayAmp = 0;
    double swayFreq = 0;

    switch (enemyType) {
      case 1: // 快速敌机
        width = 35;
        height = 35;
        speed = 4 * enemySpeedMultiplier;
        swayAmp = 2.0;
        swayFreq = 3.0;
        break;
      case 2: // 坦克敌机
        width = 50;
        height = 50;
        speed = 1 * enemySpeedMultiplier;
        health = enemyHealthBase + 1;
        swayAmp = 1.5;
        swayFreq = 2.0;
        break;
      default: // 普通敌机
        swayAmp = 2.5;
        swayFreq = 2.5;
    }

    final enemy = Enemy(
      x: random.nextDouble() * (screenWidth - width),
      y: -height,
      width: width,
      height: height,
      speed: speed,
      type: enemyType,
      health: health,
      isBoss: false,
      swayAmplitude: swayAmp,
      swayFrequency: swayFreq,
      swayOffset: random.nextDouble() * pi * 2,
    );

    enemies.add(enemy);
  }

  void spawnBoss() {
    final random = Random();
    // 大型敌机（Boss）走直线
    final boss = Enemy(
      x: random.nextDouble() * (screenWidth - 80),
      y: -100,
      width: 80,
      height: 80,
      speed: 1 * enemySpeedMultiplier,
      type: 3, // Boss类型
      health: enemyHealthBase + 5,
      isBoss: true,
    );
    enemies.add(boss);
  }

  void shoot() {
    final centerX = player.x + player.width / 2;
    final topY = player.y;
    final level = player.weaponLevel;

    if (level == 1) {
      // Lv1: 单发
      bullets.add(
        Bullet(
          x: centerX - 3,
          y: topY,
          width: 6,
          height: 20,
          speed: 14, // 更快的子弹
          damage: 1,
        ),
      );
    } else if (level == 2) {
      // Lv2: 三发扇形
      for (int i = -1; i <= 1; i++) {
        bullets.add(
          Bullet(
            x: centerX + i * 8 - 3,
            y: topY,
            width: 6,
            height: 20,
            speed: 14,
            angle: i * 0.15,
            damage: 1.5,
          ),
        );
      }
    } else {
      // Lv3: 五发宽扇形
      for (int i = -2; i <= 2; i++) {
        bullets.add(
          Bullet(
            x: centerX + i * 10 - 4,
            y: topY,
            width: 8,
            height: 25,
            speed: 14,
            angle: i * 0.2,
            damage: 2,
          ),
        );
      }
    }
  }

  void spawnPowerUp(double x, double y) {
    powerUps.add(PowerUp(x: x, y: y, type: "upgrade"));
  }

  void update() {
    final time = DateTime.now().millisecond / 1000;

    // 更新子弹位置
    for (var bullet in bullets) {
      bullet.update();
    }
    bullets.removeWhere((b) => b.isOffScreen(screenHeight, screenWidth));

    // 更新敌机位置
    for (var enemy in enemies) {
      enemy.update(time);
    }

    // 更新掉落装备
    for (var powerUp in powerUps) {
      powerUp.update();
    }
    powerUps.removeWhere((p) => p.isOffScreen(screenHeight));

    // 检查掉落装备拾取
    for (var powerUp in powerUps.toList()) {
      if (rectsIntersect(powerUp.getRect(), player.getRect())) {
        // 拾取装备，升级武器
        player.weaponLevel = min(3, player.weaponLevel + 1);
        powerUps.remove(powerUp);
      }
    }

    // 检查敌机是否撞到底部或撞到玩家
    for (var enemy in enemies.toList()) {
      if (enemy.isOffScreen(screenHeight)) {
        enemies.remove(enemy);
        score = max(0, score - 10);
        continue;
      }

      // 检查敌机撞到玩家
      if (rectsIntersect(enemy.getRect(), player.getRect())) {
        if (!player.isInvincible) {
          playerHit();
          createExplosion(
            enemy.x + enemy.width / 2,
            enemy.y + enemy.height / 2,
          );
          enemies.remove(enemy);
          continue;
        }
      }
    }

    // 碰撞检测 - 子弹打敌机
    for (var bullet in bullets.toList()) {
      for (var enemy in enemies.toList()) {
        if (rectsIntersect(bullet.getRect(), enemy.getRect())) {
          enemy.health -= bullet.damage.ceil();
          bullets.remove(bullet);

          if (enemy.health <= 0) {
            createExplosion(
              enemy.x + enemy.width / 2,
              enemy.y + enemy.height / 2,
            );

            // Boss掉落装备
            if (enemy.isBoss) {
              spawnPowerUp(
                enemy.x + enemy.width / 2,
                enemy.y + enemy.height / 2,
              );
              score += 50;
            } else {
              score += 10 + (enemy.type * 5);
            }

            enemies.remove(enemy);
          }
          break;
        }
      }
    }

    // 更新爆炸动画
    for (var explosion in explosions.toList()) {
      explosion.update();
      if (explosion.isFinished()) {
        explosions.remove(explosion);
      }
    }

    // 升级检查
    checkLevelUp();

    onUpdate?.call();
  }

  bool rectsIntersect(Rect a, Rect b) {
    return a.left < b.right &&
        a.right > b.left &&
        a.top < b.bottom &&
        a.bottom > b.top;
  }

  void playerHit() {
    player.health--;
    if (player.health <= 0) {
      gameOver();
    } else {
      player.isInvincible = true;
      Future.delayed(const Duration(seconds: 2), () {
        player.isInvincible = false;
        onUpdate?.call();
      });
    }
  }

  void createExplosion(double x, double y) {
    explosions.add(Explosion(x: x, y: y));
  }

  void checkLevelUp() {
    final newLevel = (score ~/ 100) + 1;
    if (newLevel > level) {
      level = newLevel;
      enemySpawnInterval = max(400, enemySpawnInterval - 50); // 更快生成
      enemySpeedMultiplier += 0.1;
      if (level % 3 == 0) {
        enemyHealthBase++;
      }
      startEnemySpawner();
    }
  }

  void gameOver() {
    isPlaying = false;
    isGameOver = true;
    gameLoopTimer?.cancel();
    enemySpawnTimer?.cancel();
    bossSpawnTimer?.cancel();
    shootTimer?.cancel();
    onGameOver?.call();
  }

  void pauseGame() {
    isPaused = !isPaused;
    onUpdate?.call();
  }

  void movePlayerLeft() {
    if (isPlaying && !isPaused) {
      player.moveLeft();
      onUpdate?.call();
    }
  }

  void movePlayerRight() {
    if (isPlaying && !isPaused) {
      player.moveRight(screenWidth);
      onUpdate?.call();
    }
  }

  void movePlayerUp() {
    if (isPlaying && !isPaused) {
      player.moveUp();
      onUpdate?.call();
    }
  }

  void movePlayerDown() {
    if (isPlaying && !isPaused) {
      player.moveDown(screenHeight);
      onUpdate?.call();
    }
  }

  void dispose() {
    gameLoopTimer?.cancel();
    enemySpawnTimer?.cancel();
    bossSpawnTimer?.cancel();
    shootTimer?.cancel();
  }
}
