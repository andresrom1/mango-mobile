import 'package:flutter/material.dart';

import '../../../../core/theme/mango_colors.dart';
import '../../../../core/theme/mango_tokens.dart';

/// Swipe de confirmación — gesto físico intencional para acciones de alta
/// fricción (spec v2 §4.2 "comportamiento del slider").
///
/// El thumb arranca a la izquierda. Si el usuario lo arrastra más allá del
/// [completeThreshold] (default 0.85 del recorrido) y suelta, [onConfirm] se
/// dispara. Si suelta antes, el thumb vuelve al inicio con animación.
///
/// Mientras [submitting] sea true, el thumb queda al 100% con un spinner y
/// no responde al gesto. Eso es para el ida-y-vuelta del POST.
class ConfirmSwipe extends StatefulWidget {
  const ConfirmSwipe({
    super.key,
    required this.label,
    required this.onConfirm,
    this.submitting = false,
    this.completeThreshold = 0.85,
  });

  final String label;
  final VoidCallback onConfirm;
  final bool submitting;
  final double completeThreshold;

  @override
  State<ConfirmSwipe> createState() => _ConfirmSwipeState();
}

class _ConfirmSwipeState extends State<ConfirmSwipe>
    with SingleTickerProviderStateMixin {
  static const double _height = 64;
  static const double _thumbSize = 56;
  static const double _padding = 4;

  late final AnimationController _anim;
  double _drag = 0; // 0..1 — fracción del recorrido
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() => setState(() => _drag = _anim.value));
  }

  @override
  void didUpdateWidget(covariant ConfirmSwipe old) {
    super.didUpdateWidget(old);
    // Al salir de submitting (por error) volvemos el thumb al inicio.
    if (old.submitting && !widget.submitting) {
      _animateTo(0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _animateTo(double target) {
    _anim.stop();
    _anim.value = _drag;
    _anim.animateTo(target.clamp(0.0, 1.0));
  }

  void _onDragUpdate(double maxTravel, DragUpdateDetails d) {
    if (widget.submitting) return;
    setState(() {
      _drag = (_drag + d.delta.dx / maxTravel).clamp(0.0, 1.0);
    });
  }

  void _onDragEnd(DragEndDetails _) {
    if (widget.submitting) return;
    setState(() => _dragging = false);
    if (_drag >= widget.completeThreshold) {
      _animateTo(1);
      widget.onConfirm();
    } else {
      _animateTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fillFraction = widget.submitting ? 1.0 : _drag;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final maxTravel = width - _thumbSize - _padding * 2;
        final thumbLeft = _padding + maxTravel * fillFraction;

        return SizedBox(
          height: _height,
          child: Stack(
            children: [
              // Track
              Container(
                height: _height,
                decoration: BoxDecoration(
                  color: c.inkSofter,
                  borderRadius: BorderRadius.circular(_height / 2),
                  border: Border.all(color: c.hairline),
                ),
              ),
              // Fill — se pinta detrás del thumb hasta donde llegó el arrastre.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width:
                    (thumbLeft + _thumbSize / 2).clamp(_thumbSize, width),
                child: Container(
                  decoration: BoxDecoration(
                    color: c.mango.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(_height / 2),
                  ),
                ),
              ),
              // Label — se desvanece a medida que el thumb avanza.
              Positioned.fill(
                child: IgnorePointer(
                  child: Center(
                    child: Opacity(
                      opacity:
                          (1 - fillFraction * 1.4).clamp(0.0, 1.0).toDouble(),
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: MangoFonts.ui,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.paper,
                          letterSpacing: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Thumb arrastrable.
              Positioned(
                left: thumbLeft,
                top: _padding,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragStart: (_) {
                    if (widget.submitting) return;
                    setState(() => _dragging = true);
                    _anim.stop();
                  },
                  onHorizontalDragUpdate: (d) => _onDragUpdate(maxTravel, d),
                  onHorizontalDragEnd: _onDragEnd,
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 120),
                    scale: _dragging ? 1.04 : 1.0,
                    child: Container(
                      width: _thumbSize,
                      height: _thumbSize,
                      decoration: BoxDecoration(
                        color: c.mango,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: c.mango.withValues(alpha: 0.32),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Center(
                        child: widget.submitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  valueColor: AlwaysStoppedAnimation(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                      ),
                    ),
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
