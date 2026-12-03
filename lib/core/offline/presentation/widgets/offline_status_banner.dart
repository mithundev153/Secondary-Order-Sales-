import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:job_play/core/common/connectivity/connectivity_cubit.dart';
import 'package:job_play/core/common/connectivity/connectivity_state.dart';
import 'package:job_play/core/offline/sync/sync_cubit.dart';
import 'package:job_play/core/presentation/smart/smart_sync_banner.dart';
import 'package:job_play/core/routes/app_routes.dart';

/// [SmartSyncBanner] fed from the app's connectivity and outbox. Drop it at the top of any page:
///
/// ```dart
/// const OfflineStatusBanner(padding: EdgeInsets.only(bottom: UISpace.space4)),
/// ```
///
/// Tapping it opens the Sync page (except on the Sync page itself: pass `openSyncPage: false`).
class OfflineStatusBanner extends StatelessWidget {
  final EdgeInsetsGeometry padding;
  final bool openSyncPage;

  const OfflineStatusBanner({super.key, this.padding = EdgeInsets.zero, this.openSyncPage = true});

  @override
  Widget build(BuildContext context) {
    final offline = context.select<ConnectivityCubit, bool>((c) => c.state is ConnectivityOffline);
    final sync = context.watch<SyncCubit>().state;

    final hasNews = offline || !sync.isClear;

    return Padding(
      padding: hasNews ? padding : EdgeInsets.zero,
      child: SmartSyncBanner(
        offline: offline,
        pending: sync.pending,
        failed: sync.failed,
        syncing: sync.syncing && sync.pending > 0,
        onTap: openSyncPage && !sync.isClear ? () => Navigator.of(context).pushNamed(AppRoutes.syncCenter) : null,
      ),
    );
  }
}
