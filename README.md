# Atelier Loomis

App Flutter **100 % offline** para estudiantes de dibujo que permite practicar el **método Loomis** sobre un catálogo de rostros de referencia, con guía vectorial auto-ajustable y capa de dibujo libre sensible a presión.

## Estado actual — MVP Fase 3 cerrado ✅
- **Catálogo filtrable:** 12 retratos semilla (encuadre de hombros hacia arriba) filtrables por categoría (*Mujer*, *Hombre*, *Niño*) y ángulo (*Frontal*, *3/4*, *Perfil*), más subida de fotos propias comprimidas (máx. 1280 px, calidad 80) y persistidas localmente (archivos en IO / Hive IndexedDB en Web).
- **Editor Loomis con Auto-Fit:**
  - **Auto-Ajustar guía (Android/iOS):** detección facial on-device offline con `google_mlkit_face_detection` y mapeo `BoxFit.cover` (`LoomisAutoFitter`). En Web muestra aviso de plataforma no soportada y conserva el posicionamiento manual por arrastre.
  - **Controles de guía (modo *Mover guía*):** botón *✨ Auto-Ajustar guía*, sliders en tiempo real de **Opacidad** (`0–100%`) y **Grosor** (`1–5 px`), **Modo Fantasma** y *Restablecer*.
  - **Herramientas de dibujo (modo *Dibujar*):** paleta de 5 colores tradicionales (*Tiza blanca*, *Grafito oscuro*, *Sanguina*, *Sepia*, *Azul construcción*), selector de 3 grosores (*Fino* / *Medio* / *Grueso*) con persistencia en `SharedPreferences`, trazos con grosor variable por presión (`StylusInputSource`), *Deshacer*, *Borrar todo* y **Exportar PNG** multiplataforma.
  - **Rendimiento optimizado:** 4 capas aisladas con `RepaintBoundary`, caché `ui.Picture` para trazos completados, `ActiveStrokeNotifier` (`CustomPainter(repaint:)`) sin reconstrucciones durante el trazo y coalescing geométrico de `1.5 px`.

## Requisitos
- Flutter estable (probado con 3.38.9 / Dart 3.10.8)

## Puesta en marcha
```bash
flutter pub get
dart run build_runner build --force-jit   # solo si cambias modelos o providers
flutter run -d chrome                     # o un emulador Android/iOS
```

## Calidad y pruebas
```bash
flutter analyze
flutter test                                    # suite completa (unit, widget e integración)
flutter test test/features/editor/editor_flow_test.dart  # flujo completo catálogo → editor → export PNG
flutter build web
```

## Estructura
```text
lib/
├── core/        # router, tema Material 3 oscuro, storage compartido, widgets
└── features/
    ├── catalog/ # presentation / domain / data
    ├── editor/  # guía Loomis, auto-fit ML Kit, stylus, trazos cacheados, export PNG
    └── upload/  # selección, compresión y almacenamiento local
```

- Las guías internas del equipo (`AGENTS.md`, `DECISIONS.md`) y los informes de avance se mantienen localmente (`.gitignore`).
