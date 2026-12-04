import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/local_photo_store.dart';
import 'core/storage/storage_providers.dart';
import 'features/catalog/data/face_repository_impl.dart';
import 'features/catalog/domain/catalog_providers.dart';
import 'features/gallery/data/practice_image_store.dart';
import 'features/gallery/data/practice_repository_impl.dart';
import 'features/gallery/domain/gallery_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final metadataBox = await Hive.openBox<String>(HiveBoxes.metadata);
  final photoStore = await createLocalPhotoStore();
  final practiceImageStore = await createPracticeImageStore();
  final prefs = await SharedPreferences.getInstance();
  final faceRepository = FaceRepositoryImpl(metadataBox: metadataBox);
  final practiceRepository = PracticeRepositoryImpl(
    metadataBox: metadataBox,
    imageStore: practiceImageStore,
  );

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        metadataBoxProvider.overrideWithValue(metadataBox),
        localPhotoStoreProvider.overrideWithValue(photoStore),
        faceRepositoryProvider.overrideWithValue(faceRepository),
        practiceRepositoryProvider.overrideWithValue(practiceRepository),
      ],
      child: const AtelierApp(),
    ),
  );
}
