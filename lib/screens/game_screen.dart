import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../managers/game_manager.dart';
import '../widgets/game_painter.dart';
import '../models/player.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameManager gameManager;
  bool isInitialized = false;

  // iPhone 17 Pro 尺寸 (逻辑像素)
  static const double iphone17ProWidth = 402;
  static const double iphone17ProHeight = 874;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeGame();
    });
  }

  void _initializeGame() {
    gameManager = GameManager(
      screenWidth: iphone17ProWidth,
      screenHeight: iphone17ProHeight,
    );
    gameManager.onUpdate = () {
      if (mounted) setState(() {});
    };
    gameManager.onGameOver = () {
      _showGameOverDialog();
    };
    setState(() {
      isInitialized = true;
    });
  }

  void _showGameOverDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.black87,
            title: const Text(
              '游戏结束',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '最终得分: ${gameManager.score}',
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '到达等级: ${gameManager.level}',
                  style: const TextStyle(color: Colors.white70, fontSize: 18),
                ),
              ],
            ),
            actions: [
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    gameManager.startGame();
                  },
                  icon: const Icon(Icons.replay),
                  label: const Text('重新开始'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    gameManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: RawKeyboardListener(
        focusNode: FocusNode(),
        autofocus: true,
        onKey: (event) {
          if (event is RawKeyDownEvent) {
            if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              gameManager.movePlayerLeft();
            } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
              gameManager.movePlayerRight();
            } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
              gameManager.movePlayerUp();
            } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              gameManager.movePlayerDown();
            } else if (event.logicalKey == LogicalKeyboardKey.space) {
              if (!gameManager.isPlaying) {
                gameManager.startGame();
              }
            }
          }
        },
        child: Center(
          child: Container(
            width: iphone17ProWidth,
            height: iphone17ProHeight,
            color: Colors.black,
            child: GestureDetector(
              onTapDown: (details) {
                if (!gameManager.isPlaying && !gameManager.isGameOver) {
                  gameManager.startGame();
                }
              },
              onPanUpdate: (details) {
                if (gameManager.isPlaying && !gameManager.isPaused) {
                  // 飞机跟随手指位置，实现全屏流畅移动
                  final localPos = details.localPosition;
                  gameManager.player.x =
                      localPos.dx - gameManager.player.width / 2;
                  gameManager.player.y =
                      localPos.dy - gameManager.player.height / 2;

                  // 边界限制
                  gameManager.player.x = gameManager.player.x.clamp(
                    0,
                    iphone17ProWidth - gameManager.player.width,
                  );
                  gameManager.player.y = gameManager.player.y.clamp(
                    0,
                    iphone17ProHeight - gameManager.player.height,
                  );

                  setState(() {});
                }
              },
              child:
                  !isInitialized
                      ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.blue),
                            SizedBox(height: 20),
                            Text(
                              '加载中...',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      )
                      : Stack(
                        children: [
                          // 游戏画面
                          CustomPaint(
                            size: Size(iphone17ProWidth, iphone17ProHeight),
                            painter: GamePainter(gameManager),
                          ),

                          // HUD 界面
                          _buildHUD(),

                          // 开始/暂停界面
                          if (!gameManager.isPlaying && !gameManager.isGameOver)
                            _buildStartScreen(),

                          // 暂停按钮
                          if (gameManager.isPlaying)
                            Positioned(
                              top: 40,
                              right: 20,
                              child: GestureDetector(
                                onTap: () => gameManager.pauseGame(),
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(25),
                                    border: Border.all(
                                      color: Colors.white54,
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    gameManager.isPaused
                                        ? Icons.play_arrow
                                        : Icons.pause,
                                    color: Colors.white,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ),

                          // 暂停遮罩
                          if (gameManager.isPaused)
                            Container(
                              color: Colors.black54,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      '游戏暂停',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 30),
                                    ElevatedButton.icon(
                                      onPressed: () => gameManager.pauseGame(),
                                      icon: const Icon(Icons.play_arrow),
                                      label: const Text('继续游戏'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 40,
                                          vertical: 15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHUD() {
    return Positioned(
      top: 40,
      left: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 分数
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.yellow, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, color: Colors.yellow, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${gameManager.score}',
                  style: const TextStyle(
                    color: Colors.yellow,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 等级
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.cyan, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.upgrade, color: Colors.cyan, size: 20),
                const SizedBox(width: 8),
                Text(
                  '等级 ${gameManager.level}',
                  style: const TextStyle(
                    color: Colors.cyan,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 武器等级
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.scatter_plot, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Text(
                  '散弹 Lv.${gameManager.player.weaponLevel}',
                  style: const TextStyle(
                    color: Colors.orange,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 生命值
          Row(
            children: List.generate(
              gameManager.player.health,
              (index) => const Padding(
                padding: EdgeInsets.only(right: 5),
                child: Icon(Icons.favorite, color: Colors.red, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartScreen() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 游戏标题
            const Text(
              '✈️ 打飞机',
              style: TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.blue,
                    blurRadius: 10,
                    offset: Offset(0, 0),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 副标题
            Text(
              '经典射击游戏',
              style: TextStyle(
                color: Colors.blue.shade300,
                fontSize: 20,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 60),

            // 开始按钮
            ElevatedButton.icon(
              onPressed: () => gameManager.startGame(),
              icon: const Icon(Icons.play_arrow, size: 30),
              label: const Text('开始游戏', style: TextStyle(fontSize: 24)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // 操作说明
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                children: [
                  _buildControlHint(Icons.touch_app, '左右滑动移动飞机'),
                  const SizedBox(height: 10),
                  _buildControlHint(Icons.keyboard_arrow_left, '← → 键移动'),
                  const SizedBox(height: 10),
                  _buildControlHint(Icons.flash_on, '自动射击，躲避敌机'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlHint(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 16)),
      ],
    );
  }
}
