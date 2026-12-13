import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../services/auth_store.dart';
import '../theme.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/brand_panel.dart';
import '../widgets/brownie_field.dart';
import '../widgets/brownie_logo.dart';
import '../widgets/pakistan_flag.dart';
import '../widgets/primary_button.dart';
import '../widgets/social_button.dart';
import 'home_screen.dart';

enum AuthMode { signIn, register }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  AuthMode _mode = AuthMode.signIn;
  bool _busy = false;
  String? _error;
  String? _note;

  // Sign in
  final GlobalKey<FormState> _signInKey = GlobalKey<FormState>();
  final TextEditingController _siEmail = TextEditingController();
  final TextEditingController _siPass = TextEditingController();
  final FocusNode _siEmailFocus = FocusNode();
  final FocusNode _siPassFocus = FocusNode();
  bool _siObscure = true;

  // Register
  final GlobalKey<FormState> _regKey = GlobalKey<FormState>();
  final TextEditingController _rName = TextEditingController();
  final TextEditingController _rEmail = TextEditingController();
  final TextEditingController _rPhone = TextEditingController();
  final TextEditingController _rPass = TextEditingController();
  final TextEditingController _rConfirm = TextEditingController();
  final FocusNode _rNameFocus = FocusNode();
  final FocusNode _rEmailFocus = FocusNode();
  final FocusNode _rPhoneFocus = FocusNode();
  final FocusNode _rPassFocus = FocusNode();
  final FocusNode _rConfirmFocus = FocusNode();
  bool _rObscure = true;

  // 3D tilt
  final GlobalKey _cardKey = GlobalKey();
  final ValueNotifier<Offset> _tilt = ValueNotifier<Offset>(Offset.zero);
  Offset _hoverTarget = Offset.zero;
  bool _hovering = false;
  double _clock = 0;
  late final Ticker _ticker;

  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    _clock = elapsed.inMilliseconds / 1000.0;
    final Offset idle = Offset(
      math.sin(_clock * 0.85) * 0.22,
      math.cos(_clock * 0.65) * 0.16,
    );
    final Offset target = _hovering ? _hoverTarget : idle;
    _tilt.value = Offset.lerp(_tilt.value, target, 0.06)!;
  }

  void _setHover(Offset? position, Size? size) {
    if (position == null || size == null || size.width == 0 || size.height == 0) {
      _hovering = false;
      return;
    }
    _hovering = true;
    _hoverTarget = Offset(
      ((position.dx / size.width) * 2 - 1).clamp(-1.0, 1.0).toDouble(),
      ((position.dy / size.height) * 2 - 1).clamp(-1.0, 1.0).toDouble(),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    _shake.dispose();
    _tilt.dispose();
    _siEmail.dispose();
    _siPass.dispose();
    _siEmailFocus.dispose();
    _siPassFocus.dispose();
    _rName.dispose();
    _rEmail.dispose();
    _rPhone.dispose();
    _rPass.dispose();
    _rConfirm.dispose();
    _rNameFocus.dispose();
    _rEmailFocus.dispose();
    _rPhoneFocus.dispose();
    _rPassFocus.dispose();
    _rConfirmFocus.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  String? _emailValidator(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your email.';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _phoneValidator(String? value) {
    final String digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Enter your mobile number.';
    if (digits.length != 10) return 'Enter 10 digits after +92.';
    if (!digits.startsWith('3')) return 'Mobile numbers start with 3.';
    return null;
  }

  int _passwordStrength(String value) {
    int score = 0;
    if (value.length >= 6) score++;
    if (value.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(value) &&
        RegExp(r'[a-z]').hasMatch(value)) {
      score++;
    }
    if (RegExp(r'[0-9]').hasMatch(value) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      score++;
    }
    return score;
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void _shakeOnce() {
    _shake.forward(from: 0);
  }

  void _switchTo(AuthMode mode) {
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = mode;
      _error = null;
      _note = null;
    });
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    if (_busy) return;
    setState(() {
      _error = null;
      _note = null;
    });
    if (!(_signInKey.currentState?.validate() ?? false)) {
      _shakeOnce();
      return;
    }

    setState(() => _busy = true);
    final SignInResult result = await AuthStore.signIn(
      email: _siEmail.text,
      password: _siPass.text,
    );
    if (!mounted) return;

    if (result.notRegistered) {
      setState(() {
        _busy = false;
        _note = 'This email is not registered. Opening the register form…';
      });
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      _rEmail.text = AuthStore.normalize(_siEmail.text);
      setState(() {
        _mode = AuthMode.register;
        _note = null;
      });
      return;
    }

    if (result.user == null) {
      setState(() {
        _busy = false;
        _error = result.error ?? 'Could not sign in. Try again.';
      });
      _shakeOnce();
      return;
    }

    await AuthStore.setSession(result.user!);
    if (!mounted) return;
    _goHome(result.user!);
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    if (_busy) return;
    setState(() {
      _error = null;
      _note = null;
    });
    if (!(_regKey.currentState?.validate() ?? false)) {
      _shakeOnce();
      return;
    }

    setState(() => _busy = true);
    final String phone = _rPhone.text.replaceAll(RegExp(r'\D'), '');
    final String? problem = await AuthStore.register(
      name: _rName.text,
      email: _rEmail.text,
      phone: phone,
      password: _rPass.text,
    );
    if (!mounted) return;

    if (problem != null) {
      setState(() {
        _busy = false;
        _error = problem;
      });
      _shakeOnce();
      return;
    }

    // Account saved. Go to the sign in form with the same email filled in.
    _siEmail.text = AuthStore.normalize(_rEmail.text);
    _siPass.clear();
    setState(() {
      _busy = false;
      _mode = AuthMode.signIn;
      _note = 'Account created. Sign in with your email and password.';
    });
  }

  void _goHome(AppUser user) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
        ) =>
            HomeScreen(user: user),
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

  void _openProviderSheet(String provider) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1109),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (provider == 'Google')
                      const GoogleMark(size: 18)
                    else
                      const Icon(Icons.apple, size: 20, color: Palette.cream),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Continue with $provider',
                        style: bodyStyle(
                          size: 13.5,
                          color: Palette.cream,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Palette.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () async {
                    final AppUser user =
                        await AuthStore.signInWithProvider(provider);
                    if (!mounted) return;
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                    _goHome(user);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.07)),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: <Color>[
                                Color(0xFFF6D8B0),
                                Palette.caramel,
                              ],
                            ),
                          ),
                          child: Center(
                            child: Text(
                              'A',
                              style: bodyStyle(
                                size: 15,
                                weight: FontWeight.w700,
                                color: const Color(0xFF2B180F),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Ayesha Khan',
                                style: bodyStyle(
                                  size: 13.5,
                                  color: Palette.cream,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'ayesha.khan@browniha.app',
                                style: bodyStyle(size: 11.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Palette.muted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Demo $provider sign in. Add your OAuth client ID to show the '
                  'real account picker.',
                  style: bodyStyle(
                    size: 11,
                    color: Palette.muted.withOpacity(0.8),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.ink,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: AuthBackdrop()),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                if (constraints.maxWidth < 1000) {
                  return _formColumn(compact: true);
                }
                return Row(
                  children: <Widget>[
                    const Expanded(flex: 11, child: BrandPanel()),
                    Expanded(flex: 10, child: _formColumn(compact: false)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _formColumn({required bool compact}) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 20 : 36,
        vertical: compact ? 16 : 26,
      ),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (compact) ...<Widget>[
                  const _MobileHeader(),
                  const SizedBox(height: 22),
                ],
                _card(),
                const SizedBox(height: 18),
                Text(
                  '© ${DateTime.now().year} browniha · small batch brownies',
                  textAlign: TextAlign.center,
                  style: bodyStyle(
                    size: 11,
                    color: Palette.muted.withOpacity(0.6),
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card() {
    return MouseRegion(
      key: _cardKey,
      onHover: (PointerHoverEvent event) {
        final RenderObject? render = _cardKey.currentContext?.findRenderObject();
        _setHover(
          event.localPosition,
          render is RenderBox ? render.size : null,
        );
      },
      onExit: (_) => _setHover(null, null),
      child: AnimatedBuilder(
        animation: _shake,
        builder: (BuildContext context, Widget? child) {
          final double v = _shake.value;
          final double dx = math.sin(v * math.pi * 10) * 9 * (1 - v);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: ValueListenableBuilder<Offset>(
          valueListenable: _tilt,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(26, 26, 26, 24),
            child: _authBody(),
          ),
          builder: (BuildContext context, Offset tilt, Widget? child) {
            final Matrix4 matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..rotateX(-tilt.dy * 0.075)
              ..rotateY(tilt.dx * 0.11);

            return Transform(
              transform: matrix,
              alignment: Alignment.center,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[Color(0xFF241409), Color(0xFF160C07)],
                  ),
                  border: Border.all(color: Palette.cream.withOpacity(0.08)),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withOpacity(0.55),
                      blurRadius: 60,
                      spreadRadius: -10,
                      offset: const Offset(0, 30),
                    ),
                    BoxShadow(
                      color: Palette.caramel.withOpacity(0.10),
                      blurRadius: 40,
                      spreadRadius: -20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Stack(
                    children: <Widget>[
                      Positioned(
                        left: 60 + tilt.dx * 90,
                        top: -50 + tilt.dy * 60,
                        child: IgnorePointer(
                          child: Container(
                            width: 260,
                            height: 260,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: <Color>[
                                  Colors.white.withOpacity(0.07),
                                  Colors.white.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      child!,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _authBody() {
    final Widget form = _mode == AuthMode.signIn
        ? KeyedSubtree(
            key: const ValueKey<String>('sign-in'),
            child: _signInForm(),
          )
        : KeyedSubtree(
            key: const ValueKey<String>('register'),
            child: _registerForm(),
          );

    return AnimatedSize(
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 620),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (Widget? current, List<Widget> previous) {
          return Stack(
            alignment: Alignment.topCenter,
            children: <Widget>[
              ...previous,
              if (current != null) current,
            ],
          );
        },
        transitionBuilder: (Widget child, Animation<double> animation) {
          return AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (BuildContext context, Widget? child) {
              final double v = Curves.easeOutCubic.transform(animation.value);
              final Matrix4 matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY((1 - v) * 1.15);
              return Opacity(
                opacity: v.clamp(0.0, 1.0).toDouble(),
                child: Transform(
                  transform: matrix,
                  alignment: Alignment.center,
                  child: child,
                ),
              );
            },
          );
        },
        child: form,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sign in form
  // ---------------------------------------------------------------------------

  Widget _signInForm() {
    return Form(
      key: _signInKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('WELCOME BACK', style: _eyebrowStyle()),
          const SizedBox(height: 10),
          Text('Sign in to browniha', style: displayStyle(size: 31)),
          const SizedBox(height: 6),
          Text(
            'Your tray of warm brownies is one step away.',
            style: bodyStyle(size: 13, height: 1.5),
          ),
          const SizedBox(height: 22),
          SocialButton(
            icon: const GoogleMark(),
            label: 'Continue with Google',
            onPressed: () => _openProviderSheet('Google'),
          ),
          const SizedBox(height: 10),
          SocialButton(
            icon: const Icon(Icons.apple, size: 21, color: Palette.cream),
            label: 'Continue with Apple ID',
            onPressed: () => _openProviderSheet('Apple ID'),
          ),
          const SizedBox(height: 20),
          _dividerLabel('or sign in with email'),
          const SizedBox(height: 18),
          BrownieField(
            controller: _siEmail,
            focusNode: _siEmailFocus,
            label: 'Email',
            hint: 'you@example.com',
            keyboardType: TextInputType.emailAddress,
            autofillHints: const <String>[AutofillHints.email],
            validator: _emailValidator,
            onSubmitted: (_) => _siPassFocus.requestFocus(),
          ),
          const SizedBox(height: 13),
          BrownieField(
            controller: _siPass,
            focusNode: _siPassFocus,
            label: 'Password',
            hint: 'Your password',
            obscure: _siObscure,
            onToggleObscure: () => setState(() => _siObscure = !_siObscure),
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            validator: (String? value) =>
                (value == null || value.isEmpty) ? 'Enter your password.' : null,
            onSubmitted: (_) => _signIn(),
          ),
          if (_error != null) _messageBar(_error!, true),
          if (_note != null) _messageBar(_note!, false),
          const SizedBox(height: 22),
          PrimaryButton(label: 'Sign in', busy: _busy, onPressed: _signIn),
          const SizedBox(height: 16),
          _switchLine(
            'New to browniha?',
            'Create an account',
            () => _switchTo(AuthMode.register),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Register form
  // ---------------------------------------------------------------------------

  Widget _registerForm() {
    return Form(
      key: _regKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('FIRST TIME HERE', style: _eyebrowStyle()),
          const SizedBox(height: 10),
          Text('Create your account', style: displayStyle(size: 31)),
          const SizedBox(height: 6),
          Text(
            'Save your favourites and order in two taps.',
            style: bodyStyle(size: 13, height: 1.5),
          ),
          const SizedBox(height: 22),
          BrownieField(
            controller: _rName,
            focusNode: _rNameFocus,
            label: 'Full name',
            hint: 'Ayesha Khan',
            keyboardType: TextInputType.name,
            autofillHints: const <String>[AutofillHints.name],
            validator: (String? value) {
              if ((value ?? '').trim().length < 2) return 'Enter your full name.';
              return null;
            },
            onSubmitted: (_) => _rEmailFocus.requestFocus(),
          ),
          const SizedBox(height: 13),
          BrownieField(
            controller: _rEmail,
            focusNode: _rEmailFocus,
            label: 'Email',
            hint: 'you@example.com',
            keyboardType: TextInputType.emailAddress,
            autofillHints: const <String>[AutofillHints.email],
            validator: _emailValidator,
            onSubmitted: (_) => _rPhoneFocus.requestFocus(),
          ),
          const SizedBox(height: 13),
          BrownieField(
            controller: _rPhone,
            focusNode: _rPhoneFocus,
            label: 'Mobile number',
            hint: '300 1234567',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.telephoneNumber],
            inputFormatters: <TextInputFormatter>[_PhoneFormatter()],
            validator: _phoneValidator,
            prefix: const _PhonePrefix(),
            onSubmitted: (_) => _rPassFocus.requestFocus(),
          ),
          const SizedBox(height: 13),
          BrownieField(
            controller: _rPass,
            focusNode: _rPassFocus,
            label: 'Password',
            hint: 'At least 6 characters',
            obscure: _rObscure,
            onToggleObscure: () => setState(() => _rObscure = !_rObscure),
            autofillHints: const <String>[AutofillHints.newPassword],
            validator: (String? value) {
              if ((value ?? '').length < 6) {
                return 'Use at least 6 characters.';
              }
              return null;
            },
            onSubmitted: (_) => _rConfirmFocus.requestFocus(),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _rPass,
            builder: (
              BuildContext context,
              TextEditingValue value,
              Widget? child,
            ) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return _strengthMeter(_passwordStrength(value.text));
            },
          ),
          const SizedBox(height: 13),
          BrownieField(
            controller: _rConfirm,
            focusNode: _rConfirmFocus,
            label: 'Confirm password',
            hint: 'Type it again',
            obscure: _rObscure,
            textInputAction: TextInputAction.done,
            validator: (String? value) {
              if (value != _rPass.text) return 'Passwords do not match.';
              return null;
            },
            onSubmitted: (_) => _register(),
          ),
          if (_error != null) _messageBar(_error!, true),
          if (_note != null) _messageBar(_note!, false),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Create account',
            busy: _busy,
            onPressed: _register,
          ),
          const SizedBox(height: 16),
          _switchLine(
            'Already have an account?',
            'Sign in',
            () => _switchTo(AuthMode.signIn),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Small pieces
  // ---------------------------------------------------------------------------

  TextStyle _eyebrowStyle() => bodyStyle(
        size: 10,
        color: Palette.caramel,
        weight: FontWeight.w600,
        letterSpacing: 2.6,
      );

  Widget _dividerLabel(String text) {
    return Row(
      children: <Widget>[
        Expanded(child: _rule()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: bodyStyle(size: 11, letterSpacing: 0.3),
          ),
        ),
        Expanded(child: _rule()),
      ],
    );
  }

  Widget _rule() {
    return Container(height: 1, color: Colors.white.withOpacity(0.08));
  }

  Widget _messageBar(String text, bool isError) {
    final Color tone = isError ? Palette.danger : Palette.success;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: tone.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withOpacity(0.28)),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
            size: 16,
            color: tone,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: bodyStyle(size: 12, color: tone, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switchLine(String text, String action, VoidCallback onTap) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(text, style: bodyStyle(size: 12.5)),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                action,
                style: bodyStyle(
                  size: 12.5,
                  color: Palette.gold,
                  weight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _strengthMeter(int strength) {
    final List<Color> tones = <Color>[
      const Color(0xFFC96A4A),
      const Color(0xFFD79A54),
      const Color(0xFFC9B15A),
      Palette.success,
    ];
    final int index = (strength - 1).clamp(0, 3).toInt();
    final Color tone = tones[index];
    return Padding(
      padding: const EdgeInsets.only(top: 9, left: 2, right: 2),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < 4; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                height: 3,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  color: i < strength
                      ? tone
                      : Colors.white.withOpacity(0.09),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const BrownieLogo(size: 34),
        const SizedBox(width: 10),
        Text('browniha', style: wordmarkStyle(size: 24)),
      ],
    );
  }
}

class _PhonePrefix extends StatelessWidget {
  const _PhonePrefix();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8, right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const PakistanFlag(width: 21),
          const SizedBox(width: 7),
          Text(
            '+92',
            style: bodyStyle(
              size: 13.5,
              color: Palette.cream,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Keeps the number in 300 1234567 shape and never more than 10 digits.
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final String cut = digits.length > 10 ? digits.substring(0, 10) : digits;
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < cut.length; i++) {
      if (i == 3) buffer.write(' ');
      buffer.write(cut[i]);
    }
    final String text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
