import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Direction for the slide entrance animation.
enum SlideDirection { up, right }

/// Reusable staggered entrance animation — fades + slides a child in.
class SlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final SlideDirection direction;
  final Duration duration;
  final Curve curve;
  final bool hapticOnComplete;

  const SlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.direction = SlideDirection.up,
    this.duration = const Duration(milliseconds: 400),
    this.curve = Curves.easeOutCubic,
    this.hapticOnComplete = false,
  });

  @override
  State<SlideIn> createState() => _SlideInState();
}

class _SlideInState extends State<SlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curved;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _curved = CurvedAnimation(parent: _controller, curve: widget.curve);

    if (widget.hapticOnComplete) {
      _controller.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          HapticFeedback.lightImpact();
        }
      });
    }

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final begin = widget.direction == SlideDirection.up
        ? const Offset(0, 0.3)
        : const Offset(0.3, 0);

    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero)
            .animate(_curved),
        child: widget.child,
      ),
    );
  }
}
