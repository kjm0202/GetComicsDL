import 'dart:async';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import '../l10n/l10n_extensions.dart';
import '../platform/flutter_notification_service.dart';

final appStateStoreProvider = Provider<AppStateStore>((ref) {
  final store = SembastAppStateStore();
  ref.onDispose(() {
    unawaited(store.close());
  });
  return store;
});

final dataSourceProvider = Provider<GetComicsDataSource>((ref) {
  final source = FallbackGetComicsDataSource();
  ref.onDispose(source.close);
  return source;
});

final notificationServiceProvider = Provider<FlutterNotificationService>((ref) {
  return FlutterNotificationService();
});

final downloadManagerProvider = Provider<DownloadManager>((ref) {
  final store = ref.watch(appStateStoreProvider);
  final notifications = ref.watch(notificationServiceProvider);
  final manager = DownloadManager(
    store: store,
    notificationService: notifications,
  );
  ref.onDispose(() {
    unawaited(manager.dispose());
  });
  return manager;
});

final appInitializedProvider = FutureProvider<void>((ref) async {
  final notifications = ref.watch(notificationServiceProvider);
  final manager = ref.watch(downloadManagerProvider);
  await manager.initialize();
  notifications.notifyOnlyWhenBackground =
      manager.settings.notifyOnlyWhenBackground;
  ref.read(settingsProvider.notifier).syncFromManager(manager.settings);
  await ref.read(historyProvider.notifier).refresh();
  unawaited(notifications.initialize());
});

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    return AppSettings(downloadDirectory: AppPaths.defaultDownloadDirectory());
  }

  void syncFromManager(AppSettings loaded) {
    state = loaded;
  }

  Future<void> update(AppSettings next) async {
    state = next;
    final notifications = ref.read(notificationServiceProvider);
    notifications.notifyOnlyWhenBackground = next.notifyOnlyWhenBackground;
    final manager = ref.read(downloadManagerProvider);
    await manager.updateSettings(next);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Explicit [Locale] override derived from [SettingsNotifier], or `null` when
/// the app should follow the OS locale (falling back to English).
final appLocaleProvider = Provider<Locale?>(
  (ref) => resolveOverrideLocale(
    ref.watch(settingsProvider.select((s) => s.languageCode)),
  ),
);

final tasksProvider = StreamProvider<List<DownloadTask>>((ref) {
  final manager = ref.watch(downloadManagerProvider);
  return () async* {
    yield manager.tasks;
    yield* manager.tasksStream;
  }();
});

class HistoryNotifier extends Notifier<List<HistoryEntry>> {
  StreamSubscription<List<HistoryEntry>>? _sub;

  @override
  List<HistoryEntry> build() {
    final manager = ref.watch(downloadManagerProvider);
    _sub?.cancel();
    _sub = manager.historyStream.listen((entries) {
      state = entries;
    });
    ref.onDispose(() {
      _sub?.cancel();
    });
    return const [];
  }

  Future<void> refresh() async {
    final store = ref.read(appStateStoreProvider);
    state = await store.loadHistory();
  }

  Future<void> deleteEntry(String id) async {
    final store = ref.read(appStateStoreProvider);
    await store.deleteHistoryEntry(id);
    await refresh();
  }

  Future<void> clearAll() async {
    final store = ref.read(appStateStoreProvider);
    await store.clearHistory();
    state = const [];
  }
}

final historyProvider = NotifierProvider<HistoryNotifier, List<HistoryEntry>>(
  HistoryNotifier.new,
);

final completedItemKeysProvider = Provider<Set<String>>((ref) {
  final entries = ref.watch(historyProvider);
  return {for (final e in entries) e.itemKey};
});

class HistoryFilterNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setFilter(String query) => state = query;

  void clear() => state = '';
}

final historyFilterProvider = NotifierProvider<HistoryFilterNotifier, String>(
  HistoryFilterNotifier.new,
);

class SelectedTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final selectedTabProvider = NotifierProvider<SelectedTabNotifier, int>(
  SelectedTabNotifier.new,
);
