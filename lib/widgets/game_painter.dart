import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/player.dart';
import '../managers/game_manager.dart';

class GamePainter extends CustomPainter {
  final GameManager gameManager;
  final Random _random = Random(42);

  GamePainter(this.gameManager);

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制宇宙背景
    drawSpaceBackground(canvas, size);

    // 绘制玩家飞机
    if (gameManager.isPlaying) {
      drawPlayer(canvas, gameManager.player);
    }

    // 绘制子弹（散弹）
    for (var bullet in gameManager.bullets) {
      drawBullet(canvas, bullet);
    }

    // 绘制掉落装备
    for (var powerUp in gameManager.powerUps) {
      drawPowerUp(canvas, powerUp);
    }

    // 绘制敌机
    for (var enemy in gameManager.enemies) {
      drawEnemy(canvas, enemy);
    }

    // 绘制爆炸效果
    for (var explosion in gameManager.explosions) {
      drawExplosion(canvas, explosion);
    }
  }

  void drawSpaceBackground(Canvas canvas, Size size) {
    // 深空渐变背景
    final backgroundPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0B0D1F), // 深蓝黑
              const Color(0xFF1A0A2E), // 深紫
              const Color(0xFF16213E), // 深蓝
              const Color(0xFF0F0F23), // 接近黑色
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      backgroundPaint,
    );

    // 绘制星星
    drawStars(canvas, size);

    // 绘制星云效果
    drawNebula(canvas, size);

    // 绘制行星
    drawPlanets(canvas, size);
  }

  void drawStars(Canvas canvas, Size size) {
    final starPaint = Paint()..color = Colors.white;

    // 使用固定种子确保星星位置固定，但添加闪烁效果
    final time = DateTime.now().millisecond / 1000;

    for (int i = 0; i < 150; i++) {
      final x = _random.nextDouble() * size.width;
      final y = _random.nextDouble() * size.height;
      final baseRadius = _random.nextDouble() * 1.5 + 0.5;

      // 闪烁效果
      final twinkle = sin(time * 5 + i) * 0.3 + 0.7;
      final radius = baseRadius * twinkle;

      // 星星颜色变化
      final starColors = [
        Colors.white,
        Colors.yellow.shade100,
        Colors.blue.shade100,
        Colors.red.shade100,
      ];
      final colorIndex = i % starColors.length;

      starPaint.color = starColors[colorIndex].withAlpha(
        (255 * twinkle).toInt(),
      );
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }
  }

  void drawNebula(Canvas canvas, Size size) {
    // 绘制几个星云区域
    final nebulas = [
      {
        'x': size.width * 0.2,
        'y': size.height * 0.3,
        'color': Colors.purple,
        'radius': 100,
      },
      {
        'x': size.width * 0.7,
        'y': size.height * 0.2,
        'color': Colors.blue,
        'radius': 120,
      },
      {
        'x': size.width * 0.5,
        'y': size.height * 0.6,
        'color': Colors.pink,
        'radius': 80,
      },
      {
        'x': size.width * 0.1,
        'y': size.height * 0.8,
        'color': Colors.cyan,
        'radius': 90,
      },
    ];

    for (var nebula in nebulas) {
      final nebulaPaint =
          Paint()
            ..shader = RadialGradient(
              center: Alignment.center,
              colors: [
                (nebula['color'] as Color).withAlpha(40),
                (nebula['color'] as Color).withAlpha(10),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(nebula['x'] as double, nebula['y'] as double),
                radius: nebula['radius'] as double,
              ),
            )
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);

      canvas.drawCircle(
        Offset(nebula['x'] as double, nebula['y'] as double),
        nebula['radius'] as double,
        nebulaPaint,
      );
    }
  }

  void drawPlanets(Canvas canvas, Size size) {
    // 绘制几个行星
    final planets = [
      {
        'x': size.width * 0.85,
        'y': size.height * 0.15,
        'radius': 35,
        'colors': [Colors.orange.shade300, Colors.red.shade700],
        'hasRing': false,
      },
      {
        'x': size.width * 0.1,
        'y': size.height * 0.4,
        'radius': 25,
        'colors': [Colors.blue.shade300, Colors.blue.shade900],
        'hasRing': true,
      },
      {
        'x': size.width * 0.75,
        'y': size.height * 0.7,
        'radius': 20,
        'colors': [Colors.green.shade300, Colors.teal.shade700],
        'hasRing': false,
      },
      {
        'x': size.width * 0.25,
        'y': size.height * 0.85,
        'radius': 30,
        'colors': [Colors.purple.shade200, Colors.purple.shade800],
        'hasRing': false,
      },
    ];

    for (var planet in planets) {
      final x = planet['x'] as double;
      final y = planet['y'] as double;
      final radius = planet['radius'] as double;
      final colors = planet['colors'] as List<Color>;
      final hasRing = planet['hasRing'] as bool;

      // 行星阴影
      final shadowPaint =
          Paint()
            ..color = Colors.black.withAlpha(100)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(Offset(x + 5, y + 5), radius, shadowPaint);

      // 行星本体
      final planetPaint =
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.3, -0.3),
              colors: [colors[0], colors[1]],
            ).createShader(
              Rect.fromCircle(center: Offset(x, y), radius: radius),
            );

      canvas.drawCircle(Offset(x, y), radius, planetPaint);

      // 行星高光
      final highlightPaint =
          Paint()
            ..color = Colors.white.withAlpha(60)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(
        Offset(x - radius * 0.3, y - radius * 0.3),
        radius * 0.3,
        highlightPaint,
      );

      // 土星环
      if (hasRing) {
        final ringPaint =
            Paint()
              ..color = Colors.orange.shade200.withAlpha(100)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4;

        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(x, y),
            width: radius * 2.8,
            height: radius * 0.8,
          ),
          ringPaint,
        );
      }
    }
  }

  void drawPlayer(Canvas canvas, Player player) {
    final x = player.x;
    final y = player.y;
    final w = player.width;
    final h = player.height;
    final centerX = x + w / 2;

    if (player.isInvincible) {
      canvas.saveLayer(null, Paint());
    }

    // 引擎火焰
    final time = DateTime.now().millisecond / 1000;
    final flameHeight = h * 0.4 + sin(time * 20) * 5;

    final outerFlamePaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.orange.withAlpha(150), Colors.transparent],
          ).createShader(
            Rect.fromLTWH(x + w * 0.2, y + h, w * 0.6, flameHeight),
          );

    final outerFlamePath =
        Path()
          ..moveTo(x + w * 0.3, y + h)
          ..lineTo(x + w * 0.5, y + h + flameHeight)
          ..lineTo(x + w * 0.7, y + h)
          ..close();
    canvas.drawPath(outerFlamePath, outerFlamePaint);

    final innerFlamePaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.yellow, Colors.red],
          ).createShader(
            Rect.fromLTWH(x + w * 0.35, y + h, w * 0.3, flameHeight * 0.7),
          );

    final innerFlamePath =
        Path()
          ..moveTo(x + w * 0.4, y + h)
          ..lineTo(x + w * 0.5, y + h + flameHeight * 0.7)
          ..lineTo(x + w * 0.6, y + h)
          ..close();
    canvas.drawPath(innerFlamePath, innerFlamePaint);

    // 机身
    final bodyPath =
        Path()
          ..moveTo(centerX, y)
          ..quadraticBezierTo(x + w * 0.9, y + h * 0.3, x + w, y + h * 0.7)
          ..quadraticBezierTo(x + w * 0.7, y + h * 0.8, x + w * 0.6, y + h)
          ..lineTo(x + w * 0.4, y + h)
          ..lineTo(x + w * 0.4, y + h * 0.85)
          ..lineTo(x + w * 0.25, y + h * 0.85)
          ..lineTo(x + w * 0.25, y + h * 0.6)
          ..quadraticBezierTo(x + w * 0.1, y + h * 0.5, x, y + h * 0.7)
          ..quadraticBezierTo(x + w * 0.1, y + h * 0.3, centerX, y)
          ..close();

    final bodyGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.blue.shade300,
        Colors.blue.shade600,
        Colors.blue.shade800,
      ],
    );

    final bodyPaint =
        Paint()
          ..shader = bodyGradient.createShader(Rect.fromLTWH(x, y, w, h))
          ..style = PaintingStyle.fill;

    final bodyBorderPaint =
        Paint()
          ..color = Colors.lightBlueAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(bodyPath, bodyBorderPaint);

    // 驾驶舱
    final cockpitPath =
        Path()
          ..moveTo(centerX, y + h * 0.15)
          ..quadraticBezierTo(
            x + w * 0.65,
            y + h * 0.35,
            x + w * 0.6,
            y + h * 0.5,
          )
          ..quadraticBezierTo(centerX, y + h * 0.55, x + w * 0.4, y + h * 0.5)
          ..quadraticBezierTo(x + w * 0.35, y + h * 0.35, centerX, y + h * 0.15)
          ..close();

    final cockpitGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.cyan.shade200,
        Colors.blue.shade400,
        Colors.blue.shade700,
      ],
    );

    final cockpitPaint =
        Paint()
          ..shader = cockpitGradient.createShader(
            Rect.fromLTWH(x + w * 0.35, y + h * 0.15, w * 0.3, h * 0.4),
          )
          ..style = PaintingStyle.fill;

    canvas.drawPath(cockpitPath, cockpitPaint);

    // 机翼
    final wingPath =
        Path()
          ..moveTo(centerX, y + h * 0.45)
          ..lineTo(x - w * 0.15, y + h * 0.95)
          ..lineTo(x + w * 0.05, y + h * 0.9)
          ..lineTo(centerX, y + h * 0.65)
          ..lineTo(x + w * 0.95, y + h * 0.9)
          ..lineTo(x + w * 1.15, y + h * 0.95)
          ..close();

    final wingGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.blue.shade500,
        Colors.blue.shade700,
        Colors.indigo.shade800,
      ],
    );

    final wingPaint =
        Paint()
          ..shader = wingGradient.createShader(
            Rect.fromLTWH(x - w * 0.15, y + h * 0.45, w * 1.3, h * 0.5),
          )
          ..style = PaintingStyle.fill;

    canvas.drawPath(wingPath, wingPaint);

    // 引擎
    final intakePaint =
        Paint()
          ..color = Colors.grey.shade800
          ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(x + w * 0.25, y + h * 0.72),
      w * 0.08,
      intakePaint,
    );
    canvas.drawCircle(
      Offset(x + w * 0.75, y + h * 0.72),
      w * 0.08,
      intakePaint,
    );

    final engineGlowPaint =
        Paint()
          ..color = Colors.cyan.withAlpha(100)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(
      Offset(x + w * 0.25, y + h * 0.72),
      w * 0.12,
      engineGlowPaint,
    );
    canvas.drawCircle(
      Offset(x + w * 0.75, y + h * 0.72),
      w * 0.12,
      engineGlowPaint,
    );

    if (player.isInvincible) {
      canvas.restore();
    }
  }

  void drawBullet(Canvas canvas, Bullet bullet) {
    final centerX = bullet.x + bullet.width / 2;

    // 散弹 - 锥形能量弹
    final bulletGradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [
        Colors.orange.shade200,
        Colors.orange.shade400,
        Colors.red.shade600,
        Colors.transparent,
      ],
    );

    final bulletPaint =
        Paint()
          ..shader = bulletGradient.createShader(
            Rect.fromLTWH(bullet.x, bullet.y, bullet.width, bullet.height),
          )
          ..style = PaintingStyle.fill;

    final bulletPath =
        Path()
          ..moveTo(centerX, bullet.y)
          ..lineTo(bullet.x + bullet.width, bullet.y + bullet.height * 0.8)
          ..lineTo(centerX, bullet.y + bullet.height)
          ..lineTo(bullet.x, bullet.y + bullet.height * 0.8)
          ..close();

    canvas.drawPath(bulletPath, bulletPaint);

    // 核心高亮
    final corePaint =
        Paint()
          ..color = Colors.yellow
          ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(centerX, bullet.y + bullet.height * 0.4),
      bullet.width * 0.2,
      corePaint,
    );
  }

  void drawPowerUp(Canvas canvas, PowerUp powerUp) {
    final x = powerUp.x;
    final y = powerUp.y;
    final w = powerUp.width;
    final h = powerUp.height;
    final centerX = x + w / 2;
    final centerY = y + h / 2;

    // 装备光晕
    final glowPaint =
        Paint()
          ..color = Colors.orange.withAlpha(100)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawCircle(Offset(centerX, centerY), w * 0.6, glowPaint);

    // 装备容器
    final containerGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Colors.orange.shade300, Colors.orange.shade700],
    );

    final containerPaint =
        Paint()
          ..shader = containerGradient.createShader(Rect.fromLTWH(x, y, w, h))
          ..style = PaintingStyle.fill;

    final rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      const Radius.circular(8),
    );
    canvas.drawRRect(rRect, containerPaint);

    // 边框
    final borderPaint =
        Paint()
          ..color = Colors.orange.shade100
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    canvas.drawRRect(rRect, borderPaint);

    // 升级图标 - 向上的箭头
    final iconPaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
    final iconPath =
        Path()
          ..moveTo(centerX, centerY - h * 0.25)
          ..lineTo(centerX + w * 0.2, centerY)
          ..lineTo(centerX + w * 0.1, centerY)
          ..lineTo(centerX + w * 0.1, centerY + h * 0.2)
          ..lineTo(centerX - w * 0.1, centerY + h * 0.2)
          ..lineTo(centerX - w * 0.1, centerY)
          ..lineTo(centerX - w * 0.2, centerY)
          ..close();
    canvas.drawPath(iconPath, iconPaint);

    // 旋转装饰
    final time = DateTime.now().millisecond / 1000;
    final rotation = time * 2;
    final decorPaint =
        Paint()
          ..color = Colors.white.withAlpha(150)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final angle = rotation + i * pi / 2;
      final startX = centerX + cos(angle) * w * 0.4;
      final startY = centerY + sin(angle) * h * 0.4;
      final endX = centerX + cos(angle) * w * 0.5;
      final endY = centerY + sin(angle) * h * 0.5;

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), decorPaint);
    }
  }

  void drawEnemy(Canvas canvas, Enemy enemy) {
    final x = enemy.x;
    final y = enemy.y;
    final w = enemy.width;
    final h = enemy.height;
    final centerX = x + w / 2;

    if (enemy.isBoss) {
      drawBoss(canvas, enemy);
      return;
    }

    List<Color> bodyColors;
    List<Color> accentColors;
    Color glowColor;
    Color coreColor;

    switch (enemy.type) {
      case 1:
        bodyColors = [
          Colors.red.shade400,
          Colors.red.shade700,
          Colors.red.shade900,
        ];
        accentColors = [Colors.orange.shade300, Colors.red.shade400];
        glowColor = Colors.red.withAlpha(100);
        coreColor = Colors.orange;
        break;
      case 2:
        bodyColors = [
          Colors.purple.shade400,
          Colors.purple.shade700,
          Colors.purple.shade900,
        ];
        accentColors = [Colors.purple.shade300, Colors.deepPurple.shade400];
        glowColor = Colors.purple.withAlpha(100);
        coreColor = Colors.pinkAccent;
        break;
      default:
        bodyColors = [
          Colors.green.shade400,
          Colors.green.shade700,
          Colors.green.shade900,
        ];
        accentColors = [Colors.lightGreen.shade300, Colors.green.shade400];
        glowColor = Colors.green.withAlpha(100);
        coreColor = Colors.yellow;
    }

    // 引擎火焰
    final flamePaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.transparent, glowColor],
          ).createShader(
            Rect.fromLTWH(x + w * 0.2, y - h * 0.3, w * 0.6, h * 0.3),
          );

    final flamePath =
        Path()
          ..moveTo(x + w * 0.3, y)
          ..lineTo(centerX, y - h * 0.25 - Random().nextDouble() * 8)
          ..lineTo(x + w * 0.7, y)
          ..close();
    canvas.drawPath(flamePath, flamePaint);

    // 主机身
    final bodyPath =
        Path()
          ..moveTo(centerX, y + h)
          ..quadraticBezierTo(
            x + w * 0.1,
            y + h * 0.6,
            x + w * 0.15,
            y + h * 0.3,
          )
          ..quadraticBezierTo(x + w * 0.1, y, centerX, y + h * 0.1)
          ..quadraticBezierTo(x + w * 0.9, y, x + w * 0.85, y + h * 0.3)
          ..quadraticBezierTo(x + w * 0.9, y + h * 0.6, centerX, y + h)
          ..close();

    final bodyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: bodyColors,
    );

    final bodyPaint =
        Paint()
          ..shader = bodyGradient.createShader(Rect.fromLTWH(x, y, w, h))
          ..style = PaintingStyle.fill;

    final borderPaint =
        Paint()
          ..color = accentColors[0]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(bodyPath, borderPaint);

    // 侧翼
    final wingPath =
        Path()
          ..moveTo(x + w * 0.1, y + h * 0.5)
          ..lineTo(x - w * 0.1, y + h * 0.3)
          ..lineTo(x + w * 0.05, y + h * 0.6)
          ..lineTo(centerX, y + h * 0.8)
          ..lineTo(x + w * 0.95, y + h * 0.6)
          ..lineTo(x + w * 1.1, y + h * 0.3)
          ..lineTo(x + w * 0.9, y + h * 0.5)
          ..close();

    final wingPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [bodyColors[1], bodyColors[2]],
          ).createShader(
            Rect.fromLTWH(x - w * 0.1, y + h * 0.3, w * 1.2, h * 0.5),
          )
          ..style = PaintingStyle.fill;

    canvas.drawPath(wingPath, wingPaint);
    canvas.drawPath(wingPath, borderPaint);

    // 驾驶舱
    final cockpitPath =
        Path()
          ..moveTo(centerX, y + h * 0.25)
          ..quadraticBezierTo(
            x + w * 0.7,
            y + h * 0.4,
            x + w * 0.65,
            y + h * 0.55,
          )
          ..quadraticBezierTo(centerX, y + h * 0.65, x + w * 0.35, y + h * 0.55)
          ..quadraticBezierTo(x + w * 0.3, y + h * 0.4, centerX, y + h * 0.25)
          ..close();

    final cockpitGradient = RadialGradient(
      center: Alignment.center,
      colors: [coreColor, Colors.black],
    );

    final cockpitPaint =
        Paint()
          ..shader = cockpitGradient.createShader(
            Rect.fromLTWH(x + w * 0.35, y + h * 0.25, w * 0.3, h * 0.4),
          )
          ..style = PaintingStyle.fill;

    canvas.drawPath(cockpitPath, cockpitPaint);

    final cockpitGlowPaint =
        Paint()
          ..color = coreColor.withAlpha(150)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawPath(cockpitPath, cockpitGlowPaint);

    // 快速敌机尾迹
    if (enemy.type == 1) {
      final trailPaint =
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.red.withAlpha(80), Colors.transparent],
            ).createShader(Rect.fromLTWH(x, y - h * 0.2, w, h * 0.2));

      final trailPath =
          Path()
            ..moveTo(x + w * 0.3, y)
            ..lineTo(centerX, y - h * 0.15)
            ..lineTo(x + w * 0.7, y)
            ..close();

      canvas.drawPath(trailPath, trailPaint);
    }
  }

  void drawBoss(Canvas canvas, Enemy boss) {
    final x = boss.x;
    final y = boss.y;
    final w = boss.width;
    final h = boss.height;
    final centerX = x + w / 2;

    // Boss特有的巨大外形
    final time = DateTime.now().millisecond / 1000;

    // 能量场
    final fieldPaint =
        Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            colors: [
              Colors.red.withAlpha(50),
              Colors.orange.withAlpha(30),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(centerX, y + h / 2),
              radius: w * 0.8,
            ),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

    canvas.drawCircle(Offset(centerX, y + h / 2), w * 0.8, fieldPaint);

    // 主体 - 重型战舰
    final bodyPath =
        Path()
          ..moveTo(centerX, y)
          ..lineTo(x + w * 0.9, y + h * 0.2)
          ..lineTo(x + w, y + h * 0.6)
          ..lineTo(x + w * 0.8, y + h)
          ..lineTo(x + w * 0.2, y + h)
          ..lineTo(x, y + h * 0.6)
          ..lineTo(x + w * 0.1, y + h * 0.2)
          ..close();

    final bodyGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.grey.shade600,
        Colors.grey.shade800,
        Colors.red.shade900,
        Colors.grey.shade800,
      ],
    );

    final bodyPaint =
        Paint()
          ..shader = bodyGradient.createShader(Rect.fromLTWH(x, y, w, h))
          ..style = PaintingStyle.fill;

    final borderPaint =
        Paint()
          ..color = Colors.red.shade400
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;

    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(bodyPath, borderPaint);

    // 装甲板
    for (int i = 0; i < 3; i++) {
      final plateY = y + h * 0.25 + i * h * 0.25;
      final platePaint =
          Paint()
            ..color = Colors.grey.shade700
            ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromLTWH(x + w * 0.15, plateY, w * 0.7, h * 0.15),
        platePaint,
      );

      // 铆钉
      final rivetPaint = Paint()..color = Colors.grey.shade500;
      for (int j = 0; j < 4; j++) {
        canvas.drawCircle(
          Offset(x + w * 0.2 + j * w * 0.2, plateY + h * 0.075),
          3,
          rivetPaint,
        );
      }
    }

    // 核心 - 脉动效果
    final pulse = sin(time * 5) * 0.2 + 0.8;
    final coreRadius = w * 0.2 * pulse;

    final corePaint =
        Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            colors: [Colors.yellow, Colors.orange, Colors.red],
          ).createShader(
            Rect.fromCircle(
              center: Offset(centerX, y + h * 0.4),
              radius: coreRadius,
            ),
          );

    canvas.drawCircle(Offset(centerX, y + h * 0.4), coreRadius, corePaint);

    // 核心光晕
    final coreGlowPaint =
        Paint()
          ..color = Colors.orange.withAlpha(150)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawCircle(
      Offset(centerX, y + h * 0.4),
      coreRadius * 1.5,
      coreGlowPaint,
    );

    // 侧炮
    final cannonPaint =
        Paint()
          ..color = Colors.grey.shade600
          ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(x - w * 0.1, y + h * 0.3, w * 0.15, h * 0.4),
      cannonPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(x + w * 0.95, y + h * 0.3, w * 0.15, h * 0.4),
      cannonPaint,
    );

    // 炮口发光
    final muzzlePaint =
        Paint()
          ..color = Colors.red.withAlpha(200)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    canvas.drawCircle(Offset(x - w * 0.025, y + h * 0.5), 6, muzzlePaint);
    canvas.drawCircle(Offset(x + w * 1.025, y + h * 0.5), 6, muzzlePaint);
  }

  void drawExplosion(Canvas canvas, Explosion explosion) {
    final progress = explosion.frame / explosion.maxFrames;
    final maxRadius = explosion.size / 2;
    final currentRadius = maxRadius * progress;

    final outerPaint =
        Paint()
          ..color = Colors.orange.withAlpha((255 * (1 - progress)).toInt())
          ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(explosion.x, explosion.y),
      currentRadius,
      outerPaint,
    );

    final innerPaint =
        Paint()
          ..color = Colors.yellow.withAlpha((255 * (1 - progress)).toInt())
          ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(explosion.x, explosion.y),
      currentRadius * 0.6,
      innerPaint,
    );

    final random = Random(explosion.frame);
    final sparkPaint =
        Paint()
          ..color = Colors.red.withAlpha((255 * (1 - progress)).toInt())
          ..strokeWidth = 2;

    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * pi + random.nextDouble() * 0.5;
      final sparkLength = currentRadius * (0.8 + random.nextDouble() * 0.4);

      canvas.drawLine(
        Offset(explosion.x, explosion.y),
        Offset(
          explosion.x + cos(angle) * sparkLength,
          explosion.y + sin(angle) * sparkLength,
        ),
        sparkPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
