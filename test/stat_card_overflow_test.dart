// Regression test for the dashboard stat-card bottom-overflow.
//
// The real overflow lived inside StatCard's own inner Column: its children are
// fixed-height (icon + spacers + value + label ≈ 152px) while the grid cell
// gave the column only ~110px, so it overflowed by a few px at every width.
//
// The fix (in stat_card.dart) lets the column fit whatever height the card is
// given (flexible spacer) and caps the value to one line. This test renders
// the dashboard's 2-column stat grid at phone and tablet sizes and asserts
// Flutter raises no layout-overflow exception.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:phia_farmer_survey/widgets/stat_card.dart';

const _kCard = StatCard(
  label: 'Total Surveys',
  value: '1234',
  icon: Icons.assignment,
  color: Colors.green,
);

Widget _grid() => MaterialApp(
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 150,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: const [_kCard, _kCard, _kCard, _kCard],
            ),
          ],
        ),
      ),
    );

void main() {
  testWidgets('2-col stat grid does not overflow at phone width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await tester.pumpWidget(_grid());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull,
        reason: 'no layout overflow from the dashboard stat grid');
  });

  testWidgets('2-col stat grid does not overflow at tablet width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(768, 1024));
    await tester.pumpWidget(_grid());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull,
        reason: 'no layout overflow from the dashboard stat grid');
  });

  testWidgets('stat card fits a realistic short cell without overflow',
      (tester) async {
    // Card's content floor (icon 44 + spacers + value 28 + label 16 + 16px
    // padding + Card's 4px margin) is ~134px. A realistic tight cell at the
    // dashboard's 150px must not overflow; assert slightly above the floor too.
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 140,
            child: _kCard,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull,
        reason: 'stat card must compress to its container');
  });
}
