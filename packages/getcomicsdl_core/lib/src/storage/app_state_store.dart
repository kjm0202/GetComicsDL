import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sembast/sembast_io.dart';

import '../models/app_settings.dart';
import '../models/download_task.dart';
import '../models/history_entry.dart';
import 'app_paths.dart';

/// Persistence layer for settings, download queue tasks, and completion history.
abstract interface class AppStateStore {
  Future<void> init();

  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);

  Future<List<DownloadTask>> loadTasks();
  Future<void> saveTask(DownloadTask task);
  Future<void> saveTasks(List<DownloadTask> tasks);
  Future<void> deleteTask(String id);
  Future<void> clearCompletedTasks();

  /// Converts tasks left in `downloading` or `resolving` state into `paused` on startup.
  Future<List<DownloadTask>> recoverInterruptedTasks();

  Future<List<HistoryEntry>> loadHistory({String? query, int limit = 200});
  Future<void> addHistory(HistoryEntry entry);
  Future<bool> hasCompletedItem(int postId, String itemKey);
  Future<Set<String>> loadCompletedItemKeys();
  Future<void> deleteHistoryEntry(String id);
  Future<void> clearHistory();

  Future<void> close();
}

/// Pure-Dart Sembast implementation sharing `state.db` cleanly across CLI and GUI.
class SembastAppStateStore implements AppStateStore {
  SembastAppStateStore({
    String? stateDirectory,
    String? fallbackDownloadDir,
    this.dbFileName = 'state.db',
  })  : _stateDirectory = stateDirectory ?? AppPaths.defaultStateDirectory(),
        _fallbackDownloadDir =
            fallbackDownloadDir ?? AppPaths.defaultDownloadDirectory();

  final String _stateDirectory;
  final String _fallbackDownloadDir;
  final String dbFileName;

  Database? _db;

  static final _settingsStore = StoreRef<String, Map<String, Object?>>('settings');
  static final _tasksStore = stringMapStoreFactory.store('tasks');
  static final _historyStore = stringMapStoreFactory.store('history');

  Database get _database {
    final db = _db;
    if (db == null) {
      throw StateError('SembastAppStateStore must be initialized with init() first');
    }
    return db;
  }

  @override
  Future<void> init() async {
    if (_db != null) return;
    final dir = Directory(_stateDirectory);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final dbPath = p.join(_stateDirectory, dbFileName);
    _db = await databaseFactoryIo.openDatabase(dbPath);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final record = await _settingsStore.record('app_settings').get(_database);
    if (record == null) {
      return AppSettings(downloadDirectory: _fallbackDownloadDir);
    }
    return AppSettings.fromJson(
      Map<String, dynamic>.from(record),
      fallbackDownloadDir: _fallbackDownloadDir,
    );
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _settingsStore
        .record('app_settings')
        .put(_database, Map<String, Object?>.from(settings.toJson()));
  }

  @override
  Future<List<DownloadTask>> loadTasks() async {
    final records = await _tasksStore.find(
      _database,
      finder: Finder(sortOrders: [SortOrder('createdAt', false)]),
    );
    return records
        .map((r) => DownloadTask.fromJson(Map<String, dynamic>.from(r.value)))
        .toList();
  }

  @override
  Future<void> saveTask(DownloadTask task) async {
    await _tasksStore
        .record(task.id)
        .put(_database, Map<String, Object?>.from(task.toJson()));
  }

  @override
  Future<void> saveTasks(List<DownloadTask> tasks) async {
    if (tasks.isEmpty) return;
    await _database.transaction((txn) async {
      for (final task in tasks) {
        await _tasksStore
            .record(task.id)
            .put(txn, Map<String, Object?>.from(task.toJson()));
      }
    });
  }

  @override
  Future<void> deleteTask(String id) async {
    await _tasksStore.record(id).delete(_database);
  }

  @override
  Future<void> clearCompletedTasks() async {
    final tasks = await loadTasks();
    await _database.transaction((txn) async {
      for (final task in tasks) {
        if (task.status == DownloadStatus.completed ||
            task.status == DownloadStatus.skippedDuplicate ||
            task.status == DownloadStatus.cancelled) {
          await _tasksStore.record(task.id).delete(txn);
        }
      }
    });
  }

  @override
  Future<List<DownloadTask>> recoverInterruptedTasks() async {
    final tasks = await loadTasks();
    final updated = <DownloadTask>[];
    await _database.transaction((txn) async {
      for (final task in tasks) {
        if (task.status == DownloadStatus.downloading ||
            task.status == DownloadStatus.resolving) {
          final paused = task.copyWith(
            status: DownloadStatus.paused,
            bytesPerSecond: 0,
            activeConnections: 0,
            updatedAt: DateTime.now(),
          );
          await _tasksStore
              .record(paused.id)
              .put(txn, Map<String, Object?>.from(paused.toJson()));
          updated.add(paused);
        } else {
          updated.add(task);
        }
      }
    });
    return updated;
  }

  @override
  Future<List<HistoryEntry>> loadHistory({
    String? query,
    int limit = 200,
  }) async {
    final records = await _historyStore.find(
      _database,
      finder: Finder(sortOrders: [SortOrder('completedAt', false)]),
    );
    final q = query?.trim().toLowerCase();
    final entries = <HistoryEntry>[];
    for (final rec in records) {
      final entry = HistoryEntry.fromJson(Map<String, dynamic>.from(rec.value));
      if (q != null && q.isNotEmpty) {
        final match = entry.postTitle.toLowerCase().contains(q) ||
            entry.fileName.toLowerCase().contains(q) ||
            entry.itemLabel.toLowerCase().contains(q) ||
            (entry.searchQuery?.toLowerCase().contains(q) ?? false);
        if (!match) continue;
      }
      entries.add(entry);
      if (entries.length >= limit) break;
    }
    return entries;
  }

  @override
  Future<void> addHistory(HistoryEntry entry) async {
    await _historyStore
        .record(entry.id)
        .put(_database, Map<String, Object?>.from(entry.toJson()));
  }

  @override
  Future<bool> hasCompletedItem(int postId, String itemKey) async {
    final rec = await _historyStore.findFirst(
      _database,
      finder: Finder(
        filter: Filter.and([
          Filter.equals('postId', postId),
          Filter.equals('itemKey', itemKey),
        ]),
      ),
    );
    return rec != null;
  }

  @override
  Future<Set<String>> loadCompletedItemKeys() async {
    final records = await _historyStore.find(_database);
    return {
      for (final rec in records)
        if (rec.value['itemKey'] is String) rec.value['itemKey'] as String,
    };
  }

  @override
  Future<void> deleteHistoryEntry(String id) async {
    await _historyStore.record(id).delete(_database);
  }

  @override
  Future<void> clearHistory() async {
    await _historyStore.delete(_database);
  }

  @override
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
