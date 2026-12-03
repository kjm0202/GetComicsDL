import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:getcomics_core/getcomics_core.dart';

import 'core_providers.dart';

final batchProvider =
    NotifierProvider<BatchNotifier, BatchDownloadProgress?>(BatchNotifier.new);

class BatchNotifier extends Notifier<BatchDownloadProgress?> {
  BatchCancelToken? _token;

  @override
  BatchDownloadProgress? build() {
    ref.onDispose(() {
      final token = _token;
      _token = null;
      token?.cancelAll();
    });
    return null;
  }

  Future<void> startBatch(BatchDownloadConfig config) async {
    if (_token != null) return;
    final downloader = BatchDownloader(
      dataSource: ref.read(dataSourceProvider),
      downloadManager: ref.read(downloadManagerProvider),
      store: ref.read(appStateStoreProvider),
    );
    final token = BatchCancelToken();
    _token = token;
    state = null;
    try {
      final result = await downloader.run(
        config,
        cancelToken: token,
        onProgress: (progress) {
          if (identical(_token, token)) {
            state = progress;
          }
        },
      );
      if (identical(_token, token)) {
        state = result;
      }
    } catch (_) {
      if (identical(_token, token)) {
        state = null;
      }
      rethrow;
    } finally {
      if (identical(_token, token)) {
        _token = null;
      }
    }
  }

  void stopCrawling() => _token?.stopCrawling();

  void cancelBatch() => _token?.cancelAll();

  void dismiss() {
    if (_token == null && !(state?.isRunning ?? false)) {
      state = null;
    }
  }
}
