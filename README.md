# Atelier Loomis v1.0

Aplicación Flutter **100 % offline** (Android, iOS y Web) diseñada para estudiantes de dibujo que practican el **método Loomis** sobre rostros de referencia.

## Flujo completo (Catálogo → Editor → Galería)

1. **Catálogo de rostros (`/`):**
   - 12 retratos semilla (encuadre de hombros hacia arriba) filtrables por categoría (*Mujer*, *Hombre*, *Niño*) y ángulo (*Frontal*, *3/4*, *Perfil*) con `ChoiceChip`.
   - Subida de fotografías propias desde el dispositivo con compresión automática (máx. 1280 px, calidad 80) y persistencia local (archivos en IO; Hive IndexedDB en Web).
   - Acceso directo a la **Galería de prácticas** desde la AppBar.

2. **Editor Loomis (`/editor/:faceId`):**
   - **Onboarding rápido:** tutorial de 3 pasos en el primer ingreso (persistido en `SharedPreferences`) y reabrible desde el botón `?` (*Ayuda*).
   - **Guías Loomis por ángulo:** selecciona automáticamente el preset *Frontal*, *3/4* o *Perfil* según la fotografía elegida.
   - **Auto-Ajustar guía (Android/iOS):** detección facial offline on-device con `google_mlkit_face_detection` y mapeo `BoxFit.cover` (con fallback controlado en Web y bloqueo en vista de perfil).
   - **Controles de guía (modo *Mover guía*):** *✨ Auto-Ajustar guía*, sliders de **Opacidad** (`0–100%`) y **Grosor** (`1–5 px`), **Modo Fantasma** y *Restablecer*.
   - **Dibujo libre (modo *Dibujar*):** paleta de 5 colores tradicionales (*Tiza blanca*, *Grafito oscuro*, *Sanguina*, *Sepia*, *Azul construcción*), 3 grosores (*Fino* / *Medio* / *Grueso*) persistidos en `SharedPreferences`, grosor variable por presión (`StylusInputSource`), *Deshacer* y *Borrar todo*.
   - **Zoom y Pan (`1×–4×`):** pellizco con 2 dedos o rueda del mouse con mapeo inverso exacto de coordenadas y botón *Centrar imagen*; rendimiento optimizado con 4 capas `RepaintBoundary`, `ui.Picture` cacheado y coalescing geométrico `1.5 px`.
   - **Exportar PNG:** captura la composición completa sin importar el zoom, descarga/guarda el PNG y lo registra automáticamente en la Galería.

3. **Galería de prácticas (`/gallery`):**
   - Grilla cronológica (más recientes primero) de prácticas guardadas localmente (carpeta `practices/` en móvil/escritorio; Hive IndexedDB en Web con límite de ~1 MB por imagen).
   - Visor a pantalla completa con `InteractiveViewer` (zoom hasta `4×`), eliminación con confirmación y CTA *"Ir al catálogo a dibujar"* en el estado vacío.

## Requisitos
- Flutter estable (verificado con Flutter 3.38.9 / Dart 3.10.8)

## Puesta en marcha
```bash
flutter pub get
dart run build_runner build --force-jit   # solo si modificás modelos o providers
flutter run -d chrome                     # o un emulador/dispositivo Android/iOS
```

## Calidad y pruebas
```bash
flutter analyze
flutter test                                             # suite completa (unit, widget e integración)
flutter test test/features/editor/editor_flow_test.dart  # flujo completo catálogo → editor → export PNG
flutter build web
```

## Estructura
```text
lib/
├── core/        # router, tema Material 3 oscuro, storage compartido, widgets
└── features/
    ├── catalog/ # catálogo filtrable y semilla de retratos
    ├── editor/  # guías Loomis (3 ángulos), auto-fit ML Kit, stylus, zoom/pan, trazos, export PNG, onboarding
    ├── gallery/ # galería local de prácticas (IO/Web) y visor pantalla completa
    └── upload/  # selección, compresión y almacenamiento local de fotos
```

- Las guías internas del equipo (`AGENTS.md`, `DECISIONS.md`) y los informes de avance se mantienen localmente (`.gitignore`).
