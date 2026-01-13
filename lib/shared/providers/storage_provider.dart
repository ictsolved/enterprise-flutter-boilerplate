import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/storage/objectbox_store.dart';

/// Provider for ObjectBox store
final objectBoxStoreProvider = Provider<ObjectBoxStore>((ref) {
  throw UnimplementedError('ObjectBox store must be initialized in main()');
});

/// Provider to initialize ObjectBox store
final objectBoxStoreInitializerProvider = FutureProvider<ObjectBoxStore>((
  ref,
) async {
  final store = await ObjectBoxStore.create();
  ref.onDispose(() => store.close());
  return store;
});
