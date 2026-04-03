import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:micro_drama_player/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const MicroDramaApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
