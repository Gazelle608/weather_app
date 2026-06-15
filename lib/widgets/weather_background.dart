import 'package:flutter/material.dart';
import 'dart:math';

class WeatherBackground extends StatelessWidget {
  final String weatherCondition;
  final Widget child;

  const WeatherBackground({
    super.key,
    required this.weatherCondition,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: _getGradient(),
      ),
      child: Stack(
        children: [
          // Animated weather effects
          ..._getWeatherEffects(),
          // Main content
          child,
        ],
      ),
    );
  }

  Gradient _getGradient() {
    switch (weatherCondition.toLowerCase()) {
      case 'clear':
      case 'sunny':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A90E2), Color(0xFF87CEEB)],
        );
      case 'clouds':
      case 'cloudy':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF757F9A), Color(0xFFD7DDE8)],
        );
      case 'rain':
      case 'drizzle':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2C3E50), Color(0xFF4A5568)],
        );
      case 'thunderstorm':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1a1a2e), Color(0xFF16213e)],
        );
      case 'snow':
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE0EAF5), Color(0xFFCFDEF3)],
        );
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
        );
    }
  }

  List<Widget> _getWeatherEffects() {
    switch (weatherCondition.toLowerCase()) {
      case 'rain':
        return [const RainAnimation()];
      case 'snow':
        return [const SimpleSnowAnimation()];
      case 'clear':
      case 'sunny':
        return [const SunAnimation()];
      case 'clouds':
        return [const CloudAnimation()];
      case 'thunderstorm':
        return [const LightningAnimation()];
      default:
        return [];
    }
  }
}

// Rain animation
class RainAnimation extends StatefulWidget {
  const RainAnimation({super.key});

  @override
  State<RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<RainAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<RainDrop> _drops = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    // Create rain drops
    for (int i = 0; i < 100; i++) {
      _drops.add(RainDrop(
        startX: Random().nextDouble(),
        speed: 0.5 + Random().nextDouble() * 1.5,
        length: 10 + Random().nextDouble() * 20,
      ));
    }

    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: RainPainter(_drops, _controller.value),
      size: Size.infinite,
    );
  }
}

class RainDrop {
  final double startX;
  final double speed;
  final double length;

  RainDrop({required this.startX, required this.speed, required this.length});
}

class RainPainter extends CustomPainter {
  final List<RainDrop> drops;
  final double progress;

  RainPainter(this.drops, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 2;

    for (var drop in drops) {
      final y = (progress * drop.speed) % size.height;
      canvas.drawLine(
        Offset(drop.startX * size.width, y),
        Offset(drop.startX * size.width, y + drop.length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Simple Snow Animation
class SimpleSnowAnimation extends StatefulWidget {
  const SimpleSnowAnimation({super.key});

  @override
  State<SimpleSnowAnimation> createState() => _SimpleSnowAnimationState();
}

class _SimpleSnowAnimationState extends State<SimpleSnowAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: SnowPainter(_controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class SnowPainter extends CustomPainter {
  final double progress;
  final List<Snowflake> flakes = [];

  SnowPainter(this.progress) {
    for (int i = 0; i < 50; i++) {
      flakes.add(Snowflake(
        x: Random().nextDouble(),
        speed: 0.2 + Random().nextDouble() * 0.8,
      ));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    for (var flake in flakes) {
      final y = (progress * flake.speed) % size.height;
      canvas.drawCircle(
        Offset(flake.x * size.width, y),
        3,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class Snowflake {
  final double x;
  final double speed;

  Snowflake({required this.x, required this.speed});
}

// Sun Animation
class SunAnimation extends StatelessWidget {
  const SunAnimation({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 50,
      right: 20,
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: 2 * pi),
        duration: const Duration(seconds: 10),
        builder: (context, value, child) {
          return Transform.rotate(
            angle: value,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.yellow.withValues(alpha: 0.8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.yellow.withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Cloud Animation
class CloudAnimation extends StatefulWidget {
  const CloudAnimation({super.key});

  @override
  State<CloudAnimation> createState() => _CloudAnimationState();
}

class _CloudAnimationState extends State<CloudAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: -100 + (_controller.value * 500),
          top: 50,
          child: Opacity(
            opacity: 0.3,
            child: Container(
              width: 200,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Lightning Animation
class LightningAnimation extends StatefulWidget {
  const LightningAnimation({super.key});

  @override
  State<LightningAnimation> createState() => _LightningAnimationState();
}

class _LightningAnimationState extends State<LightningAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _showLightning = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _controller.addListener(() {
      if (_controller.value > 0.95 && !_showLightning) {
        setState(() {
          _showLightning = true;
        });
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            setState(() {
              _showLightning = false;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _showLightning
        ? Container(
      color: Colors.white.withValues(alpha: 0.3),
    )
        : const SizedBox.shrink();
  }
}