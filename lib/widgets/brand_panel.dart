import 'package:flutter/material.dart';

import '../theme.dart';
import 'brownie_logo.dart';

/// Left side of the auth page on wide screens.
class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double titleSize = constraints.maxWidth > 620 ? 54 : 42;

        return Container(
          padding: const EdgeInsets.fromLTRB(54, 44, 40, 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const BrownieLogo(size: 42),
                  const SizedBox(width: 12),
                  Text('browniha', style: wordmarkStyle(size: 28)),
                ],
              ),
              const Spacer(),
              Text(
                'SMALL BATCH · BAKED DAILY',
                style: bodyStyle(
                  size: 10.5,
                  color: Palette.caramel,
                  weight: FontWeight.w600,
                  letterSpacing: 2.8,
                ),
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    TextSpan(
                      text: 'Warm brownies,\n',
                      style: displayStyle(size: titleSize),
                    ),
                    TextSpan(
                      text: 'made with patience.',
                      style: displayStyle(
                        size: titleSize,
                        color: Palette.gold,
                        weight: FontWeight.w400,
                      ).copyWith(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Text(
                  'Fudge, caramel and dark cocoa. Baked in small trays every '
                  'morning and sent fresh to your door.',
                  style: bodyStyle(size: 13.5, height: 1.7),
                ),
              ),
              const SizedBox(height: 34),
              Row(
                children: <Widget>[
                  _Stat(value: '12', label: 'signature bakes'),
                  _Divider(),
                  _Stat(value: '4.9', label: 'customer rating'),
                  _Divider(),
                  _Stat(value: '+92', label: 'nationwide delivery'),
                ],
              ),
              const Spacer(),
              Text(
                'Karachi · Lahore · Islamabad',
                style: bodyStyle(
                  size: 11.5,
                  color: Palette.muted.withOpacity(0.7),
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(value, style: displayStyle(size: 26)),
        const SizedBox(height: 2),
        Text(
          label,
          style: bodyStyle(size: 10.5, letterSpacing: 0.4),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: Colors.white.withOpacity(0.09),
    );
  }
}
