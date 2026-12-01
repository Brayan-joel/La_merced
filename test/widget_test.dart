import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:memoria_illalo/main.dart";

void main() {
  testWidgets("App loads login screen", (WidgetTester tester) async {
    await tester.pumpWidget(const MemoriaIllaloApp());

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text("Memoria de Illaló"), findsOneWidget);
  });
}
