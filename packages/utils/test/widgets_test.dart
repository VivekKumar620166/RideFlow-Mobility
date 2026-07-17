import 'package:utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders MobilityCard and PrimaryActionButton cleanly', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: MobilityCard(
            child: PrimaryActionButton(
              label: 'Book',
              onPressed: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Book'));
    expect(tapped, isTrue);
    expect(MobilityFormatters.formatInr(180), '₹180');
  });
}
