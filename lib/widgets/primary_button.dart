import 'package:flutter/material.dart';

import '../theme.dart';

/// Gold gradient button with a soft shine that keeps moving.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.busy = false,
    this.height = 54,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final double height;
  final bool expand;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat();

  bool _down = false;

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onPressed != null && !widget.busy;

    return AnimatedScale(
      scale: _down ? 0.975 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTapCancel: enabled ? () => setState(() => _down = false) : null,
          onTap: enabled ? widget.onPressed : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            height: widget.height,
            width: widget.expand ? double.infinity : null,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: enabled
                    ? const <Color>[
                        Color(0xFFF6D8B0),
                        Palette.caramel,
                        Color(0xFFA96F3B),
                      ]
                    : const <Color>[Color(0xFF3A2A1F), Color(0xFF2A1C14)],
              ),
              boxShadow: <BoxShadow>[
                if (enabled)
                  BoxShadow(
                    color: Palette.caramel.withOpacity(0.34),
                    blurRadius: 26,
                    spreadRadius: -6,
                    offset: const Offset(0, 10),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (enabled)
                    AnimatedBuilder(
                      animation: _shine,
                      builder: (BuildContext context, Widget? child) {
                        return Stack(
                          children: <Widget>[
                            Positioned(
                              left: -80 + 460 * _shine.value,
                              top: -30,
                              bottom: -30,
                              child: Transform.rotate(
                                angle: 0.35,
                                child: child,
                              ),
                            ),
                          ],
                        );
                      },
                      child: Container(
                        width: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              Colors.white.withOpacity(0.0),
                              Colors.white.withOpacity(0.30),
                              Colors.white.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Center(
                    child: widget.busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF2B180F),
                              ),
                            ),
                          )
                        : Text(
                            widget.label,
                            style: bodyStyle(
                              size: 15,
                              weight: FontWeight.w600,
                              color: enabled
                                  ? const Color(0xFF2B180F)
                                  : Palette.muted,
                              letterSpacing: 0.4,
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
}
