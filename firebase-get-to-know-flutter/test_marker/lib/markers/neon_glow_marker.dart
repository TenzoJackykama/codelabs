import 'dart:math' as math;

import 'package:flutter/material.dart';

class NeonGlowMarker extends StatefulWidget {
  const NeonGlowMarker({
    super.key,
    this.size = 96,
    this.color = const Color(0xFF00E5FF),
    this.innerColor = const Color(0xFF102036),
    this.icon = Icons.place_rounded,
    this.duration = const Duration(milliseconds: 1400),
  });

  final double size;
  final Color color;
  final Color innerColor;
  final IconData icon;
  final Duration duration;

  @override
  State<NeonGlowMarker> createState() => _NeonGlowMarkerState();
}

class _NeonGlowMarkerState extends State<NeonGlowMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat();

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
        final pulse = (math.sin(_controller.value * math.pi * 2) + 1) / 2;
        final haloScale = 1 + (pulse * 0.35);
        final haloOpacity = 0.2 + (pulse * 0.45);

        return SizedBox(
          width: widget.size * 1.8,
          height: widget.size * 1.8,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: haloScale,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withValues(alpha: haloOpacity),
                        blurRadius: widget.size * 0.45,
                        spreadRadius: widget.size * 0.12,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: widget.size * 0.8,
                height: widget.size * 0.8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.95),
                      widget.color.withValues(alpha: 0.95),
                    ],
                    stops: const [0.18, 1],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withValues(alpha: 0.9),
                      blurRadius: 22,
                    ),
                  ],
                ),
                child: Container(
                  margin: EdgeInsets.all(widget.size * 0.12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.innerColor,
                    border: Border.all(
                      color: widget.color.withValues(alpha: 0.7),
                      width: widget.size * 0.04,
                    ),
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.color,
                    size: widget.size * 0.35,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

