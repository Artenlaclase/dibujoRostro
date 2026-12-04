# Atelier Loomis

App Flutter para practicar el **método Loomis** sobre un catálogo de rostros de referencia: guía vectorial auto-ajustable y capa de dibujo libre. Funciona 100 % offline.

## Funcionalidades principales
- **Catálogo filtrable:** 12 retratos semilla (encuadre de hombros hacia arriba) filtrables por categoría (*Mujer*, *Hombre*, *Niño*) y ángulo (*Frontal*, *3/4*, *Perfil*), más subida de fotos propias comprimidas y persistidas localmente.
- **Editor Loomis con Auto-Fit:**
  - **Auto-Ajustar guía (Android/iOS):** detección facial on-device offline con `google_mlkit_face_detection` que alinea automáticamente la esfera craneal, ojos, nariz, mentón e inclinación sobre la foto (en Web muestra aviso y mantiene el posicionamiento manual por arrastre).
  - **Controles simplificados:** botón *✨ Auto-Ajustar guía*, sliders en tiempo real de **Opacidad** (`0–100%`) y **Grosor** (`1–5 px`), **Modo Fantasma** y *Restablecer*.
  - **Capa de dibujo libre:** trazos cacheados con `ui.Picture`, entrada preparada para stylus (`StylusInputSource`), *Deshacer*, *Borrar todo* y **Exportar PNG** (Android/iOS/Web).

## Requisitos
- Flutter estable (probado con 3.38.9 / Dart 3.10.8)

## Puesta en marcha
```bash
flutter pub get
dart run build_runner build --force-jit   # solo si cambias modelos o providers
flutter run -d chrome                     # o un emulador Android/iOS
```

## Calidad
```bash
flutter analyze
flutter test
flutter build web
```

## Estructura
```text
lib/
├── core/        # router, tema, storage compartido, widgets
└── features/
    ├── catalog/ # presentation / domain / data
    ├── editor/  # guía Loomis, auto-fit ML Kit, trazos, export PNG
    └── upload/  # selección, compresión y almacenamiento local
```

- Las guías internas del equipo (`AGENTS.md`, `DECISIONS.md`) y los informes de cambios se mantienen localmente y no se versionan.
