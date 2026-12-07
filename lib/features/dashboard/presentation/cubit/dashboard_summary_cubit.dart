import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secondary_sales/core/error/failures.dart';
import 'package:secondary_sales/core/offline/offline.dart';
import 'package:secondary_sales/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:secondary_sales/features/dashboard/domain/usecases/get_dashboard_summary_usecase.dart';

class DashboardSummaryState extends Equatable {
  /// What is shown, with when it was saved. Kept through a failed refresh.
  final Cached<DashboardSummary>? summary;
  final bool loading;

  /// Why the last load failed. Shown only when there is nothing to show.
  final Failure? failure;

  const DashboardSummaryState({this.summary, this.loading = false, this.failure});

  @override
  List<Object?> get props => [summary?.data, summary?.savedAt, summary?.fromCache, loading, failure];
}

class DashboardSummaryCubit extends Cubit<DashboardSummaryState> {
  DashboardSummaryCubit(this._getSummary) : super(const DashboardSummaryState());

  final GetDashboardSummaryUseCase _getSummary;

  /// First load, pull to refresh, and back online all come here. Returns why it failed, if it did.
  Future<Failure?> load() async {
    if (state.loading) return null;
    emit(DashboardSummaryState(summary: state.summary, loading: true));

    final result = await _getSummary();
    if (isClosed) return null;

    return result.fold(
      (failure) {
        emit(DashboardSummaryState(summary: state.summary, failure: failure));
        return failure;
      },
      (summary) {
        emit(DashboardSummaryState(summary: summary));
        return null;
      },
    );
  }
}
