import 'dart:typed_data';

import 'package:atelier_loomis/core/theme/app_theme.dart';
import 'package:atelier_loomis/features/gallery/domain/gallery_providers.dart';
import 'package:atelier_loomis/features/gallery/domain/practice.dart';
import 'package:atelier_loomis/features/gallery/domain/practice_repository.dart';
import 'package:atelier_loomis/features/gallery/presentation/gallery_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// 1x1 transparent PNG
final Uint8List _kSamplePng = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

class _FakePracticeRepository implements PracticeRepository {
  _FakePracticeRepository(List<Practice> initial)
    : _items = List<Practice>.from(initial);

  final List<Practice> _items;

  @override
  List<Practice> getAll() {
    final sorted = List<Practice>.from(_items)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<Practice>.unmodifiable(sorted);
  }

  @override
  Future<Practice> savePractice({
    required Uint8List pngBytes,
    required String faceLabel,
    DateTime? createdAt,
  }) async {
    final practice = Practice(
      id: 'p-${_items.length + 1}',
      faceLabel: faceLabel,
      createdAt: createdAt ?? DateTime.now(),
      imagePath: 'mem-${_items.length + 1}',
    );
    _items.add(practice);
    return practice;
  }

  @override
  Future<Uint8List?> loadPracticeImage(Practice practice) async => _kSamplePng;

  @override
  Future<void> deletePractice(String id) async {
    _items.removeWhere((p) => p.id == id);
  }
}

void main() {
  testWidgets('shows empty state when gallery has no saved practices', (
    tester,
  ) async {
    final repo = _FakePracticeRepository(const []);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [practiceRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const GalleryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('gallery-empty-state')), findsOneWidget);
    expect(find.text('Aún no tenés prácticas guardadas'), findsOneWidget);
    expect(find.byKey(const Key('gallery-go-to-catalog')), findsOneWidget);
    expect(find.text('Ir al catálogo a dibujar'), findsOneWidget);
  });

  testWidgets(
    'displays practice grid, opens full-screen InteractiveViewer, and deletes item',
    (tester) async {
      final repo = _FakePracticeRepository([
        Practice(
          id: 'p-1',
          faceLabel: 'Retrato femenino frontal',
          createdAt: DateTime(2026, 12, 3, 18, 30),
          imagePath: 'mem-1',
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [practiceRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const GalleryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('gallery-grid')), findsOneWidget);
      expect(find.byKey(const Key('practice-card-p-1')), findsOneWidget);
      expect(find.text('Retrato femenino frontal'), findsOneWidget);

      // Tap card -> opens full-screen viewer with InteractiveViewer
      await tester.tap(find.byKey(const Key('practice-card-p-1')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('practice-fullscreen-viewer')),
        findsOneWidget,
      );

      // Delete with confirmation
      await tester.tap(find.byKey(const Key('delete-practice-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-delete-practice')));
      await tester.pumpAndSettle();

      // Returns to gallery, now empty
      expect(find.byKey(const Key('gallery-empty-state')), findsOneWidget);
      expect(find.byKey(const Key('practice-card-p-1')), findsNothing);
    },
  );
}
