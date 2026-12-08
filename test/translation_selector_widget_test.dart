import 'package:ai_translator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Language swap updates both offline selector values', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const AidictApp());
    await tester.pumpAndSettle();

    final fields = find.byType(DropdownButtonFormField<String>);
    String? value(int position) =>
        tester.state<FormFieldState<String>>(fields.at(position)).value;
    expect(value(0), 'ar');
    expect(value(1), 'en');

    final swap = find.byTooltip('تبديل اللغتين');
    await Scrollable.ensureVisible(tester.element(swap), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(swap.hitTestable(), findsOneWidget);
    await tester.tap(swap);
    await tester.pumpAndSettle();
    expect(value(0), 'en');
    expect(value(1), 'ar');
  });
}
