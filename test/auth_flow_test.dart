import 'package:browniha/main.dart';
import 'package:browniha/widgets/brownie_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _boot(WidgetTester tester) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await tester.pumpWidget(const BrownihaApp());
  // Splash holds for 2.4s, then fades into the auth screen.
  await tester.pump(const Duration(seconds: 3));
  await _settle(tester, 4);
}

/// Pumps frames until every animation has had time to finish.
Future<void> _settle(WidgetTester tester, [int frames = 6]) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Finds a text field by its visible label, so form order does not matter.
Finder _field(String label) {
  return find.descendant(
    of: find.byWidgetPredicate(
      (Widget w) => w is BrownieField && w.label == label,
    ),
    matching: find.byType(TextFormField),
  );
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final Finder finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _fillRegister(
  WidgetTester tester, {
  String email = 'ayesha@test.com',
}) async {
  await tester.enterText(_field('Full name'), 'Ayesha Khan');
  await tester.enterText(_field('Email'), email);
  await tester.enterText(_field('Mobile number'), '3001234567');
  await tester.enterText(_field('Password'), 'secret123');
  await tester.enterText(_field('Confirm password'), 'secret123');
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('unknown email opens the register form', (
    WidgetTester tester,
  ) async {
    await _boot(tester);

    expect(find.text('Sign in to browniha'), findsOneWidget);

    await tester.enterText(_field('Email'), 'new@user.com');
    await tester.enterText(_field('Password'), 'secret123');
    await _tapText(tester, 'Sign in');

    // The app shows a note, waits, then flips to the register form.
    await _settle(tester, 8);

    expect(find.text('Create your account'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('register then sign in with the same password', (
    WidgetTester tester,
  ) async {
    await _boot(tester);

    await _tapText(tester, 'Create an account');
    expect(find.text('Create your account'), findsOneWidget);

    await _fillRegister(tester);
    await _tapText(tester, 'Create account');
    await _settle(tester, 4);

    expect(find.text('Sign in to browniha'), findsOneWidget);

    await tester.enterText(_field('Password'), 'secret123');
    await _tapText(tester, 'Sign in');
    await _settle(tester, 4);

    expect(find.text('Sign out'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('wrong password shows an error', (WidgetTester tester) async {
    await _boot(tester);
    await _tapText(tester, 'Create an account');

    await _fillRegister(tester);
    await _tapText(tester, 'Create account');
    await _settle(tester, 4);

    await tester.enterText(_field('Password'), 'wrongpass');
    await _tapText(tester, 'Sign in');
    await _settle(tester, 4);

    expect(find.text('Wrong password. Please try again.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
