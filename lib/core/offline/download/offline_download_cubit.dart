import 'dart:developer' as developer;

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gbserp/core/error/failures.dart';
import 'package:gbserp/core/network/network_status.dart';
import 'package:gbserp/core/offline/cache/cache_store.dart';

/// One thing to bring onto the phone for offline work: [key] names it (the UI words it), [run]
/// loads it from the server — the app keeps what it reads — and answers how many records came, when
/// that means something.
class OfflineStep {
  final String key;
  final Future<Either<Failure, int?>> Function() run;

  const OfflineStep(this.key, this.run);
}

enum OfflineStepStatus { waiting, running, done, failed }

class OfflineStepState extends Equatable {
  final String key;
  final OfflineStepStatus status;
  final int? count;

  /// Failed only because the server couldn't be reached (no internet, off the office network,
  /// server down) — the phone's saved copy is still used, and it tries again by itself.
  final bool unreachable;

  const OfflineStepState(this.key, {this.status = OfflineStepStatus.waiting, this.count, this.unreachable = false});

  @override
  List<Object?> get props => [key, status, count, unreachable];
}

class OfflineDownloadState extends Equatable {
  final List<OfflineStepState> steps;
  final bool running;

  /// When everything was last brought onto the phone; null when never (or since the last log out).
  final DateTime? lastAt;

  /// Bumped when a download ends with every step done, for a "ready" toast.
  final int finished;

  const OfflineDownloadState({this.steps = const [], this.running = false, this.lastAt, this.finished = 0});

  int get done => steps.where((s) => s.status == OfflineStepStatus.done).length;
  bool get hasFailed => steps.any((s) => s.status == OfflineStepStatus.failed);

  /// Every failed step failed only for want of the server.
  bool get onlyUnreachable =>
      steps.where((s) => s.status == OfflineStepStatus.failed).every((s) => s.unreachable);

  /// 0…1 while running.
  double get progress => steps.isEmpty ? 0 : steps.where((s) => s.status != OfflineStepStatus.waiting && s.status != OfflineStepStatus.running).length / steps.length;

  OfflineStepState? get current => steps.where((s) => s.status == OfflineStepStatus.running).firstOrNull;

  OfflineDownloadState copyWith({List<OfflineStepState>? steps, bool? running, DateTime? lastAt, int? finished}) =>
      OfflineDownloadState(
        steps: steps ?? this.steps,
        running: running ?? this.running,
        lastAt: lastAt ?? this.lastAt,
        finished: finished ?? this.finished,
      );

  @override
  List<Object?> get props => [steps, running, lastAt, finished];
}

/// Brings everything the app needs offline onto the phone, step by step, with progress: on the
/// first time online (after signing in), again when the last download is older than [maxAge], and
/// whenever the user taps "Download now" on the Sync page.
class OfflineDownloadCubit extends Cubit<OfflineDownloadState> {
  OfflineDownloadCubit({
    required List<OfflineStep> steps,
    required CacheStore cache,
    required NetworkStatus networkStatus,
    this.maxAge = const Duration(hours: 12),
  }) : _steps = steps,
       _cache = cache,
       _network = networkStatus,
       super(OfflineDownloadState(steps: [for (final s in steps) OfflineStepState(s.key)]));

  final List<OfflineStep> _steps;
  final CacheStore _cache;
  final NetworkStatus _network;
  final Duration maxAge;

  static const _lastKey = 'offline:downloadedAt';

  Future<DateTime?> _readLast() async {
    final saved = await _cache.read(_lastKey);
    return DateTime.tryParse('${saved?.data ?? ''}');
  }

  /// Downloads when online and never done, or done longer than [maxAge] ago. Called as the
  /// dashboard opens.
  Future<void> maybeDownload() async {
    final last = await _readLast();
    if (isClosed) return;
    emit(OfflineDownloadState(steps: state.steps, running: state.running, lastAt: last, finished: state.finished));
    if (state.running || !await _network.isOnline()) return;
    if (last != null && DateTime.now().difference(last) < maxAge) return;
    await download();
  }

  /// Every step, one after another. A failed step doesn't stop the others.
  Future<void> download() async {
    if (state.running || !await _network.isOnline()) return;
    var steps = [for (final s in _steps) OfflineStepState(s.key)];
    emit(state.copyWith(steps: steps, running: true));

    for (var i = 0; i < _steps.length; i++) {
      steps = [...steps]..[i] = OfflineStepState(_steps[i].key, status: OfflineStepStatus.running);
      emit(state.copyWith(steps: steps));
      final result = await _steps[i].run().catchError((Object e) => Left<Failure, int?>(ServerFailure('$e')));
      if (isClosed) return;
      steps = [...steps]
        ..[i] = result.fold(
          (failure) {
            developer.log('Offline download: ${_steps[i].key} failed: ${failure.message}', name: 'offline');
            return OfflineStepState(
              _steps[i].key,
              status: OfflineStepStatus.failed,
              unreachable: failure is NetworkFailure,
            );
          },
          (count) => OfflineStepState(_steps[i].key, status: OfflineStepStatus.done, count: count),
        );
      emit(state.copyWith(steps: steps));
    }

    final allDone = steps.every((s) => s.status == OfflineStepStatus.done);
    final now = DateTime.now();
    if (allDone) await _cache.write(_lastKey, now.toIso8601String());
    if (isClosed) return;
    emit(
      state.copyWith(
        running: false,
        lastAt: allDone ? now : state.lastAt,
        finished: allDone ? state.finished + 1 : state.finished,
      ),
    );
  }
}
