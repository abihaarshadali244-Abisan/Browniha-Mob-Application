import 'package:flutter/material.dart';

import '../services/auth_store.dart';
import '../theme.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/brownie_logo.dart';
import 'auth_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.user});

  final AppUser user;

  Future<void> _signOut(BuildContext context) async {
    await AuthStore.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (BuildContext context) => const AuthScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final String firstName = user.name.split(' ').first;

    return Scaffold(
      backgroundColor: Palette.ink,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: AuthBackdrop()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const BrownieLogo(size: 34),
                      const SizedBox(width: 10),
                      Text('browniha', style: wordmarkStyle(size: 24)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _signOut(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.12),
                            ),
                          ),
                          child: Text(
                            'Sign out',
                            style: bodyStyle(
                              size: 12,
                              color: Palette.cream,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'ASSALAM-O-ALAIKUM',
                    style: bodyStyle(
                      size: 10,
                      color: Palette.caramel,
                      weight: FontWeight.w600,
                      letterSpacing: 2.6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(firstName, style: displayStyle(size: 46)),
                  const SizedBox(height: 8),
                  Text(
                    'You are signed in with ${user.email}.',
                    style: bodyStyle(size: 13.5, height: 1.6),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: Colors.white.withOpacity(0.04),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text('Account', style: displayStyle(size: 22)),
                        const SizedBox(height: 12),
                        _row('Name', user.name),
                        _row('Email', user.email),
                        _row(
                          'Mobile',
                          user.phone.isEmpty ? 'Not set' : '+92 ${user.phone.replaceFirst('+92', '')}',
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'The brownie menu comes next.',
                          style: bodyStyle(size: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 74,
            child: Text(label, style: bodyStyle(size: 12)),
          ),
          Expanded(
            child: Text(
              value,
              style: bodyStyle(
                size: 13,
                color: Palette.cream,
                weight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
