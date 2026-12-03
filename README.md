# Atelier Loomis

App Flutter para practicar el **método Loomis** sobre un catálogo de rostros de referencia: guía vectorial ajustable y capa de dibujo libre. Funciona 100 % offline.

## Requisitos
- Flutter estable (probado con 3.38.9 / Dart 3.10.8)

## Puesta en marcha
```bash
flutter pub get
dart run build_runner build --force-jit   # solo si cambias modelos o providers
flutter run -d chrome            # o un emulador Android/iOS
```

## Calidad
```bash
flutter analyze
flutter test
```

## Estructura
```text
lib/
├── core/        # router, tema, storage compartido
└── features/
    ├── catalog/ # presentation / domain / data
    ├── editor/
    └── upload/
```

- Las guías internas del equipo (`AGENTS.md`, `DECISIONS.md`) y los informes de cambios se mantienen localmente y no se versionan.
