import 'package:flutter/material.dart';

import '../services/auth_store.dart';
import '../theme.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/brownie_logo.dart';
import 'auth_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );

  @override
  void initState() {
    super.initState();
    _c.forward();
    _boot();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    final AppUser? user = await AuthStore.currentUser();
    await Future<void>.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
        ) =>
            user == null ? const AuthScreen() : HomeScreen(user: user),
        transitionsBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
          Widget child,
        ) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Widget _wordmark(double value) {
    const String text = 'browniha';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(text.length, (int i) {
        final double start = 0.30 + i * 0.05;
        final double v = ((value - start) / 0.32).clamp(0.0, 1.0).toDouble();
        return Transform.translate(
          offset: Offset(0, 12 * (1 - v)),
          child: Opacity(
            opacity: v,
            child: Text(text[i], style: wordmarkStyle(size: 44)),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.ink,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: AuthBackdrop()),
          Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (BuildContext context, Widget? child) {
                final double fade =
                    const Interval(0.0, 0.5, curve: Curves.easeOut)
                        .transform(_c.value);
                final double lift =
                    const Interval(0.0, 0.7, curve: Curves.easeOutBack)
                        .transform(_c.value);
                final double bar = const Interval(
                  0.25,
                  1.0,
                  curve: Curves.easeInOutCubic,
                ).transform(_c.value);
                final double tag = const Interval(
                  0.45,
                  0.95,
                  curve: Curves.easeOut,
                ).transform(_c.value);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Transform.translate(
                      offset: Offset(0, 20 * (1 - fade)),
                      child: Opacity(
                        opacity: fade,
                        child: Transform.scale(
                          scale: 0.86 + 0.14 * lift,
                          child: const BrownieLogo(size: 96),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _wordmark(_c.value),
                    const SizedBox(height: 12),
                    Opacity(
                      opacity: tag,
                      child: Text(
                        'SMALL BATCH · BAKED WITH PATIENCE',
                        style: bodyStyle(
                          size: 9.5,
                          color: Palette.muted,
                          letterSpacing: 2.4,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 34),
                    SizedBox(
                      width: 104,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: bar,
                          minHeight: 2,
                          backgroundColor: Colors.white.withOpacity(0.10),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Palette.gold,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
