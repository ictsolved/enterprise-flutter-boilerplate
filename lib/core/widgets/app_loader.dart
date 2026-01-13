import 'dart:math';

import 'package:flutter/material.dart';

enum AppLoaderSize { small, medium, large }

enum AppLoaderType { circular, linear, spinningDots, bouncingDots }

class AppLoader extends StatelessWidget {
  final AppLoaderType type;
  final AppLoaderSize size;
  final Color? color;
  final double? strokeWidth;
  final String? message;
  final TextStyle? messageStyle;

  const AppLoader({
    super.key,
    this.type = AppLoaderType.circular,
    this.size = AppLoaderSize.medium,
    this.color,
    this.strokeWidth,
    this.message,
    this.messageStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loaderColor = color ?? theme.colorScheme.primary;
    final loaderSize = _getSize();

    Widget loader;
    switch (type) {
      case AppLoaderType.circular:
        loader = CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(loaderColor),
          strokeWidth: strokeWidth ?? _getStrokeWidth(),
        );
        break;

      case AppLoaderType.linear:
        loader = LinearProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(loaderColor),
          backgroundColor: loaderColor.withValues(alpha: 0.2),
        );
        break;

      case AppLoaderType.spinningDots:
        loader = _SpinningDotsLoader(color: loaderColor, size: loaderSize);
        break;

      case AppLoaderType.bouncingDots:
        loader = _BouncingDotsLoader(color: loaderColor, size: loaderSize);
        break;
    }

    if (message != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: type == AppLoaderType.linear ? double.infinity : loaderSize,
            height: type == AppLoaderType.linear ? 4 : loaderSize,
            child: loader,
          ),
          const SizedBox(height: 12),
          Text(
            message!,
            style:
                messageStyle ??
                theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return SizedBox(
      width: type == AppLoaderType.linear ? double.infinity : loaderSize,
      height: type == AppLoaderType.linear ? 4 : loaderSize,
      child: loader,
    );
  }

  double _getSize() {
    switch (size) {
      case AppLoaderSize.small:
        return 20;
      case AppLoaderSize.medium:
        return 32;
      case AppLoaderSize.large:
        return 48;
    }
  }

  double _getStrokeWidth() {
    switch (size) {
      case AppLoaderSize.small:
        return 2;
      case AppLoaderSize.medium:
        return 3;
      case AppLoaderSize.large:
        return 4;
    }
  }
}

class _SpinningDotsLoader extends StatefulWidget {
  final Color color;
  final double size;

  const _SpinningDotsLoader({required this.color, required this.size});

  @override
  State<_SpinningDotsLoader> createState() => _SpinningDotsLoaderState();
}

class _SpinningDotsLoaderState extends State<_SpinningDotsLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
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
        return Transform.rotate(
          angle: _controller.value * 2 * 3.14159,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: _SpinningDotsPainter(
              color: widget.color,
              progress: _controller.value,
            ),
          ),
        );
      },
    );
  }
}

class _SpinningDotsPainter extends CustomPainter {
  final Color color;
  final double progress;

  _SpinningDotsPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (int i = 0; i < 8; i++) {
      final angle = (i * 45 * 3.14159 / 180) + (progress * 2 * 3.14159);
      final x = center.dx + radius * 0.7 * cos(angle);
      final y = center.dy + radius * 0.7 * sin(angle);
      final opacity = ((i / 8) + progress) % 1.0;

      canvas.drawCircle(
        Offset(x, y),
        size.width / 20,
        paint..color = color.withValues(alpha: opacity),
      );
    }
  }

  @override
  bool shouldRepaint(_SpinningDotsPainter oldDelegate) => true;
}

class _BouncingDotsLoader extends StatefulWidget {
  final Color color;
  final double size;

  const _BouncingDotsLoader({required this.color, required this.size});

  @override
  State<_BouncingDotsLoader> createState() => _BouncingDotsLoaderState();
}

class _BouncingDotsLoaderState extends State<_BouncingDotsLoader>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (index) {
      return AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      );
    });

    _animations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0,
        end: 1,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));
    }).toList();

    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 200), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              child: Transform.translate(
                offset: Offset(0, -_animations[index].value * 10),
                child: Container(
                  width: widget.size / 6,
                  height: widget.size / 6,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
