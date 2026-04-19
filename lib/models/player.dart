import 'dart:math';
import 'dart:ui';

class Player {
  double x;
  double y;
  double width;
  double height;
  double speed;
  int health;
  bool isInvincible;
  int weaponLevel; // 武器等级 1-3

  Player({
    required this.x,
    required this.y,
    this.width = 50,
    this.height = 50,
    this.speed = 5,
    this.health = 3,
    this.isInvincible = false,
    this.weaponLevel = 1,
  });

  void moveLeft() {
    x = max(x - speed, 0);
  }

  void moveRight(double screenWidth) {
    x = min(x + speed, screenWidth - width);
  }

  void moveUp() {
    y = max(y - speed, 0);
  }

  void moveDown(double screenHeight) {
    y = min(y + speed, screenHeight - height);
  }

  Rect getRect() {
    return Rect.fromLTWH(x, y, width, height);
  }
}

class Bullet {
  double x;
  double y;
  double width;
  double height;
  double speed;
  bool isEnemyBullet;
  double damage;
  double? angle; // 散弹的角度偏移

  Bullet({
    required this.x,
    required this.y,
    this.width = 4,
    this.height = 15,
    this.speed = 12, // 加快子弹速度
    this.isEnemyBullet = false,
    this.damage = 1,
    this.angle,
  });

  void update() {
    if (angle != null) {
      // 有角度的子弹（散弹）
      x += sin(angle!) * speed;
      y -= cos(angle!) * speed;
    } else {
      // 直线子弹
      y -= isEnemyBullet ? -speed : speed;
    }
  }

  Rect getRect() {
    return Rect.fromLTWH(x, y, width, height);
  }

  bool isOffScreen(double screenHeight, double screenWidth) {
    return y < -height || y > screenHeight || x < -width || x > screenWidth;
  }
}

class Enemy {
  double x;
  double y;
  double width;
  double height;
  double speed;
  int type;
  int health;
  bool isBoss; // 是否是大型敌机
  double? swayAmplitude; // 摇摆幅度
  double? swayFrequency; // 摇摆频率
  double swayOffset; // 摇摆偏移

  Enemy({
    required this.x,
    required this.y,
    this.width = 40,
    this.height = 40,
    this.speed = 2,
    this.type = 0,
    this.health = 1,
    this.isBoss = false,
    this.swayAmplitude,
    this.swayFrequency,
    this.swayOffset = 0,
  });

  void update(double time) {
    y += speed;

    // 小敌机左右摇摆
    if (!isBoss && swayAmplitude != null && swayFrequency != null) {
      x += sin(time * swayFrequency! + swayOffset) * swayAmplitude!;
    }
  }

  Rect getRect() {
    return Rect.fromLTWH(x, y, width, height);
  }

  bool isOffScreen(double screenHeight) {
    return y > screenHeight;
  }
}

class Explosion {
  double x;
  double y;
  double size;
  int frame;
  int maxFrames;

  Explosion({
    required this.x,
    required this.y,
    this.size = 50,
    this.maxFrames = 10,
  }) : frame = 0;

  void update() {
    frame++;
  }

  bool isFinished() {
    return frame >= maxFrames;
  }
}

// 掉落装备
class PowerUp {
  double x;
  double y;
  double width;
  double height;
  String type; // 装备类型 "upgrade"
  double speed;

  PowerUp({
    required this.x,
    required this.y,
    this.width = 30,
    this.height = 30,
    required this.type,
    this.speed = 2,
  });

  void update() {
    y += speed;
  }

  Rect getRect() {
    return Rect.fromLTWH(x, y, width, height);
  }

  bool isOffScreen(double screenHeight) {
    return y > screenHeight;
  }
}
