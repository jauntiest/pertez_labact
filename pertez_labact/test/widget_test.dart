import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pertez_labact/main.dart';

void main() {
  testWidgets('movie list and favorites flow works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('(500) Days of Summer'), findsOneWidget);
    expect(find.text('La La Land'), findsOneWidget);
    expect(find.text('Pulp Fiction'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();

    expect(find.byIcon(Icons.favorite).first, findsOneWidget);

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Total Favorites: 1'), findsOneWidget);
    expect(find.text('(500) Days of Summer'), findsWidgets);
  });
}
