import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Visual states for Tijori's signature concentric vault Voice Dial.
enum VoiceDialState { idle, listening, thinking, needsAnswer, saved, micOff }

/// Signature Voice Dial taken from the Tijori logo: concentric thin navy rings,
/// tick marks, and a round centre. The only place the blue-to-saffron gradient
/// flows (per DESIGN.md).
class VoiceDial extends StatefulWidget {
  const VoiceDial({
    super.key,
    required this.state,
    this.size = TijoriSpacing.dialLarge,
    this.onTap,
    this.semanticLabel,
    this.showGlow = true,
  });

  final VoiceDialState state;
  final double size;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool showGlow;

  @override
  State<VoiceDial> createState() => _VoiceDialState();
}

class _VoiceDialState extends State<VoiceDial>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant VoiceDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (widget.state == VoiceDialState.listening ||
        widget.state == VoiceDialState.thinking) {
      _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = widget.size <= 76;
    final innerSize = widget.size * 0.44;
    final iconSize = widget.size * 0.22;

    final centerFill = switch (widget.state) {
      VoiceDialState.saved => TijoriColors.success,
      VoiceDialState.micOff => TijoriColors.dangerSoft,
      VoiceDialState.listening => TijoriColors.primary,
      _ => TijoriColors.primary,
    };

    final iconData = switch (widget.state) {
      VoiceDialState.saved => Icons.check_rounded,
      VoiceDialState.micOff => Icons.mic_off_rounded,
      VoiceDialState.thinking => Icons.hourglass_top_rounded,
      _ => Icons.mic_rounded,
    };

    final iconColor = widget.state == VoiceDialState.micOff
        ? TijoriColors.danger
        : TijoriColors.surface;

    final dial = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.showGlow &&
                  (widget.state == VoiceDialState.idle ||
                      widget.state == VoiceDialState.listening))
                Container(
                  width: widget.size * 0.96,
                  height: widget.size * 0.96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        TijoriColors.secondary.withValues(
                          alpha: widget.state == VoiceDialState.listening
                              ? 0.22
                              : 0.10,
                        ),
                        TijoriColors.tertiary.withValues(
                          alpha: widget.state == VoiceDialState.listening
                              ? 0.14
                              : 0.04,
                        ),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              CustomPaint(
                size: Size.square(widget.size),
                painter: _VoiceDialPainter(
                  state: widget.state,
                  progress: _controller.value,
                  isCompact: isCompact,
                ),
              ),
              AnimatedContainer(
                duration: TijoriDurations.stateChange,
                width: innerSize,
                height: innerSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: centerFill,
                  boxShadow: const [
                    BoxShadow(
                      color: TijoriColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  iconData,
                  size: iconSize.clamp(22, 42),
                  color: iconColor,
                ),
              ),
            ],
          ),
        );
      },
    );

    final label =
        widget.semanticLabel ??
        switch (widget.state) {
          VoiceDialState.idle => 'Speak to create a bill',
          VoiceDialState.listening => 'Listening',
          VoiceDialState.thinking => 'Thinking',
          VoiceDialState.needsAnswer => 'Needs answer',
          VoiceDialState.saved => 'Bill saved',
          VoiceDialState.micOff => 'Microphone is off',
        };

    return Semantics(
      button: widget.onTap != null,
      label: label,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onTap,
          child: dial,
        ),
      ),
    );
  }
}

class _VoiceDialPainter extends CustomPainter {
  _VoiceDialPainter({
    required this.state,
    required this.progress,
    required this.isCompact,
  });

  final VoiceDialState state;
  final double progress;
  final bool isCompact;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerR = size.width * 0.46;
    final innerR = size.width * 0.37;

    final bgPaint = Paint()
      ..color = TijoriColors.surface
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerR, bgPaint);

    final outerStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = switch (state) {
        VoiceDialState.needsAnswer => 4,
        VoiceDialState.saved => 3,
        VoiceDialState.micOff => 2.5,
        _ => isCompact ? 2 : 2.5,
      }
      ..color = switch (state) {
        VoiceDialState.needsAnswer => TijoriColors.tertiary,
        VoiceDialState.saved => TijoriColors.success,
        VoiceDialState.micOff => TijoriColors.dangerBorder,
        _ => TijoriColors.primary,
      };

    if (state == VoiceDialState.listening) {
      outerStroke.shader = const SweepGradient(
        colors: [
          TijoriColors.secondary,
          TijoriColors.tertiary,
          TijoriColors.secondary,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(progress * 2 * math.pi);
      canvas.translate(-center.dx, -center.dy);
      canvas.drawCircle(center, outerR, outerStroke);
      canvas.restore();
    } else {
      canvas.drawCircle(center, outerR, outerStroke);
    }

    final innerStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..color = switch (state) {
        VoiceDialState.saved => TijoriColors.success.withValues(alpha: 0.35),
        VoiceDialState.micOff => TijoriColors.dangerBorder,
        _ => TijoriColors.primary.withValues(alpha: 0.28),
      };
    canvas.drawCircle(center, innerR, innerStroke);

    // Tick marks (8 on saved/compact, 24 on full idle/listening/thinking)
    final tickCount = (state == VoiceDialState.saved || isCompact) ? 8 : 24;
    final tickOuter = outerR - (isCompact ? 3 : 5);
    final tickInner = innerR + (isCompact ? 1 : 2);
    for (var i = 0; i < tickCount; i++) {
      final baseAngle = (i / tickCount) * 2 * math.pi - math.pi / 2;
      final angle = state == VoiceDialState.thinking
          ? baseAngle + progress * 2 * math.pi
          : baseAngle;
      final p1 = Offset(
        center.dx + math.cos(angle) * tickInner,
        center.dy + math.sin(angle) * tickInner,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * tickOuter,
        center.dy + math.sin(angle) * tickOuter,
      );

      final isMajor = i % 3 == 0 || state == VoiceDialState.saved;
      Color tickColor;
      if (state == VoiceDialState.saved) {
        tickColor = TijoriColors.success;
      } else if (state == VoiceDialState.needsAnswer) {
        tickColor = TijoriColors.tertiary;
      } else if (state == VoiceDialState.micOff) {
        tickColor = TijoriColors.dangerBorder;
      } else if (state == VoiceDialState.listening) {
        final wavePos = ((i / tickCount) - progress + 1.0) % 1.0;
        tickColor =
            Color.lerp(
              TijoriColors.secondary,
              TijoriColors.tertiary,
              wavePos,
            ) ??
            TijoriColors.secondary;
      } else {
        tickColor = TijoriColors.primary.withValues(
          alpha: isMajor ? 0.85 : 0.35,
        );
      }

      final tickPaint = Paint()
        ..color = tickColor
        ..strokeWidth = isMajor ? 2.2 : 1.3
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _VoiceDialPainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.progress != progress ||
        oldDelegate.isCompact != isCompact;
  }
}
