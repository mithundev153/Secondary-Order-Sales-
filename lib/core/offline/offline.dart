/// Offline support in one import — what a repository needs to read offline and to queue writes:
///
/// ```dart
/// import 'package:job_play/core/offline/offline.dart';
/// ```
///
/// How it fits together: OFFLINE.md in the project root.
library;

export 'package:job_play/core/offline/cache/cache_store.dart' show Cached;
export 'package:job_play/core/offline/offline_first.dart';
export 'package:job_play/core/offline/sync/local_id.dart';
export 'package:job_play/core/offline/sync/sync_queue.dart' show SyncRequest;
