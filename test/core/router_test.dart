import 'package:atelier_loomis/app.dart';
import 'package:atelier_loomis/core/storage/storage_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('navigates from catalog to editor and back', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const AtelierApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Catálogo de rostros'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-demo-editor')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('editor-face-id')), findsOneWidget);
    expect(find.text('Rostro: demo'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Catálogo de rostros'), findsOneWidget);
  });
}
