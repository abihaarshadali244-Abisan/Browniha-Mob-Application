import 'package:flutter/material.dart';

import '../theme.dart';

/// Google style "G", drawn with a gradient mask so no image is needed.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect bounds) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
        ],
      ).createShader(bounds),
      child: Text(
        'G',
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          height: 1.1,
          color: Colors.white,
          letterSpacing: -0.4,
        ),
      ),
    );
  }
}

class SocialButton extends StatefulWidget {
  const SocialButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  State<SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<SocialButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: _hover
                ? Colors.white.withOpacity(0.07)
                : Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: _hover
                  ? Palette.caramel.withOpacity(0.55)
                  : Colors.white.withOpacity(0.09),
            ),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(width: 22, child: Center(child: widget.icon)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.label,
                  style: bodyStyle(
                    size: 13.5,
                    color: Palette.cream,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: Palette.muted.withOpacity(_hover ? 0.9 : 0.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
